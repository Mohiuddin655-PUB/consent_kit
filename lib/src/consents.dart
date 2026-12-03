import 'dart:async';

import 'package:flutter/foundation.dart';

import 'room_choices.dart';
import 'consent_choice.dart';
import 'consent_config.dart';
import 'consent_remote.dart';

/// What the signed-in user's chats let through. The global choice ([ConsentConfig.globalAllows], their settings)
/// comes first: while it filters a kind, each chat has its own choice, asked once ([needsAsk]) and kept on the backend
/// by the user alone, for that chat only. A kind is any name the app gives (photo, video, text…). Listen to it to hear
/// any choice change.
class Consents extends ChangeNotifier {
  Consents._(this._config) {
    _config.globalChanges?.addListener(notifyListeners);
    _config.onlineChanges?.listen((online) {
      if (online) _readOpen();
    });
  }

  static Consents? _i;

  /// Set up by [init]; used before it, it says so.
  static Consents get i => _i ?? (throw StateError('Consents.init first'));

  /// Once, as the app starts.
  static void init(ConsentConfig config) => _i ??= Consents._(config);

  final ConsentConfig _config;
  String _uid = '';

  late final _rooms = RoomChoices(_config.cacheSize);

  /// The chats open now, once per [open].
  final _open = <String>[];

  /// A read on its way, which a second caller waits for instead of reading again.
  final _reading = <String, Future<void>>{};

  /// [uid] is signed in.
  void start(String uid) {
    if (uid.isEmpty || uid == _uid) return;
    _uid = uid;
    _forget();
    _readOpen();
  }

  /// Signed out: nothing of theirs is kept.
  void stop() {
    _uid = '';
    _open.clear();
    _forget();
  }

  void _forget() {
    _rooms.clear();
    _reading.clear();
    notifyListeners();
  }

  /// The user's settings let [kind] through in every chat.
  bool globalAllows(String kind) => _config.globalAllows(kind);

  /// [room]'s own choices are read ([open]).
  bool loaded(String room) => _rooms[room] != null;

  /// [kind] comes through unfiltered in [room]: allowed everywhere, or in [room] by the user.
  bool allows(String room, String kind) => globalAllows(kind) || _rooms[room]?[kind] == true;

  /// Allowed in [room] only, by the user: they may turn it off there again.
  bool allowedHere(String room, String kind) => !globalAllows(kind) && allows(room, kind);

  /// The user is to be asked about [kind] in [room]: it is filtered everywhere and they never chose for [room]. False
  /// until [room] is [loaded].
  bool needsAsk(String room, String kind) => !globalAllows(kind) && loaded(room) && _rooms[room]![kind] == null;

  /// [room]'s chat opened: its choices are read once, and again when the network comes back with them unread, until
  /// [close]. Completes when read, or failed (told to [ConsentConfig.onError]).
  Future<void> open(String room) {
    _open.add(room);
    return _load(room);
  }

  /// [room]'s chat closed: nothing more is read for it.
  void close(String room) => _open.remove(room);

  void _readOpen() {
    for (final room in {..._open}) {
      unawaited(_load(room));
    }
  }

  Future<void> _load(String room) {
    if (_uid.isEmpty) return Future.value();
    if (_rooms[room] case final kept?) {
      _rooms[room] = kept;
      return Future.value();
    }
    return _reading[room] ??= _read(_uid, room).whenComplete(() => _reading.remove(room));
  }

  Future<void> _read(String uid, String room) async {
    try {
      final choices = await _config.remote.read(room, uid);
      if (uid != _uid) return;
      _rooms[room] = {...choices};
      notifyListeners();
    } on Object catch (error, stack) {
      _config.onError?.call(error, stack, 'read');
    }
  }

  /// The user's choice of [kind] in [room]: [allowed], or kept filtered (also how an allowed chat is turned off). Shown
  /// at once; false when the backend refuses it, and it is undone.
  Future<bool> choose(String room, String kind, {required bool allowed}) async {
    final uid = _uid;
    if (uid.isEmpty) return false;
    final before = _rooms[room]?[kind];
    _config.onChoice?.call(kind, allowed ? ConsentChoice.allow : (before == true ? ConsentChoice.off : ConsentChoice.keep));
    _rooms[room] = {...?_rooms[room], kind: allowed};
    notifyListeners();
    try {
      await _config.remote.write(room, uid, kind, allowed: allowed);
      return true;
    } on Object catch (error, stack) {
      _config.onError?.call(error, stack, 'write');
      if (uid == _uid && _rooms[room]?[kind] == allowed) {
        final choices = {...?_rooms[room]};
        before == null ? choices.remove(kind) : choices[kind] = before;
        _rooms[room] = choices;
        notifyListeners();
      }
      return false;
    }
  }

  /// The user's global choice of [kind] shared for their partners' phones ([partnerAllows]); throws what the backend
  /// threw. The app calls it with each change of its own setting.
  Future<void> shareGlobal(String kind, {required bool allowed}) async {
    final uid = _uid;
    if (uid.isEmpty) throw StateError('Consents: signed out');
    try {
      await _config.remote.writeGlobal(uid, kind, allowed: allowed);
    } on Object catch (error, stack) {
      _config.onError?.call(error, stack, 'share');
      rethrow;
    }
  }

  /// Whether [partner] lets [kind] come to them unfiltered in [room], for the sender's own check: allowed in [room],
  /// or everywhere by their shared global choice ([byDefault] when they never set one). Without [Consents.init] (a
  /// background engine), so it takes the [remote]. Throws what the backend threw: the caller keeps the filter then.
  static Future<bool> partnerAllows(
    ConsentRemote remote, {
    required String room,
    required String partner,
    required String kind,
    required bool byDefault,
  }) async {
    final (chat, global) = await (remote.read(room, partner), remote.readGlobal(partner)).wait;
    return chat[kind] == true || (global[kind] ?? byDefault);
  }
}
