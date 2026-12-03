/// What the user chose for a chat.
enum ConsentChoice {
  /// Through unfiltered.
  allow,

  /// Kept filtered, never allowed before.
  keep,

  /// An allowed chat turned off again.
  off,
}
