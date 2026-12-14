# Ratings & Reviews System

Complete driver ratings and review system for tracking customer feedback and driver performance.

## Features Implemented

✅ **Rating Models** - DriverRating, RatingStats, RatingSubmission, DriverReview
✅ **API Integration** - RatingRepository for all backend communication
✅ **State Management** - RatingController (GetX) with pagination and filtering
✅ **Ratings Screen** - Full-featured ratings display with statistics and reviews
✅ **Rating Details** - Modal dialog for viewing complete rating information
✅ **Profile Integration** - Ratings link in driver profile
✅ **Rating Distribution** - Visual breakdown of 1-5 star ratings
✅ **Top Qualities** - Display most common positive tags from customers
✅ **Acceptance Rate** - Shows percentage of 4-5 star ratings

## Data Models

### DriverRating
Represents a single customer rating of a driver:
- `id` - Unique rating identifier
- `driverId` - Driver being rated
- `orderId` - Associated order ID
- `customerId` - Customer who rated
- `customerName` - Customer display name
- `customerImage` - Optional customer avatar
- `rating` - 1-5 stars
- `review` - Optional written review text
- `tags` - List of quality tags selected by customer
- `createdAt` - Rating submission date
- `updatedAt` - Last modification date

### RatingStats
Aggregated statistics for a driver:
- `averageRating` - Mean rating (1-5)
- `totalRatings` - Total number of ratings received
- `ratingDistribution` - Count of ratings by star level
- `topTags` - Most common positive qualities
- `lastRatingDate` - Most recent rating date

**Computed Properties:**
- `acceptancePercentage` - % of 4-5 star ratings
- `fiveStarCount`, `fourStarCount`, etc.

### RatingSubmission
Data structure for submitting a new rating:
- `orderId` - Which order to rate
- `rating` - 1-5 stars
- `review` - Optional written feedback
- `tags` - Selected quality attributes

## Available Rating Tags

```dart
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
```

## API Endpoints

### Get Driver Rating Statistics
```
GET /drivers/{driverId}/ratings/stats

Response:
{
  "data": {
    "averageRating": 4.5,
    "totalRatings": 145,
    "ratingDistribution": {
      "5": 95,
      "4": 35,
      "3": 12,
      "2": 2,
      "1": 1
    },
    "topTags": ["On Time", "Polite", "Professional"],
    "lastRatingDate": "2024-08-31T10:30:00Z"
  }
}
```

### Get Driver Ratings (Paginated)
```
GET /drivers/{driverId}/ratings?page=1&limit=20&minRating=3.0

Query Parameters:
- page: Page number (default: 1)
- limit: Items per page (default: 20)
- minRating: Optional minimum rating filter

Response:
{
  "data": [
    {
      "id": "rating_id",
      "driverId": "driver_id",
      "orderId": "order_id",
      "customerId": "customer_id",
      "customerName": "John Doe",
      "rating": 5,
      "review": "Great delivery!",
      "tags": ["On Time", "Polite"],
      "createdAt": "2024-08-31T10:30:00Z"
    }
  ]
}
```

### Get Pending Ratings
```
GET /ratings/pending

Response:
{
  "data": [
    {
      "orderId": "order_123",
      "customerName": "Jane Smith",
      "amount": "AED 150",
      "deliveredAt": "2024-08-30T14:20:00Z"
    }
  ]
}
```

### Submit Rating (Customer)
```
POST /ratings

Request:
{
  "orderId": "order_123",
  "rating": 5,
  "review": "Excellent service!",
  "tags": ["On Time", "Polite", "Professional"]
}

Response:
{
  "data": {
    "id": "rating_id",
    "driverId": "driver_id",
    "rating": 5,
    "review": "Excellent service!",
    "tags": ["On Time", "Polite", "Professional"],
    "createdAt": "2024-08-31T10:30:00Z"
  }
}
```

### Update Rating (Customer)
```
PUT /ratings/{ratingId}

Request:
{
  "orderId": "order_123",
  "rating": 4,
  "review": "Updated review",
  "tags": ["On Time", "Helpful"]
}
```

### Get Single Rating
```
GET /ratings/{ratingId}
```

### Delete Rating
```
DELETE /ratings/{ratingId}
```

## UI Components

### DriverRatingsScreen
Main ratings display screen with:
- Overall rating card showing average & total count
- Acceptance rate progress indicator
- Rating distribution breakdown (5/4/3/2/1 stars)
- Top qualities/tags from customers
- Paginated list of individual ratings
- Filter menu to show only specific star ratings
- Pull-to-refresh functionality
- Empty state message

**Navigation:**
```dart
Get.toNamed(AppRoutes.ratings, arguments: {'driverId': driverId})
```

### RatingTile
Individual rating card displaying:
- Customer avatar with initials fallback
- Customer name and rating stars
- Review excerpt (max 2 lines)
- Quality tags with chip styling
- Relative time (Today, Xd ago, etc)
- Tap to view full details

### RatingDetailsDialog
Modal dialog showing complete rating:
- Full customer profile with avatar
- Complete rating text (if present)
- All selected tags in chips
- Complete date of rating
- Professional formatted layout

### Profile Integration
Quick ratings link in driver profile:
- Icon: 5-pointed star
- Title: "Your Ratings"
- Subtitle: "View customer feedback and ratings"
- Arrow indicator for navigation

