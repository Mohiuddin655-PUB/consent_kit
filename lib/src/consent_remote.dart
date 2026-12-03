/// The app's backend for each chat's own choices. Each call fails with what the backend threw when it refuses it, or
/// can't be reached in time. A kind is the app's own name for what is filtered (photos, words…).
abstract interface class ConsentRemote {
  /// [uid]'s choices in [room]: `true` allowed, `false` kept filtered; a kind never asked is missing.
  Future<Map<String, bool>> read(String room, String uid);

  /// [uid]'s choice of [kind] in [room], theirs alone to write; writing it twice does no harm.
  Future<void> write(String room, String uid, String kind, {required bool allowed});

  /// [uid]'s global choices as their partners may read them: `true` unfiltered everywhere, `false` filtered; a kind
  /// they never set is missing.
  Future<Map<String, bool>> readGlobal(String uid);

  /// [uid]'s global choice of [kind] shared for their partners, theirs alone to write.
  Future<void> writeGlobal(String uid, String kind, {required bool allowed});
}
