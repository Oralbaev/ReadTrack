import '../../../core/api/json_fields.dart';

enum ReadingStatus {
  wantToRead('Want to read'),
  reading('Reading'),
  finished('Finished');

  const ReadingStatus(this.label);
  final String label;
}

class LibraryEntry {
  const LibraryEntry({
    this.id = '',
    required this.bookId,
    required this.title,
    this.coverUrl,
    required this.status,
    this.totalPages,
    required this.pagesRead,
    this.rating,
    this.review,
    required this.createdAt,
    this.finishedAt,
    required this.userId,
  });

  final String id;
  final String bookId;
  final String title;
  final String? coverUrl;
  final ReadingStatus status;
  final int? totalPages;
  final int pagesRead;
  final int? rating;
  final String? review;
  final DateTime createdAt;
  final DateTime? finishedAt;
  final String userId;

  double? get readingProgress => switch (totalPages) {
    final int total when total > 0 => pagesRead / total,
    _ => null,
  };
  int? get percentageCompleted =>
      (readingProgress == null) ? null : ((readingProgress ?? 0) * 100).round();
  int? get remainingPages =>
      totalPages == null ? null : (totalPages ?? 0) - pagesRead;

  factory LibraryEntry.fromJson(Json json) {
    final status = requiredField<String>(json, 'status');
    final total = integer(json, 'totalPages');
    final read =
        integer(json, 'pagesRead') ??
        (throw const FormatException('pagesRead'));
    final rating = integer(json, 'rating');
    if (total != null && total <= 0) throw const FormatException('totalPages');
    if (read < 0 || (total != null && read > total)) {
      throw const FormatException('pagesRead');
    }
    if (rating != null && (rating < 1 || rating > 5)) {
      throw const FormatException('rating');
    }
    return LibraryEntry(
      id: requiredField<String>(json, 'id'),
      bookId: requiredField<String>(json, 'bookId'),
      title: requiredField<String>(json, 'title'),
      coverUrl: field<String>(json, 'coverUrl'),
      status: ReadingStatus.values.firstWhere(
        (item) => item.name == status,
        orElse: () => throw const FormatException('status'),
      ),
      totalPages: total,
      pagesRead: read,
      rating: rating,
      review: field<String>(json, 'review'),
      createdAt:
          date(json, 'createdAt') ?? (throw const FormatException('createdAt')),
      finishedAt: date(json, 'finishedAt'),
      userId: requiredField<String>(json, 'userId'),
    );
  }

  LibraryEntry copyWith({String? id}) => LibraryEntry(
    id: id ?? this.id,
    bookId: bookId,
    title: title,
    coverUrl: coverUrl,
    status: status,
    totalPages: totalPages,
    pagesRead: pagesRead,
    rating: rating,
    review: review,
    createdAt: createdAt,
    finishedAt: finishedAt,
    userId: userId,
  );

  Json toJson() => {
    if (id.isNotEmpty) 'id': id,
    'bookId': bookId,
    'title': title,
    'coverUrl': coverUrl,
    'status': status.name,
    'totalPages': totalPages,
    'pagesRead': pagesRead,
    'rating': rating,
    'review': review,
    'createdAt': createdAt.toIso8601String(),
    'finishedAt': finishedAt?.toIso8601String(),
    'userId': userId,
  };
}
