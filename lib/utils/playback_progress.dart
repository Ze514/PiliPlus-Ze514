/// 记忆播放进度统一规则：距结尾 1 秒内视为已看完。
abstract final class PlaybackProgress {
  /// 视频最后 1 秒（毫秒）
  static const int completionThresholdMs = 1000;

  /// 视频最后 1 秒（秒）
  static const int completionThresholdSeconds = 1;

  /// 毫秒进度是否落在最后 1 秒内（duration 为 null / 0 时无法判断，返回 false）。
  static bool isCompletedMs(int? positionMs, int? durationMs) {
    if (positionMs == null || durationMs == null || durationMs <= 0) {
      return false;
    }
    return positionMs >= durationMs - completionThresholdMs;
  }

  /// 秒进度是否落在最后 1 秒内（duration 为 null / 0 时无法判断，返回 false）。
  static bool isCompletedSeconds(num? positionSeconds, num? durationSeconds) {
    if (positionSeconds == null ||
        durationSeconds == null ||
        durationSeconds <= 0) {
      return false;
    }
    return positionSeconds >=
        durationSeconds - completionThresholdSeconds;
  }

  /// 毫秒单位的记忆播放起点：已进入最后 1 秒则从 0 开始；
  /// 时长未知时无法判断是否看完，沿用原进度（进度为 0 或负数则从 0 开始）。
  static int startPositionMs(int? positionMs, int? durationMs) {
    if (positionMs == null || positionMs <= 0) return 0;
    if (isCompletedMs(positionMs, durationMs)) return 0;
    return positionMs;
  }

  /// 秒单位的记忆播放起点（历史列表等使用秒作为进度单位）。
  static int startPositionSeconds(int? positionSeconds, int? durationSeconds) {
    if (positionSeconds == null || positionSeconds <= 0) return 0;
    if (isCompletedSeconds(positionSeconds, durationSeconds)) return 0;
    return positionSeconds;
  }
}
