import 'dart:async';

import '../models/evaluation.dart';
import 'feedback_repository.dart';

class InMemoryFeedbackRepository implements FeedbackRepository {
  InMemoryFeedbackRepository()
    : _ratings = [
        for (var index = 0; index < 10; index++)
          RatingRecord(
            id: 'seed-$index',
            teacherId: 'ana-reyes',
            rating: [5, 5, 4, 5, 4, 5, 5, 4, 5, 4][index],
          ),
      ];

  final List<RatingRecord> _ratings;
  final List<FeedbackEntry> _entries = [];
  final StreamController<List<RatingRecord>> _ratingChanges =
      StreamController<List<RatingRecord>>.broadcast();
  final StreamController<List<FeedbackEntry>> _feedbackChanges =
      StreamController<List<FeedbackEntry>>.broadcast();
  int _nextId = 0;

  Stream<List<T>> _watch<T>(
    List<T> Function() current,
    StreamController<List<T>> changes,
  ) async* {
    yield current();
    yield* changes.stream;
  }

  @override
  Stream<List<RatingRecord>> watchRatings() =>
      _watch(() => List.of(_ratings), _ratingChanges);

  @override
  Stream<List<FeedbackEntry>> watchMyFeedback() =>
      _watch(() => List.of(_entries), _feedbackChanges);

  @override
  Future<void> createFeedback({
    required String teacherId,
    required int rating,
    required String comment,
  }) async {
    _validateInput(rating, comment);
    final entry = FeedbackEntry(
      id: 'entry-${_nextId++}',
      teacherId: teacherId,
      rating: rating,
      comment: comment.trim(),
      updatedAt: DateTime.now(),
    );
    _entries.add(entry);
    _ratings.add(
      RatingRecord(id: entry.id, teacherId: teacherId, rating: rating),
    );
    _publish();
  }

  @override
  Future<void> updateFeedback(FeedbackEntry entry) async {
    _validateInput(entry.rating, entry.comment);
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index < 0) throw StateError('Feedback entry not found');
    _entries[index] = entry;
    final ratingIndex = _ratings.indexWhere((item) => item.id == entry.id);
    _ratings[ratingIndex] = RatingRecord(
      id: entry.id,
      teacherId: entry.teacherId,
      rating: entry.rating,
    );
    _publish();
  }

  @override
  Future<void> deleteFeedback(String entryId) async {
    _entries.removeWhere((entry) => entry.id == entryId);
    _ratings.removeWhere((rating) => rating.id == entryId);
    _publish();
  }

  void _publish() {
    _ratingChanges.add(List.of(_ratings));
    _feedbackChanges.add(List.of(_entries));
  }

  void _validateInput(int rating, String comment) {
    if (rating < 1 || rating > 5) {
      throw ArgumentError.value(rating, 'rating', 'Must be between 1 and 5');
    }
    if (comment.trim().length > 500) {
      throw ArgumentError.value(
        comment,
        'comment',
        'Must be at most 500 characters',
      );
    }
  }

  Future<void> dispose() async {
    await _ratingChanges.close();
    await _feedbackChanges.close();
  }
}
