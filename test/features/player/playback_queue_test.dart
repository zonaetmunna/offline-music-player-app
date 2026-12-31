import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ondule/features/player/domain/playback_queue.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';

import '../../helpers/fixtures.dart';

void main() {
  final songs = [for (var i = 1; i <= 5; i++) song(i)];
  List<int> ids(PlaybackQueue q) => [for (final s in q.tracks) s.id];

  group('start', () {
    test('clamps the start index', () {
      expect(PlaybackQueue.start(songs, startIndex: 99).current!.id, 5);
    });

    test('empty input gives an empty queue', () {
      final q = PlaybackQueue.start(const []);
      expect(q.isEmpty, isTrue);
      expect(q.current, isNull);
      expect(q.nextIndex(), isNull);
    });

    test('shuffle keeps the chosen song first', () {
      final q = PlaybackQueue.start(
        songs,
        startIndex: 2,
        shuffle: true,
        random: Random(7),
      );
      expect(q.current!.id, 3);
      expect(q.index, 0);
      expect(ids(q).toSet(), {1, 2, 3, 4, 5});
      expect(q.isShuffled, isTrue);
    });
  });

  group('next and previous', () {
    test('stops at the end when repeat is off', () {
      final q = PlaybackQueue.start(songs, startIndex: 4);
      expect(q.nextIndex(), isNull);
      expect(q.nextIndex(userInitiated: true), isNull);
    });

    test('wraps to the start with repeat all', () {
      final q = PlaybackQueue.start(
        songs,
        startIndex: 4,
      ).withRepeat(QueueRepeat.all);
      expect(q.nextIndex(), 0);
    });

    test('repeat one replays on completion but skip still advances', () {
      final q = PlaybackQueue.start(
        songs,
        startIndex: 1,
      ).withRepeat(QueueRepeat.one);
      expect(q.nextIndex(), 1);
      expect(q.nextIndex(userInitiated: true), 2);
    });

    test('previous wraps only when repeating', () {
      final q = PlaybackQueue.start(songs);
      expect(q.previousIndex(), isNull);
      expect(q.withRepeat(QueueRepeat.all).previousIndex(), 4);
      expect(q.jumpTo(3).previousIndex(), 2);
    });

    test('repeat cycles off -> all -> one -> off', () {
      expect(QueueRepeat.off.next, QueueRepeat.all);
      expect(QueueRepeat.all.next, QueueRepeat.one);
      expect(QueueRepeat.one.next, QueueRepeat.off);
    });
  });

  group('shuffle', () {
    test('unshuffle restores the original order and keeps the song', () {
      final shuffled = PlaybackQueue.start(
        songs,
        startIndex: 3,
      ).shuffled(Random(1));
      final restored = shuffled.unshuffled();
      expect(ids(restored), [1, 2, 3, 4, 5]);
      expect(restored.current!.id, 4);
      expect(restored.isShuffled, isFalse);
    });

    test('songs added while shuffled survive unshuffle', () {
      final q = PlaybackQueue.start(songs)
          .shuffled(Random(3))
          .insertNext(song(9))
          .append(song(10))
          .unshuffled();
      expect(ids(q), [1, 9, 2, 3, 4, 5, 10]);
    });

    test('songs removed while shuffled stay removed', () {
      final shuffled = PlaybackQueue.start(songs).shuffled(Random(3));
      final at = shuffled.tracks.indexWhere((s) => s.id == 4);
      expect(ids(shuffled.removeAt(at).unshuffled()), [1, 2, 3, 5]);
    });
  });

  group('editing', () {
    test('insertNext puts the song right after the current one', () {
      final q = PlaybackQueue.start(songs, startIndex: 1).insertNext(song(9));
      expect(ids(q), [1, 2, 9, 3, 4, 5]);
      expect(q.current!.id, 2);
    });

    test('insertNext and append start an empty queue', () {
      expect(PlaybackQueue.empty.insertNext(song(9)).current!.id, 9);
      expect(PlaybackQueue.empty.append(song(9)).current!.id, 9);
    });

    test('removing before the current song shifts the index', () {
      final q = PlaybackQueue.start(songs, startIndex: 3).removeAt(0);
      expect(q.current!.id, 4);
      expect(q.index, 2);
    });

    test('removing the current song makes the next one current', () {
      final q = PlaybackQueue.start(songs, startIndex: 1).removeAt(1);
      expect(q.current!.id, 3);
    });

    test('removing the current last song steps back', () {
      final q = PlaybackQueue.start(songs, startIndex: 4).removeAt(4);
      expect(q.current!.id, 4);
    });

    test('removing the only song empties the queue', () {
      final q = PlaybackQueue.start([song(1)]).removeAt(0);
      expect(q.isEmpty, isTrue);
    });

    test('moving the current song follows it', () {
      final q = PlaybackQueue.start(songs).move(0, 3);
      expect(ids(q), [2, 3, 4, 1, 5]);
      expect(q.current!.id, 1);
    });

    test('moving a song across the current one keeps the current song', () {
      final down = PlaybackQueue.start(songs, startIndex: 2).move(0, 4);
      expect(down.current!.id, 3);
      final up = PlaybackQueue.start(songs, startIndex: 2).move(4, 0);
      expect(up.current!.id, 3);
    });

    test('rejects invalid positions', () {
      final q = PlaybackQueue.start(songs);
      expect(() => q.removeAt(9), throwsRangeError);
      expect(() => q.move(0, 9), throwsRangeError);
      expect(() => q.jumpTo(-1), throwsRangeError);
    });
  });

  test('upNext lists the songs after the current one', () {
    final q = PlaybackQueue.start(songs, startIndex: 2);
    expect([for (final s in q.upNext) s.id], [4, 5]);
  });
}
