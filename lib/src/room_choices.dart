/// Each chat's choices as read, the least recently used dropped past [size].
class RoomChoices {
  /// Keeps at most [size] chats.
  RoomChoices(this.size);

  /// The most chats kept.
  final int size;

  final _rooms = <String, Map<String, bool>>{};

  /// [room]'s choices; null when not kept.
  Map<String, bool>? operator [](String room) => _rooms[room];

  /// [room]'s choices, now the most recently used.
  void operator []=(String room, Map<String, bool> choices) {
    _rooms
      ..remove(room)
      ..[room] = choices;
    while (_rooms.length > size) {
      _rooms.remove(_rooms.keys.first);
    }
  }

  /// Nothing kept.
  void clear() => _rooms.clear();
}
