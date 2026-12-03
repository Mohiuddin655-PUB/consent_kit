/// The app's backend for each chat's own choices. Each call fails with what the backend threw when it refuses it, or
/// can't be reached in time. A kind is the app's own name for what is filtered (photos, words…).
abstract interface class ConsentRemote {
  /// [uid]'s choices in [room]: `true` allowed, `false` kept filtered; a kind never asked is missing.
  Future<Map<String, bool>> read(String room, String uid);

  /// [uid]'s choice of [kind] in [room], theirs alone to write; writing it twice does no harm.
  Future<void> write(String room, String uid, String kind, {required bool allowed});
}
