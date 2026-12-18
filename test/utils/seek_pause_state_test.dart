import 'package:PiliPlus/plugin/pl_player/utils/seek_pause_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SeekPauseState', () {
    test('seek while playing pauses and resumes after completion', () {
      final state = SeekPauseState();
      expect(state.beginSeek(playing: true), isTrue);
      expect(state.hasPendingResume, isTrue);
      final generation = state.commitSeek();
      expect(state.shouldResume(generation), isTrue);
      expect(state.takeResume(generation), isTrue);
      expect(state.hasPendingResume, isFalse);
      expect(state.takeResume(generation), isFalse);
    });

    test('seek while already paused stays paused and never auto-resumes', () {
      final state = SeekPauseState();
      expect(state.beginSeek(playing: false), isFalse);
      final generation = state.commitSeek();
      expect(state.shouldResume(generation), isFalse);
      expect(state.takeResume(generation), isFalse);
    });

    test('rapid seeks: only the latest completion resumes', () {
      final state = SeekPauseState();
      expect(state.beginSeek(playing: true), isTrue);
      final first = state.commitSeek();
      // 上一次 seek 还在等待时再次提交：此时播放器已经被临时暂停
      expect(state.beginSeek(playing: false), isFalse);
      final second = state.commitSeek();
      expect(state.shouldResume(first), isFalse);
      expect(state.takeResume(first), isFalse);
      expect(state.hasPendingResume, isTrue);
      expect(state.takeResume(second), isTrue);
    });

    test('abort only clears the latest seek', () {
      final state = SeekPauseState();
      state.beginSeek(playing: true);
      final first = state.commitSeek();
      final second = state.commitSeek();
      state.abort(first);
      expect(state.hasPendingResume, isTrue);
      state.abort(second);
      expect(state.hasPendingResume, isFalse);
      expect(state.takeResume(second), isFalse);
    });

    test('clear cancels pending resume without invalidating the seek', () {
      final state = SeekPauseState();
      state.beginSeek(playing: true);
      final generation = state.commitSeek();
      state.clear();
      expect(state.generation, generation);
      expect(state.hasPendingResume, isFalse);
      expect(state.takeResume(generation), isFalse);
    });

    test('pending resume survives a new seek while temporarily paused', () {
      final state = SeekPauseState();
      state.beginSeek(playing: true);
      state.commitSeek();
      expect(state.beginSeek(playing: false), isFalse);
      final generation = state.commitSeek();
      expect(state.takeResume(generation), isTrue);
    });
  });

  group('isSeekTargetReached', () {
    test('accepts position within tolerance of target', () {
      expect(
        isSeekTargetReached(
          position: const Duration(milliseconds: 99500),
          target: const Duration(seconds: 100),
        ),
        isTrue,
      );
      expect(
        isSeekTargetReached(
          position: const Duration(seconds: 98),
          target: const Duration(seconds: 100),
        ),
        isFalse,
      );
    });

    test('clamps target beyond known duration to the end', () {
      expect(
        isSeekTargetReached(
          position: const Duration(seconds: 60),
          target: const Duration(seconds: 100),
          duration: const Duration(seconds: 60),
        ),
        isTrue,
      );
    });

    test('unknown duration compares against the original target', () {
      expect(
        isSeekTargetReached(
          position: const Duration(seconds: 100),
          target: const Duration(seconds: 100),
          duration: Duration.zero,
        ),
        isTrue,
      );
      expect(
        isSeekTargetReached(
          position: Duration.zero,
          target: const Duration(seconds: 100),
          duration: Duration.zero,
        ),
        isFalse,
      );
    });

    test('negative target is always ready', () {
      expect(
        isSeekTargetReached(
          position: Duration.zero,
          target: const Duration(seconds: -1),
        ),
        isTrue,
      );
    });
  });
}
