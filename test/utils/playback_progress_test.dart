import 'package:PiliPlus/models_new/history/history.dart';
import 'package:PiliPlus/models_new/history/list.dart';
import 'package:PiliPlus/utils/playback_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlaybackProgress ms', () {
    test('last 1 second counts as completed', () {
      expect(PlaybackProgress.isCompletedMs(99000, 100000), isTrue);
      expect(PlaybackProgress.isCompletedMs(98999, 100000), isFalse);
      expect(PlaybackProgress.isCompletedMs(100000, 100000), isTrue);
      expect(PlaybackProgress.isCompletedMs(120000, 100000), isTrue);
    });

    test('invalid or unknown duration never counts as completed', () {
      expect(PlaybackProgress.isCompletedMs(null, 100000), isFalse);
      expect(PlaybackProgress.isCompletedMs(99000, null), isFalse);
      expect(PlaybackProgress.isCompletedMs(99000, 0), isFalse);
      expect(PlaybackProgress.isCompletedMs(99000, -1), isFalse);
    });

    test('start position resets to zero inside the last 1 second', () {
      expect(PlaybackProgress.startPositionMs(99000, 100000), 0);
      expect(PlaybackProgress.startPositionMs(98800, 100000), 98800);
      expect(PlaybackProgress.startPositionMs(0, 100000), 0);
      expect(PlaybackProgress.startPositionMs(-5, 100000), 0);
      expect(PlaybackProgress.startPositionMs(null, 100000), 0);
    });

    test('start position keeps progress when duration is unknown', () {
      expect(PlaybackProgress.startPositionMs(99000, null), 99000);
      expect(PlaybackProgress.startPositionMs(99000, 0), 99000);
    });
  });

  group('PlaybackProgress seconds', () {
    test('last 1 second counts as completed', () {
      expect(PlaybackProgress.isCompletedSeconds(99, 100), isTrue);
      expect(PlaybackProgress.isCompletedSeconds(98, 100), isFalse);
      expect(PlaybackProgress.isCompletedSeconds(0, 1), isTrue);
      expect(PlaybackProgress.isCompletedSeconds(99, null), isFalse);
      expect(PlaybackProgress.isCompletedSeconds(99, 0), isFalse);
    });

    test('history playbackProgress resets to zero near the end', () {
      HistoryItemModel item({int? progress, int? duration}) =>
          HistoryItemModel(
            history: History(),
            progress: progress,
            duration: duration,
          );

      expect(item(progress: 99, duration: 100).playbackProgress, 0);
      expect(item(progress: 98, duration: 100).playbackProgress, 98000);
      expect(item(progress: -1, duration: 100).playbackProgress, 0);
      expect(item(progress: 99, duration: null).playbackProgress, 99000);
    });
  });
}
