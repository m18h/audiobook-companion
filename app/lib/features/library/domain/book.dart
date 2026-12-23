import 'package:freezed_annotation/freezed_annotation.dart';

part 'book.freezed.dart';

enum CompanionStatus { none, queued, processing, paused, ready, failed }

@freezed
abstract class Book with _$Book {
  const factory Book({
    required String id,
    required String title,
    required String author,
    required int durationMs,
    String? seriesName,
    int? seriesNum,
    String? coverUrl,
    String? description,
    @Default(CompanionStatus.none) CompanionStatus companionStatus,
  }) = _Book;

  const Book._();

  bool get inSeries => seriesName != null;
}

@freezed
abstract class Chapter with _$Chapter {
  const factory Chapter({
    required String bookId,
    required int idx,
    required String title,
    required int startMs,
    required int endMs,
    required String summary,
  }) = _Chapter;

  const Chapter._();

  int get durationMs => endMs - startMs;
}
