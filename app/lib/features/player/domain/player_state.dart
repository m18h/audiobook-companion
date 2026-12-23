import 'package:freezed_annotation/freezed_annotation.dart';

part 'player_state.freezed.dart';

/// 'off' or minutes, or end-of-chapter.
@freezed
sealed class SleepTimer with _$SleepTimer {
  const factory SleepTimer.off() = SleepTimerOff;
  const factory SleepTimer.minutes({required int remainingMs}) = SleepTimerMinutes;
  const factory SleepTimer.endOfChapter() = SleepTimerEndOfChapter;
}

@freezed
abstract class PlayerState with _$PlayerState {
  const factory PlayerState({
    String? bookId,
    @Default(0) int positionMs,
    @Default(false) bool playing,
    @Default(1.0) double speed,
    @Default(0.7) double volume,
    @Default(false) bool transcriptVisible,
    @Default(SleepTimer.off()) SleepTimer sleepTimer,
  }) = _PlayerState;

  const PlayerState._();

  static const speedSteps = [1.0, 1.25, 1.5, 2.0];
}
