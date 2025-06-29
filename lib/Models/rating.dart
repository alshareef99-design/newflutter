class RatingItem {
  final String ratingItem;
  double rating;
  String comment;

  RatingItem({required this.ratingItem, this.rating = 0.0, this.comment = ""});

  factory RatingItem.fromJson(Map<String, dynamic> json) {
    double rating = 0.0;
    if (json.containsKey('value')) {
      rating = (json['value'] as num).toDouble();
    } else if (json.containsKey('rating')) {
      rating = (json['rating'] as num).toDouble();
    }

    return RatingItem(
      ratingItem: json['rating_item'],
      rating: rating,
      comment: json['comment'] ?? '',
    );
  }
}

class ClientRating {
  final String docname;
  final List<RatingItem> ratings;

  ClientRating({required this.docname, required this.ratings});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['docname'] = docname;
    for (var item in ratings) {
      data[item.ratingItem] = item.rating;
      final commentKey = item.ratingItem.endsWith('_rating')
          ? item.ratingItem.replaceFirst('_rating', '_comment')
          : '${item.ratingItem}_comment';
      data[commentKey] = item.comment;
    }
    return data;
  }
}
