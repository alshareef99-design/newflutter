class RatingItem {
  final String ratingItem;
  double rating;

  RatingItem({required this.ratingItem, this.rating = 0.0});

  factory RatingItem.fromJson(Map<String, dynamic> json) {
    return RatingItem(
      ratingItem: json['rating_item'],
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
    }
    return data;
  }
}
