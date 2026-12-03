import 'package:flutter/foundation.dart';

import 'consent_choice.dart';
import 'consent_remote.dart';

/// How [Consents] works: its backend, the user's global choice, the network, and where its news and errors go.
class ConsentConfig {
  /// See each field.
  const ConsentConfig({
    required this.remote,
    required this.globalAllows,
    this.globalChanges,
    this.onlineChanges,
    this.cacheSize = 100,
    this.onChoice,
    this.onError,
  });

  /// Where each chat's choices are read and written.
  final ConsentRemote remote;

  /// Whether the user's settings let [kind], the app's own name, through in every chat (their filter off).
  final bool Function(String kind) globalAllows;

  /// Tells when [globalAllows] may have changed.
  final Listenable? globalChanges;

  /// Each change of the network, true when it comes back: the open chats still unread are read then.
  final Stream<bool>? onlineChanges;

  /// A choice the user made, of [kind] (the app's analytics).
  final void Function(String kind, ConsentChoice choice)? onChoice;

  /// The most chats whose choices are kept in memory; the least recently used goes first.
  final int cacheSize;

  /// A read or write that failed, with where (the app's crash reports).
  final void Function(Object error, StackTrace stack, String where)? onError;
}
