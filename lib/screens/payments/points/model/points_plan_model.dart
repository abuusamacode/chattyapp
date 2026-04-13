class PointsPlanModel {
  final String planName; // Internal key used for matching (e.g. '200')
  final double price; // Raw numeric price
  final int points; // Points amount
  final String priceLabel; // Localized price string (e.g. Rs 2,829.00)
  final String displayName; // UI display name (e.g. '200 Points')

  PointsPlanModel({
    required this.planName,
    required this.price,
    required this.points,
    required this.priceLabel,
    required this.displayName,
  });
}
