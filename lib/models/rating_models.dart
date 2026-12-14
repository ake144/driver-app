class DriverRating {
  final String id;
  final String driverId;
  final String orderId;
  final String customerId;
  final String customerName;
  final String? customerImage;
  final double rating; // 1-5 stars
  final String? review;
  final List<String> tags; // e.g., 'On Time', 'Polite', 'Safe Driving'
  final DateTime createdAt;
  final DateTime? updatedAt;

  DriverRating({
    required this.id,
    required this.driverId,
    required this.orderId,
    required this.customerId,
    required this.customerName,
    this.customerImage,
    required this.rating,
    this.review,
    required this.tags,
    required this.createdAt,
    this.updatedAt,
  });

  factory DriverRating.fromJson(Map<String, dynamic> json) {
    return DriverRating(
      id: json['id'] ?? '',
      driverId: json['driverId'] ?? '',
      orderId: json['orderId'] ?? '',
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? 'Anonymous',
      customerImage: json['customerImage'],
      rating: (json['rating'] ?? 0).toDouble(),
      review: json['review'],
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'driverId': driverId,
    'orderId': orderId,
    'customerId': customerId,
    'customerName': customerName,
    'customerImage': customerImage,
    'rating': rating,
    'review': review,
    'tags': tags,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
}

class RatingStats {
  final double averageRating;
  final int totalRatings;
  final Map<int, int> ratingDistribution; // {5: 45, 4: 20, 3: 10, 2: 5, 1: 2}
  final List<String> topTags; // Most common positive tags
  final DateTime lastRatingDate;

  RatingStats({
    required this.averageRating,
    required this.totalRatings,
    required this.ratingDistribution,
    required this.topTags,
    required this.lastRatingDate,
  });

  int get fiveStarCount => ratingDistribution[5] ?? 0;
  int get fourStarCount => ratingDistribution[4] ?? 0;
  int get threeStarCount => ratingDistribution[3] ?? 0;
  int get twoStarCount => ratingDistribution[2] ?? 0;
  int get oneStarCount => ratingDistribution[1] ?? 0;

  double get acceptancePercentage => totalRatings > 0
      ? ((fiveStarCount + fourStarCount) / totalRatings) * 100
      : 0;

  factory RatingStats.fromJson(Map<String, dynamic> json) {
    final distribution = <int, int>{};
    final rawDistribution = json['ratingDistribution'] as Map<dynamic, dynamic>?;
    if (rawDistribution != null) {
      rawDistribution.forEach((key, value) {
        distribution[int.parse(key.toString())] = value as int;
      });
    }

    return RatingStats(
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      totalRatings: json['totalRatings'] ?? 0,
      ratingDistribution: distribution,
      topTags: List<String>.from(json['topTags'] ?? []),
      lastRatingDate: DateTime.parse(
        json['lastRatingDate'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'averageRating': averageRating,
    'totalRatings': totalRatings,
    'ratingDistribution': ratingDistribution,
    'topTags': topTags,
    'lastRatingDate': lastRatingDate.toIso8601String(),
  };
}

class RatingSubmission {
  final String orderId;
  final double rating;
  final String? review;
  final List<String> tags;

  RatingSubmission({
    required this.orderId,
    required this.rating,
    this.review,
    required this.tags,
  });

  Map<String, dynamic> toJson() => {
    'orderId': orderId,
    'rating': rating,
    'review': review,
    'tags': tags,
  };
}

class DriverReview {
  final String id;
  final double rating;
  final String? review;
  final List<String> tags;
  final String customerName;
  final String? customerImage;
  final DateTime date;

  DriverReview({
    required this.id,
    required this.rating,
    this.review,
    required this.tags,
    required this.customerName,
    this.customerImage,
    required this.date,
  });

  factory DriverReview.fromJson(Map<String, dynamic> json) {
    return DriverReview(
      id: json['id'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      review: json['review'],
      tags: List<String>.from(json['tags'] ?? []),
      customerName: json['customerName'] ?? 'Anonymous',
      customerImage: json['customerImage'],
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
    );
  }
}

// Common rating tags
const List<String> commonRatingTags = [
  'On Time',
  'Polite',
  'Professional',
  'Safe Driving',
  'Clean Vehicle',
  'Helpful',
  'Communicative',
  'Careful with Items',
  'Friendly',
  'Efficient',
];
