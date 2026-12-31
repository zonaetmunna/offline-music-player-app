enum QueueRepeat {
  off,
  all,
  one;

  /// Order used by the repeat button: off -> all -> one -> off.
  QueueRepeat get next => switch (this) {
    QueueRepeat.off => QueueRepeat.all,
    QueueRepeat.all => QueueRepeat.one,
    QueueRepeat.one => QueueRepeat.off,
  };

  String get label => switch (this) {
    QueueRepeat.off => 'Repeat off',
    QueueRepeat.all => 'Repeat queue',
    QueueRepeat.one => 'Repeat this song',
  };
}
