import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:capstone_salvador/main.dart';
import 'package:capstone_salvador/models/evaluation.dart';
import 'package:capstone_salvador/services/in_memory_feedback_repository.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
  });
  tearDown(() {
    binding.platformDispatcher.clearAccessibilityFeaturesTestValue();
  });

  testWidgets('shows teachers when Firebase is not configured', (tester) async {
    await tester.pumpWidget(const AppBootstrap());
    await tester.pumpAndSettle();

    expect(find.text('STUDENT FEEDBACK'), findsOneWidget);
    expect(find.textContaining('Dr. Ana Reyes'), findsOneWidget);
    expect(find.byKey(const Key('school-doodle-background')), findsOneWidget);
    expect(find.textContaining('Demo mode:'), findsNothing);

    await tester.tap(find.text('Ratings'));
    await tester.pumpAndSettle();
    expect(find.text('Rating Summary'), findsOneWidget);
    expect(find.byKey(const Key('school-doodle-background')), findsOneWidget);
  });

  testWidgets('shows teacher feedback screen and Firebase average', (
    tester,
  ) async {
    final repository = InMemoryFeedbackRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(StudentFeedbackApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('STUDENT FEEDBACK'), findsOneWidget);
    expect(find.text('Your evaluation'), findsOneWidget);
    expect(find.textContaining('Dr. Ana Reyes'), findsOneWidget);
    expect(find.text('4.6'), findsOneWidget);
    expect(find.text('10 responses'), findsOneWidget);

    final theme = Theme.of(
      tester.element(find.byKey(const Key('feedback-header'))),
    );
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF4F7FA));
    expect(theme.colorScheme.surface, const Color(0xFFF4F7FA));
    expect(theme.colorScheme.primaryContainer, const Color(0xFFE5F1F7));
    expect(theme.colorScheme.tertiaryContainer, Colors.white);
    expect(theme.colorScheme.onSurface, const Color(0xFF17324D));
    expect(theme.cardTheme.color, Colors.white);
    expect(theme.navigationBarTheme.backgroundColor, const Color(0xFFF4F7FA));

    final header = tester.widget<Container>(
      find.byKey(const Key('feedback-header')),
    );
    expect(
      header.decoration,
      isA<BoxDecoration>().having(
        (decoration) => decoration.color,
        'background color',
        const Color(0xFF28688F),
      ),
    );
  });

  testWidgets('switches between light and dark mode', (tester) async {
    final repository = InMemoryFeedbackRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(StudentFeedbackApp(repository: repository));
    await tester.pumpAndSettle();

    final feedbackHeader = find.byKey(const Key('feedback-header'));
    expect(
      Theme.of(tester.element(feedbackHeader)).brightness,
      Brightness.light,
    );

    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(feedbackHeader)).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(feedbackHeader)).brightness,
      Brightness.light,
    );
  });

  testWidgets('falling books move down the background', (tester) async {
    final binding = tester.binding;
    binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    final repository = InMemoryFeedbackRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(StudentFeedbackApp(repository: repository));

    final fallingBook = find.byKey(const Key('falling-book-0')).first;
    final start = tester.getTopLeft(fallingBook);
    await tester.pump(const Duration(milliseconds: 400));
    final end = tester.getTopLeft(fallingBook);

    expect(end.dy, greaterThan(start.dy));
  });

  testWidgets('keeps submit disabled until a star rating is selected', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = InMemoryFeedbackRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(StudentFeedbackApp(repository: repository));
    await tester.pumpAndSettle();

    final submitButton = tester.widget<FilledButton>(
      find.byKey(const Key('submit-feedback')),
    );
    expect(submitButton.onPressed, isNull);
    expect(await repository.watchMyFeedback().first, isEmpty);
  });

  testWidgets('searches and selects a teacher by subject', (tester) async {
    final repository = InMemoryFeedbackRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(StudentFeedbackApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('teacher-picker')));
    await tester.tap(find.byKey(const Key('teacher-picker')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('teacher-search')),
      'Database Systems',
    );
    await tester.pumpAndSettle();

    expect(find.text('Dr. Maria Lopez'), findsOneWidget);
    await tester.tap(find.text('Dr. Maria Lopez'));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Maria Lopez · Database Systems'), findsOneWidget);
  });

  testWidgets('creates feedback and updates the average', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = InMemoryFeedbackRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(StudentFeedbackApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('rating-5')));
    await tester.pump();
    expect(find.text('5 out of 5 · Excellent'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Great teaching!');
    await tester.ensureVisible(find.byKey(const Key('submit-feedback')));
    await tester.tap(find.byKey(const Key('submit-feedback')));
    await tester.pumpAndSettle();

    expect(find.text('11 responses'), findsOneWidget);
    final savedFeedback = (await repository.watchMyFeedback().first).single;
    expect(savedFeedback.rating, 5);
    expect(savedFeedback.comment, 'Great teaching!');
  });

  testWidgets('navigates to rating summary with ten dummy teachers', (
    tester,
  ) async {
    final repository = InMemoryFeedbackRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(StudentFeedbackApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ratings'));
    await tester.pumpAndSettle();

    expect(find.text('Rating Summary'), findsOneWidget);
    expect(find.text('All Teacher Ratings'), findsOneWidget);
    expect(find.text('10 of 10 teachers'), findsOneWidget);
    expect(find.text('Dr. Ana Reyes'), findsOneWidget);

    await tester.tap(find.text('Dr. Ana Reyes'));
    await tester.pumpAndSettle();
    expect(find.text('Rating distribution'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('ratings-search')));
    await tester.enterText(
      find.byKey(const Key('ratings-search')),
      'Database Systems',
    );
    await tester.pumpAndSettle();
    expect(find.text('1 of 10 teachers'), findsOneWidget);
    expect(find.text('Dr. Maria Lopez'), findsOneWidget);

    await tester.tap(find.byKey(const Key('response-filter')));
    await tester.pumpAndSettle();
    expect(find.text('0 of 10 teachers'), findsOneWidget);
    expect(find.text('No teachers meet the response filter'), findsOneWidget);
  });

  test(
    'repository supports creating, reading, updating, and deleting feedback',
    () async {
      final repository = InMemoryFeedbackRepository();
      addTearDown(repository.dispose);

      await repository.createFeedback(
        teacherId: 'ana-reyes',
        rating: 4,
        comment: 'Clear explanations',
      );
      final created = (await repository.watchMyFeedback().first).single;
      expect(created.rating, 4);
      expect(created.comment, 'Clear explanations');
      expect((await repository.watchRatings().first).last.rating, 4);

      await repository.updateFeedback(
        FeedbackEntry(
          id: created.id,
          teacherId: created.teacherId,
          rating: 5,
          comment: 'Very clear explanations',
          updatedAt: created.updatedAt,
        ),
      );
      final updated = (await repository.watchMyFeedback().first).single;
      expect(updated.rating, 5);
      expect(updated.comment, 'Very clear explanations');

      await repository.deleteFeedback(created.id);
      expect(await repository.watchMyFeedback().first, isEmpty);
      expect(
        (await repository.watchRatings().first).where(
          (rating) => rating.id == created.id,
        ),
        isEmpty,
      );
    },
  );
}
