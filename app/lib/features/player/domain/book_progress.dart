import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_progress.freezed.dart';

@freezed
abstract class BookProgress with _$BookProgress {
  const factory BookProgress({
    @Default(0) int currentMs,

    /// Monotonic — the spoiler gate reads this, never [currentMs].
    @Default(0) int furthestMs,

    /// Last local play/update or server lastUpdate (ms epoch) — orders the
    /// Continue carousel by recency.
    @Default(0) int updatedAtMs,
  }) = _BookProgress;
}
