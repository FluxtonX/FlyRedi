class TripTimelineItem {
  final bool isFlight;
  final String? duration;
  final String? riskLevel;
  final String? riskColor;
  final String? info;
  final String? airlineCode;
  final String? from;
  final String? to;
  final String? fromTime;
  final String? toTime;
  final String? date;
  final String? delayProb;
  final int? activeAlerts;

  TripTimelineItem({
    required this.isFlight,
    this.duration,
    this.riskLevel,
    this.riskColor,
    this.info,
    this.airlineCode,
    this.from,
    this.to,
    this.fromTime,
    this.toTime,
    this.date,
    this.delayProb,
    this.activeAlerts,
  });

  factory TripTimelineItem.fromJson(Map<String, dynamic> json) {
    return TripTimelineItem(
      isFlight: json['isFlight'] ?? false,
      duration: json['duration'],
      riskLevel: json['riskLevel'],
      riskColor: json['riskColor'],
      info: json['info'],
      airlineCode: json['airlineCode'],
      from: json['from'],
      to: json['to'],
      fromTime: json['fromTime'],
      toTime: json['toTime'],
      date: json['date'],
      delayProb: json['delayProb'],
      activeAlerts: json['activeAlerts'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isFlight': isFlight,
      'duration': duration,
      'riskLevel': riskLevel,
      'riskColor': riskColor,
      'info': info,
      'airlineCode': airlineCode,
      'from': from,
      'to': to,
      'fromTime': fromTime,
      'toTime': toTime,
      'date': date,
      'delayProb': delayProb,
      'activeAlerts': activeAlerts,
    };
  }
}

class TripModel {
  final String id;
  final String userId;
  final String tripName;
  final String flightNumber;
  final String origin;
  final String destination;
  final String departureDate;
  final String? bookingReference;
  final String? totalDuration;
  final int stops;
  final List<TripTimelineItem> timeline;
  final bool trackingEnabled;
  final String status;
  final String? lastTrackedAt;
  final String? shareToken;
  final bool isShared;
  final String? riskLevel;
  final int delayMinutes;
  final bool resolutionDismissed;

  TripModel({
    required this.id,
    required this.userId,
    required this.tripName,
    required this.flightNumber,
    required this.origin,
    required this.destination,
    required this.departureDate,
    this.bookingReference,
    this.totalDuration,
    required this.stops,
    required this.timeline,
    required this.trackingEnabled,
    required this.status,
    this.lastTrackedAt,
    this.shareToken,
    required this.isShared,
    this.riskLevel,
    this.delayMinutes = 0,
    this.resolutionDismissed = false,
  });

  factory TripModel.fromJson(Map<String, dynamic> json) {
    final timelineList = json['timeline'] as List? ?? [];

    final timelineItems = timelineList
        .map((item) => TripTimelineItem.fromJson(item as Map<String, dynamic>))
        .toList();

    return TripModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      tripName: json['tripName'] ?? '',
      flightNumber: json['flightNumber'] ?? json['tripName'] ?? '',
      origin: json['origin'] ?? '',
      destination: json['destination'] ?? '',
      departureDate: json['departureDate'] ?? json['totalDuration'] ?? '',
      bookingReference: json['bookingReference'],
      totalDuration: json['totalDuration'],
      stops: json['stops'] ?? 0,
      timeline: timelineItems,
      trackingEnabled: json['trackingEnabled'] ?? false,
      status: json['status'] ?? 'planned',
      lastTrackedAt: json['lastTrackedAt'],
      shareToken: json['shareToken'],
      isShared: json['isShared'] ?? false,
      riskLevel: json['riskLevel'],
      delayMinutes: (json['delayMinutes'] as num?)?.toInt() ?? 0,
      resolutionDismissed: json['resolutionDismissed'] == true,
    );
  }

  bool get isFinished {
    final statusLower = status.toLowerCase();
    return statusLower == 'landed' ||
        statusLower == 'completed' ||
        statusLower == 'cancelled' ||
        statusLower == 'canceled';
  }

  bool get isActiveMonitored => trackingEnabled && !isFinished;
}
