import 'package:audio_service/audio_service.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';

MediaItem songToMediaItem(Song song, {Uri? artUri}) => MediaItem(
  id: '${song.id}',
  title: song.title,
  artist: song.artist,
  album: song.album,
  duration: song.duration > Duration.zero ? song.duration : null,
  artUri: artUri,
  extras: {'uri': song.uri},
);

AudioServiceRepeatMode toServiceRepeat(QueueRepeat mode) => switch (mode) {
  QueueRepeat.off => AudioServiceRepeatMode.none,
  QueueRepeat.all => AudioServiceRepeatMode.all,
  QueueRepeat.one => AudioServiceRepeatMode.one,
};

QueueRepeat fromServiceRepeat(AudioServiceRepeatMode mode) => switch (mode) {
  AudioServiceRepeatMode.none => QueueRepeat.off,
  AudioServiceRepeatMode.one => QueueRepeat.one,
  AudioServiceRepeatMode.all || AudioServiceRepeatMode.group => QueueRepeat.all,
};
