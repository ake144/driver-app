import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/rating_controller.dart';
import '../../models/rating_models.dart';

class DriverRatingsScreen extends StatefulWidget {
  const DriverRatingsScreen({Key? key}) : super(key: key);

  @override
  State<DriverRatingsScreen> createState() => _DriverRatingsScreenState();
}

class _DriverRatingsScreenState extends State<DriverRatingsScreen> {
  late RatingController _controller;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller = Get.put(RatingController());
    _controller.loadRatingStats();
    _controller.loadRatings();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _controller.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Ratings'),
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'filter_5') _controller.filterByRating(5.0);
              if (value == 'filter_4') _controller.filterByRating(4.0);
              if (value == 'filter_3') _controller.filterByRating(3.0);
              if (value == 'clear') _controller.filterByRating(null);
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: 'clear',
                child: Text('Clear Filter'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'filter_5',
                child: Text('5 Stars Only'),
              ),
              const PopupMenuItem(
                value: 'filter_4',
                child: Text('4+ Stars'),
              ),
              const PopupMenuItem(
                value: 'filter_3',
                child: Text('3+ Stars'),
              ),
            ],
          ),
        ],
      ),
      body: Obx(() {
        if (_controller.isLoading.value &&
            _controller.ratingStats.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: () async {
            _controller.loadRatingStats();
            _controller.loadRatings(refresh: true);
          },
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Rating Stats Header
              SliverToBoxAdapter(
                child: _buildRatingStatsCard(),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 8)),

              // Ratings List
              if (_controller.ratings.isEmpty &&
                  !_controller.isLoading.value)
                SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.star_outline,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No ratings yet',
                            style:
                                Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Complete more deliveries to receive ratings',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[500],
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == _controller.ratings.length) {
                        return _controller.isLoading.value
                            ? const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              )
                            : const SizedBox.shrink();
                      }

                      final rating = _controller.ratings[index];
                      return RatingTile(
                        rating: rating,
                        controller: _controller,
                        onTap: () => _showRatingDetails(rating),
                      );
                    },
                    childCount: _controller.ratings.length +
                        (_controller.isLoading.value ? 1 : 0),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildRatingStatsCard() {
    return Obx(() {
      final stats = _controller.ratingStats.value;
      if (stats == null) {
        return const SizedBox.shrink();
      }

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overall Rating
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Overall Rating',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              stats.averageRating.toStringAsFixed(1),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineLarge
                                  ?.copyWith(
                                    color: _controller
                                        .getRatingColor(stats.averageRating),
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(width: 8),
                            _buildStarRating(stats.averageRating),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Total Ratings',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          stats.totalRatings.toString(),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Acceptance Rate
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Acceptance Rate',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value:
                                  stats.acceptancePercentage / 100,
                              minHeight: 8,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                stats.acceptancePercentage >= 80
                                    ? Colors.green
                                    : stats.acceptancePercentage >= 60
                                        ? Colors.orange
                                        : Colors.red,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${stats.acceptancePercentage.toStringAsFixed(1)}%',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Rating Distribution
                _buildRatingDistribution(stats),
                if (stats.topTags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildTopTags(stats),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildRatingDistribution(RatingStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rating Breakdown',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 8),
        ...[5, 4, 3, 2, 1].map((star) {
          final count = stats.ratingDistribution[star] ?? 0;
          final percentage = stats.totalRatings > 0
              ? (count / stats.totalRatings) * 100
              : 0.0;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  child: Row(
                    children: [
                      Text('$star', style: const TextStyle(fontSize: 12)),
                      const Icon(Icons.star, size: 12, color: Colors.amber),
                    ],
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      minHeight: 6,
                      backgroundColor: Colors.grey[300],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.amber,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 30,
                  child: Text(
                    count.toString(),
                    style: Theme.of(context).textTheme.labelSmall,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildTopTags(RatingStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Top Qualities',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: stats.topTags.take(4).map((tag) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withAlpha(26),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 14, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    tag,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStarRating(double rating) {
    return Row(
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_outline,
          color: Colors.amber,
          size: 20,
        );
      }),
    );
  }

  void _showRatingDetails(DriverRating rating) {
    Get.dialog(
      Dialog(
        child: RatingDetailsDialog(
          rating: rating,
        ),
      ),
    );
  }
}

class RatingTile extends StatelessWidget {
  final DriverRating rating;
  final RatingController controller;
  final VoidCallback onTap;

  const RatingTile({
    Key? key,
    required this.rating,
    required this.controller,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Name and Rating
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (rating.customerImage != null)
                    CircleAvatar(
                      backgroundImage: NetworkImage(rating.customerImage!),
                      radius: 24,
                    )
                  else
                    CircleAvatar(
                      radius: 24,
                      child: Text(rating.customerName[0].toUpperCase()),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rating.customerName,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            ..._buildStarIcons(rating.rating),
                            const SizedBox(width: 8),
                            Text(
                              rating.rating.toStringAsFixed(1),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: controller.getRatingColor(rating.rating),
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _formatDate(rating.createdAt),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
              if (rating.review != null && rating.review!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  rating.review!,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (rating.tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: rating.tags.take(3).map((tag) {
                    return Chip(
                      label: Text(tag),
                      labelStyle: Theme.of(context).textTheme.labelSmall,
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildStarIcons(double rating) {
    return List.generate(5, (index) {
      return Icon(
        index < rating ? Icons.star : Icons.star_outline,
        color: Colors.amber,
        size: 16,
      );
    });
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

class RatingDetailsDialog extends StatelessWidget {
  final DriverRating rating;

  const RatingDetailsDialog({
    Key? key,
    required this.rating,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                if (rating.customerImage != null)
                  CircleAvatar(
                    backgroundImage: NetworkImage(rating.customerImage!),
                    radius: 32,
                  )
                else
                  CircleAvatar(
                    radius: 32,
                    child: Text(rating.customerName[0].toUpperCase(),
                        style: const TextStyle(fontSize: 20)),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rating.customerName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          ...List.generate(5, (index) {
                            return Icon(
                              index < rating.rating
                                  ? Icons.star
                                  : Icons.star_outline,
                              color: Colors.amber,
                              size: 18,
                            );
                          }),
                          const SizedBox(width: 8),
                          Text(
                            rating.rating.toStringAsFixed(1),
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Review
            if (rating.review != null && rating.review!.isNotEmpty) ...[
              Text(
                'Review',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Text(
                rating.review!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
            ],
            // Tags
            if (rating.tags.isNotEmpty) ...[
              Text(
                'Highlighted Qualities',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: rating.tags.map((tag) {
                  return Chip(label: Text(tag));
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
            // Date
            Text(
              'Rated on ${rating.createdAt.toString().split(' ')[0]}',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            // Close button
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () => Get.back(),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
