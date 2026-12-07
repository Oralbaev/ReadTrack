import '../../library/models/library_entry.dart';

class ReadingStatistics {
  const ReadingStatistics({
    required this.totalBooks,
    required this.wantToRead,
    required this.reading,
    required this.finished,
    required this.pagesRead,
    required this.averageRating,
    required this.finishedThisYear,
  });

  final int totalBooks;
  final int wantToRead;
  final int reading;
  final int finished;
  final int pagesRead;
  final double? averageRating;
  final int finishedThisYear;

  factory ReadingStatistics.fromEntries(
    Iterable<LibraryEntry> entries,
    int year,
  ) {
    var want = 0,
        reading = 0,
        finished = 0,
        pages = 0,
        totalRatings = 0,
        rated = 0,
        thisYear = 0;
    for (final entry in entries) {
      switch (entry.status) {
        case ReadingStatus.wantToRead:
          want++;
        case ReadingStatus.reading:
          reading++;
        case ReadingStatus.finished:
          finished++;
          if (entry.finishedAt?.toLocal().year == year) thisYear++;
      }
      pages += entry.pagesRead;
      if (entry.rating case final rating?) {
        rated++;
        totalRatings += rating;
      }
    }
    return ReadingStatistics(
      totalBooks: want + reading + finished,
      wantToRead: want,
      reading: reading,
      finished: finished,
      pagesRead: pages,
      averageRating: rated == 0 ? null : totalRatings / rated,
      finishedThisYear: thisYear,
    );
  }

  double annualGoalProgress(int goal) =>
      goal <= 0 ? 0 : (finishedThisYear / goal).clamp(0, 1);
}
