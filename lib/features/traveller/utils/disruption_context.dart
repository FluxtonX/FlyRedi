import '../models/alert_model.dart';
import '../models/trip_model.dart';
import 'airline_name_resolver.dart';

String normalizeFlightCode(String code) =>
    code.replaceAll(' ', '').toUpperCase();

bool isResolutionEvent(String event) {
  final normalized = event.toLowerCase();
  return normalized.contains('delay') || normalized.contains('cancel');
}

bool alertMatchesTrip(AlertModel alert, TripModel trip) {
  if (normalizeFlightCode(alert.flightCode) !=
      normalizeFlightCode(trip.flightNumber)) return false;
  if (alert.guardId != null && alert.guardId!.isNotEmpty)
    return alert.guardId == trip.id;
  // Flight numbers repeat daily: undated alerts cannot identify an occurrence.
  return alert.flightDate != null &&
      alert.flightDate!.split('T').first == trip.departureDate.split('T').first;
}

bool tripNeedsResolution(TripModel trip, Iterable<AlertModel> alerts) =>
    !trip.resolutionDismissed &&
    trip.status != 'resolved' &&
    (isResolutionEvent(trip.status) ||
        trip.delayMinutes > 0 ||
        alerts.any((a) =>
            alertMatchesTrip(a, trip) && isResolutionEvent(a.eventType)));

AlertModel resolutionForTrip(TripModel trip, Iterable<AlertModel> alerts) {
  final matches = alerts.where(
      (a) => alertMatchesTrip(a, trip) && isResolutionEvent(a.eventType));
  final event = matches.isNotEmpty
      ? matches.first.eventType
      : (trip.delayMinutes > 0 && !isResolutionEvent(trip.status)
          ? 'Flight Delayed'
          : trip.status);
  return AlertModel(
    id: matches.isNotEmpty ? matches.first.id : 'trip-${trip.id}',
    userId: trip.userId,
    flightCode: trip.flightNumber,
    airline: AirlineNameResolver.resolve(trip.flightNumber, ''),
    priority: 'HIGH',
    eventType: event,
    message:
        'Flight ${trip.flightNumber} (${trip.origin} → ${trip.destination}): $event',
    isRead: false,
    source: 'Sentinel',
    guardId: trip.id,
    createdAt: matches.isNotEmpty ? matches.first.createdAt : '',
    flightDate: trip.departureDate,
    scheduledDeparture:
        trip.timeline.isNotEmpty ? trip.timeline.first.fromTime : null,
    bookingReference: trip.bookingReference,
  );
}
