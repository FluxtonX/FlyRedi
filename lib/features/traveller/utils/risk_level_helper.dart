library risk_level_helper;

import '../models/trip_model.dart';
import '../data/datasources/flight_remote_datasource.dart';

/// Single source of truth for computing a flight's risk level label.
///
/// Uses live [FlightStatusModel] data if available, otherwise falls back to
/// the stored [TripTimelineItem.riskLevel] to ensure the home card and the
/// detail screen always show the same value.

enum RiskLevel { low, medium, high, critical }

class RiskLevelHelper {
  /// Returns a [RiskLevel] enum for consistent color/icon/badge logic.
  static RiskLevel compute(TripModel trip, FlightStatusModel? liveStatus,
      {int alertCount = 0}) {
    if (liveStatus != null) {
      if (liveStatus.isCancelled) return RiskLevel.critical;
      if (liveStatus.isDelayed) return RiskLevel.high;
      if (alertCount > 0) return RiskLevel.high;
      return RiskLevel.low;
    }

    if (alertCount > 0) return RiskLevel.high;

    // Fall back to stored risk level on trip or timeline
    final stored = trip.riskLevel ??
        (trip.timeline.isNotEmpty
            ? (trip.timeline.first.riskLevel ?? 'low')
            : 'low');
    switch (stored.toLowerCase()) {
      case 'critical':
        return RiskLevel.critical;
      case 'high':
        return RiskLevel.high;
      case 'medium':
        return RiskLevel.medium;
      default:
        return RiskLevel.low;
    }
  }

  /// Convenience: returns the display label string.
  static String label(TripModel trip, FlightStatusModel? liveStatus,
      {int alertCount = 0}) {
    switch (compute(trip, liveStatus, alertCount: alertCount)) {
      case RiskLevel.critical:
        return 'Critical';
      case RiskLevel.high:
        return 'High';
      case RiskLevel.medium:
        return 'Medium';
      case RiskLevel.low:
        return 'Low';
    }
  }

  /// Convenience: badge text used in risk chips.
  static String badgeText(TripModel trip, FlightStatusModel? liveStatus,
      {int alertCount = 0}) {
    return '${label(trip, liveStatus, alertCount: alertCount).toUpperCase()} RISK';
  }

  /// Convenience: returns the color hex for this risk level.
  static int colorValue(TripModel trip, FlightStatusModel? liveStatus,
      {int alertCount = 0}) {
    switch (compute(trip, liveStatus, alertCount: alertCount)) {
      case RiskLevel.critical:
        return 0xFFEF4444; // red
      case RiskLevel.high:
        return 0xFFF97316; // orange
      case RiskLevel.medium:
        return 0xFFFFC229; // yellow
      case RiskLevel.low:
        return 0xFF10B981; // green
    }
  }
}
