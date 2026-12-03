import 'consent_remote.dart';

/// A [ConsentRemote] in memory, for tests and demos.
class MemoryConsentRemote implements ConsentRemote {
  final _choices = <String, Map<String, bool>>{};
  final _global = <String, Map<String, bool>>{};

  @override
  Future<Map<String, bool>> read(String room, String uid) async => {...?_choices['$room/$uid']};

  @override
  Future<void> write(String room, String uid, String kind, {required bool allowed}) async => (_choices['$room/$uid'] ??= {})[kind] = allowed;

  @override
  Future<Map<String, bool>> readGlobal(String uid) async => {...?_global[uid]};

  @override
  Future<void> writeGlobal(String uid, String kind, {required bool allowed}) async => (_global[uid] ??= {})[kind] = allowed;
}
