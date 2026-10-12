class ClaimModel {
  final String id;
  final String flightCode;
  final String airline;
  final String disruptionType;
  final String status;
  final double progress;
  final String? compensationAmount;
  final String? tripId;
  final String? flightDate;
  final String? route;

  ClaimModel({
    required this.id,
    required this.flightCode,
    required this.airline,
    required this.disruptionType,
    required this.status,
    required this.progress,
    this.compensationAmount,
    this.tripId,
    this.flightDate,
    this.route,
  });

  factory ClaimModel.fromJson(Map<String, dynamic> json) {
    final booking = json['booking'] is Map ? json['booking'] as Map : const {};
    final rawProgress = (json['progress'] as num?)?.toDouble() ?? 0;
    return ClaimModel(
      id: json['_id'] ?? json['id'] ?? '',
      flightCode: json['flightCode'] ?? '',
      airline: json['airline'] ?? '',
      disruptionType: json['disruptionType'] ?? '',
      status: json['status'] ?? 'PENDING',
      progress:
          (rawProgress > 1 ? rawProgress / 100 : rawProgress).clamp(0.0, 1.0),
      tripId: json['tripId'] ?? booking['tripId'],
      flightDate: json['flightDate'] ?? booking['departureDate'],
      route: json['route'] ??
          (booking['origin'] != null && booking['destination'] != null
              ? '${booking['origin']} → ${booking['destination']}'
              : null),
      compensationAmount: json['compensationAmount'],
    );
  }
}
