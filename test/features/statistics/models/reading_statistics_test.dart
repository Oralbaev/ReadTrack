import 'package:flutter_test/flutter_test.dart';
import 'package:readtrack/features/library/models/library_entry.dart';
import 'package:readtrack/features/statistics/models/reading_statistics.dart';

void main() {
  test(
    'aggregates reading statuses, rated books and current-year finishes',
    () {
      LibraryEntry entry(
        ReadingStatus status,
        int pages, {
        int? rating,
        DateTime? finishedAt,
      }) => LibraryEntry(
        bookId: '',
        title: 'Title',
        status: status,
        pagesRead: pages,
        rating: rating,
        createdAt: DateTime(2024),
        finishedAt: finishedAt,
        userId: 'reader',
      );
      final stats = ReadingStatistics.fromEntries([
        entry(ReadingStatus.wantToRead, 0),
        entry(ReadingStatus.reading, 20),
        entry(
          ReadingStatus.finished,
          160,
          rating: 5,
          finishedAt: DateTime(2024),
        ),
        entry(
          ReadingStatus.finished,
          180,
          rating: 3,
          finishedAt: DateTime(2025),
        ),
        entry(ReadingStatus.reading, 10, finishedAt: DateTime(2025)),
      ], 2025);
      expect(stats.totalBooks, 5);
      expect(stats.wantToRead, 1);
      expect(stats.reading, 2);
      expect(stats.finished, 2);
      expect(stats.pagesRead, 370);
      expect(stats.averageRating, 4);
      expect(stats.finishedThisYear, 1);
      expect(stats.annualGoalProgress(4), .25);
    },
  );

  test('empty collection and disabled goal have safe defaults', () {
    final stats = ReadingStatistics.fromEntries([], 2025);
    expect(stats.averageRating, isNull);
    expect(stats.annualGoalProgress(0), 0);
    expect(stats.pagesRead, 0);
  });
}