## Controller Usage

```dart
// Get controller instance
final ratingController = Get.put(RatingController());

// Load stats
ratingController.loadRatingStats();

// Load paginated ratings
ratingController.loadRatings();

// Load more (pagination)
ratingController.loadMore();

// Filter by minimum rating
ratingController.filterByRating(4.0);  // 4+ stars only

// Get utilities
Color color = ratingController.getRatingColor(4.5);  // Returns color
String label = ratingController.getRatingLabel(4.5); // Returns "Very Good"
double rate = ratingController.getAcceptanceRate();   // Returns %

// Observables
ratingController.ratingStats.listen((stats) {
  print('New stats: ${stats.averageRating}');
});

ratingController.ratings.listen((ratings) {
  print('Loaded ${ratings.length} ratings');
});
```

## Rating Color & Label System

| Rating | Color | Label |
|--------|-------|-------|
| 4.5-5.0 | Green | Excellent |
| 4.0-4.4 | Light Green | Very Good |
| 3.0-3.9 | Orange | Good |
| 2.0-2.9 | Deep Orange | Fair |
| 0.0-1.9 | Red | Poor |

## Visual Components

### Rating Distribution Chart
Shows horizontal bar for each star level with:
- Star icon and count (e.g., "5 ⭐")
- Horizontal progress bar
- Percentage text

### Acceptance Rate Gauge
- Label: "Acceptance Rate"
- Progress bar (0-100%)
- Color: Green (≥80%), Orange (60-79%), Red (<60%)

### Top Qualities Section
- Displayed as green-bordered chips
- Green checkmark icon
- Up to 4 most common tags shown
- Easily scannable layout

## Common Use Cases

### Display Driver Stats on Profile
```dart
final stats = ratingController.ratingStats.value;
if (stats != null) {
  print('Rating: ${stats.averageRating}');
  print('Total Reviews: ${stats.totalRatings}');
  print('Acceptance: ${stats.acceptancePercentage}%');
}
```

### Filter High-Rated Reviews
```dart
ratingController.filterByRating(4.0); // Show only 4+ stars
```

### Get Rating Status
```dart
final color = ratingController.getRatingColor(stats.averageRating);
final label = ratingController.getRatingLabel(stats.averageRating);
```

### Pagination
```dart
// Initial load
await ratingController.loadRatings();

// Load next page
await ratingController.loadMore();

// Refresh from scratch
await ratingController.loadRatings(refresh: true);
```

## Error Handling

All operations include try-catch with user-friendly error messages:
- Network errors → "Failed to load ratings"
- Server errors → Specific backend message
- Validation errors → Descriptive feedback

Errors are displayed via GetX SnackBar with:
- Red background for errors
- Configurable duration
- Dismissible by default

## Testing

### Unit Tests
- RatingRepository: CRUD operations
- RatingController: State management, filtering, pagination
- Color/label mapping for ratings

### Integration Tests
- Load ratings from API
- Filter and sort functionality
- Pagination edge cases (empty results, single page)
- Refresh behavior

### Manual Testing
1. **View Ratings Screen:**
   - Open Profile → "Your Ratings"
   - Verify stats card displays
   - Verify ratings list shows

2. **Statistics Display:**
   - Check average rating displays correctly
   - Check star distribution is accurate
   - Check acceptance % calculates correctly

3. **Filtering:**
   - Select filter menu
   - Filter by 5 stars
   - Filter by 4+ stars
   - Clear filters

4. **Details Dialog:**
   - Tap a rating
   - Verify full review displays
   - Verify all tags shown
   - Close dialog

5. **Pagination:**
   - Scroll to bottom of list
   - Verify "load more" works
   - Check loader appears during load

6. **Empty State:**
   - Driver with no ratings shows empty message
   - Message: "No ratings yet"
   - Subtitle: "Complete more deliveries..."

## Performance Considerations

- **Pagination:** Default 20 items per page, configurable
- **Caching:** GetX reactive caching with observables
- **Images:** Network images cached by default
- **Distribution:** Pre-computed server-side, not calculated client-side

## Future Enhancements

- ⭐ Timeline view of ratings over time
- ⭐ Response system (driver replies to reviews)
- ⭐ Export ratings as PDF report
- ⭐ Comparison with team average
- ⭐ Custom date range filtering
- ⭐ Keyword analysis in reviews
- ⭐ Alert notifications for low ratings

## Architecture

```
RatingService (Singleton)
    ↓
RatingController (GetX)
    ↓
RatingRepository
    ↓
ApiClient (Dio)
    ↓
Backend API (/drivers/{id}/ratings)
```

**Data Flow:**
1. User navigates to ratings screen
2. RatingController loads stats and ratings
3. Repository makes API calls via Dio
4. GetX observables update UI reactively
5. User interacts (filter, scroll, tap)
6. Changes reflected immediately in UI

## Notes

- Ratings are read-only from driver's perspective (submitted by customers)
- Driver cannot delete or modify customer ratings
- All ratings are permanent historical records
- Stats are aggregated server-side for accuracy
- Tags are predefined (not free-form) for consistency
- Customer identity is preserved (not anonymous)

## Support

For API documentation: See backend ratings endpoints
For flutter_get: https://pub.dev/packages/get
For component styling: See app_theme.dart
