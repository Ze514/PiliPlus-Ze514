/// 记录 seek 期间的临时暂停与「完成后是否恢复播放」的意图。
///
/// - 只有开始 seek 前正在播放时才需要恢复；原本暂停则保持暂停，不自动恢复。
/// - generation 区分连续/快速多次 seek，只有最后一次 seek 的完成回调可以恢复。
final class SeekPauseState {
  bool _resumePending = false;
  int _generation = 0;

  bool get hasPendingResume => _resumePending;

  int get generation => _generation;

  /// 开始一次 seek。若 [playing] 为 true 返回 true（调用方应立即临时暂停），
  /// 并记下之后需要恢复播放；原本暂停时保持 pending 不变并返回 false。
  bool beginSeek({required bool playing}) {
    if (playing) {
      _resumePending = true;
      return true;
    }
    return false;
  }

  /// 提交一次 seek，返回新代际；旧代际的完成回调会被忽略。
  int commitSeek() => ++_generation;

  /// [generation] 是否仍是最新一次 seek 且还等待恢复。
  bool shouldResume(int generation) =>
      generation == _generation && _resumePending;

  /// 消费 [generation] 对应的恢复意图；只有最新一次 seek 且仍在等待时返回 true。
  bool takeResume(int generation) {
    if (!shouldResume(generation)) return false;
    _resumePending = false;
    return true;
  }

  /// 本次 seek 失败或超时：仅当仍是最新一次 seek 时放弃恢复。
  void abort(int generation) {
    if (generation == _generation) _resumePending = false;
  }

  /// 用户主动暂停/播放、取消拖动或换源时调用：放弃待恢复，但不使已经
  /// 提交的 seek 失效（seek 本身仍然应该执行）。
  void clear() {
    _resumePending = false;
  }
}

/// 判断 seek 后的播放位置是否已到达目标位置，用于等待新位置可播放。
///
/// 目标超过已知时长时按片尾计算；[position] 与目标相差在 [tolerance] 内即
/// 认为到达。时长未知（null / 0）时不做片尾夹取，按原目标比较。
bool isSeekTargetReached({
  required Duration position,
  required Duration target,
  Duration? duration,
  Duration tolerance = const Duration(seconds: 1),
}) {
  if (target < Duration.zero) return true;
  final effectiveTarget =
      duration != null && duration > Duration.zero && target > duration
      ? duration
      : target;
  return (position - effectiveTarget).abs() <= tolerance;
}
