import 'package:flutter/material.dart';

import '../models/evaluation.dart';
import '../services/feedback_repository.dart';
import '../widgets/school_doodle_background.dart';

class RatingsSummaryScreen extends StatefulWidget {
  const RatingsSummaryScreen({
    super.key,
    required this.evaluations,
    required this.repository,
    required this.onThemeToggle,
  });

  final List<Evaluation> evaluations;
  final FeedbackRepository repository;
  final VoidCallback onThemeToggle;

  @override
  State<RatingsSummaryScreen> createState() => _RatingsSummaryScreenState();
}

class _RatingsSummaryScreenState extends State<RatingsSummaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final Stream<List<RatingRecord>> _ratingsStream;
  String _query = '';
  bool _minimumResponsesOnly = false;
  _RatingSortOrder _sortOrder = _RatingSortOrder.highestRated;

  @override
  void initState() {
    super.initState();
    _ratingsStream = widget.repository.watchRatings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Rating Summary'),
        actions: [
          IconButton(
            onPressed: widget.onThemeToggle,
            tooltip: colorScheme.brightness == Brightness.dark
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            icon: Icon(
              colorScheme.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: SchoolDoodleBackground()),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: StreamBuilder<List<RatingRecord>>(
                stream: _ratingsStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Could not load Firebase ratings: ${snapshot.error}',
                        ),
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final ratings = snapshot.data!;
                  final query = _query.trim().toLowerCase();
                  final searchMatches = widget.evaluations.where((evaluation) {
                    return evaluation.teacherName.toLowerCase().contains(
                          query,
                        ) ||
                        evaluation.subject.toLowerCase().contains(query);
                  }).toList();
                  final visibleEvaluations = searchMatches.where((evaluation) {
                    final responseCount = _ratingsFor(evaluation, ratings).length;
                    return !_minimumResponsesOnly || responseCount >= 5;
                  }).toList();
                  _sortEvaluations(visibleEvaluations, ratings);

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    children: [
                      Card(
                        color: colorScheme.tertiaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'All Teacher Ratings',
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${visibleEvaluations.length} of '
                                '${widget.evaluations.length} teachers',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                key: const Key('ratings-search'),
                                controller: _searchController,
                                onChanged: (value) =>
                                    setState(() => _query = value),
                                decoration: InputDecoration(
                                  hintText: 'Search teachers or subjects',
                                  prefixIcon: const Icon(Icons.search),
                                  suffixIcon: _query.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: 'Clear search',
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() => _query = '');
                                          },
                                          icon: const Icon(Icons.close),
                                        ),
                                  border: const OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<_RatingSortOrder>(
                                key: const Key('ratings-sort-order'),
                                initialValue: _sortOrder,
                                decoration: const InputDecoration(
                                  labelText: 'Sort by',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.sort),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: _RatingSortOrder.highestRated,
                                    child: Text('Highest rated'),
                                  ),
                                  DropdownMenuItem(
                                    value: _RatingSortOrder.mostResponses,
                                    child: Text('Most responses'),
                                  ),
                                  DropdownMenuItem(
                                    value: _RatingSortOrder.name,
                                    child: Text('Name A–Z'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _sortOrder = value);
                                  }
                                },
                              ),
                              const SizedBox(height: 4),
                              FilterChip(
                                key: const Key('response-filter'),
                                avatar: const Icon(Icons.filter_list),
                                label: const Text('At least 5 responses'),
                                selected: _minimumResponsesOnly,
                                onSelected: (selected) => setState(
                                  () => _minimumResponsesOnly = selected,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (visibleEvaluations.isEmpty)
                        _NoRatingsResults(
                          hasQuery: _query.isNotEmpty,
                          excludedByResponseFilter:
                              _minimumResponsesOnly && searchMatches.isNotEmpty,
                        )
                      else
                        for (final evaluation in visibleEvaluations)
                          _TeacherRatingTile(
                            evaluation: evaluation,
                            ratings: _ratingsFor(evaluation, ratings),
                          ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<RatingRecord> _ratingsFor(
    Evaluation evaluation,
    List<RatingRecord> ratings,
  ) {
    return ratings
        .where((rating) => rating.teacherId == evaluation.id)
        .toList();
  }

  void _sortEvaluations(
    List<Evaluation> evaluations,
    List<RatingRecord> ratings,
  ) {
    double averageFor(Evaluation evaluation) {
      final teacherRatings = _ratingsFor(evaluation, ratings);
      if (teacherRatings.isEmpty) return 0;
      return teacherRatings
              .map((rating) => rating.rating)
              .reduce((a, b) => a + b) /
          teacherRatings.length;
    }

    int responseCountFor(Evaluation evaluation) =>
        _ratingsFor(evaluation, ratings).length;

    evaluations.sort((a, b) {
      final comparison = switch (_sortOrder) {
        _RatingSortOrder.highestRated =>
          averageFor(b).compareTo(averageFor(a)),
        _RatingSortOrder.mostResponses =>
          responseCountFor(b).compareTo(responseCountFor(a)),
        _RatingSortOrder.name =>
          a.teacherName.toLowerCase().compareTo(b.teacherName.toLowerCase()),
      };
      return comparison == 0
          ? a.teacherName.toLowerCase().compareTo(
              b.teacherName.toLowerCase(),
            )
          : comparison;
    });
  }
}

enum _RatingSortOrder { highestRated, mostResponses, name }

class _NoRatingsResults extends StatelessWidget {
  const _NoRatingsResults({
    required this.hasQuery,
    required this.excludedByResponseFilter,
  });

  final bool hasQuery;
  final bool excludedByResponseFilter;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(
              hasQuery ? Icons.search_off : Icons.filter_alt_off_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              excludedByResponseFilter
                  ? 'No teachers meet the response filter'
                  : hasQuery
                  ? 'No teachers match your search'
                  : 'No teachers meet this filter',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              excludedByResponseFilter || !hasQuery
                  ? 'Turn off the response filter to see more teachers.'
                  : 'Try another name or subject.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeacherRatingTile extends StatelessWidget {
  const _TeacherRatingTile({required this.evaluation, required this.ratings});

  final Evaluation evaluation;
  final List<RatingRecord> ratings;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final average = ratings.isEmpty
        ? 0.0
        : ratings.map((rating) => rating.rating).reduce((a, b) => a + b) /
              ratings.length;
    final name = evaluation.teacherName
        .replaceAll(RegExp(r'^(Dr\.|Prof\.|Ms\.|Mr\.|Engr\.)\s*'), '')
        .trim();

    return Card(
      color: colorScheme.tertiaryContainer,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        leading: CircleAvatar(
          child: Text(name.isEmpty ? '?' : name.substring(0, 1)),
        ),
        title: Text(evaluation.teacherName),
        subtitle: Text(evaluation.subject),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  ratings.isEmpty ? '—' : average.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            Text(
              '${ratings.length} responses',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Divider(height: 1),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Rating distribution',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 8),
          if (ratings.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'No ratings yet',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (var star = 5; star >= 1; star--)
              _RatingDistributionRow(star: star, ratings: ratings),
        ],
      ),
    );
  }
}

class _RatingDistributionRow extends StatelessWidget {
  const _RatingDistributionRow({required this.star, required this.ratings});

  final int star;
  final List<RatingRecord> ratings;

  @override
  Widget build(BuildContext context) {
    final count = ratings.where((rating) => rating.rating == star).length;
    final fraction = count / ratings.length;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              '$star ★',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 7,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: colorScheme.surfaceContainerHighest,
              color: colorScheme.primary,
            ),
          ),
          SizedBox(
            width: 36,
            child: Text('$count', textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
