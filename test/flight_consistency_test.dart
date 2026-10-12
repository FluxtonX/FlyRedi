import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:sky_rightz_360/features/traveller/models/claim_model.dart';
import 'package:sky_rightz_360/features/traveller/widgets/disruption_details_card.dart';
import 'package:sky_rightz_360/features/traveller/widgets/case_card.dart';
import 'package:sky_rightz_360/features/traveller/data/datasources/flight_remote_datasource.dart';
import 'package:sky_rightz_360/features/traveller/models/alert_model.dart';
import 'package:sky_rightz_360/features/traveller/models/trip_model.dart';
import 'package:sky_rightz_360/features/traveller/utils/disruption_context.dart';

Map<String, dynamic> flight(String origin, String destination, String date) => {
      'flight_iata': 'LH594',
      'flight_icao': 'DLH594',
      'dep_iata': origin,
      'arr_iata': destination,
      'dep_time': '$date 11:15',
      'arr_time': '$date 16:20',
      'dep_timezone': 'Europe/Berlin',
      'arr_timezone': 'Africa/Lagos',
      'status': 'active',
      'arr_delayed': 45,
    };

TripModel trip(
        {String status = 'scheduled',
        int delayMinutes = 0,
        bool dismissed = false}) =>
    TripModel(
      id: 'trip-14',
      userId: 'user',
      tripName: 'LH594',
      flightNumber: 'LH594',
      origin: 'FRA',
      destination: 'ABV',
      departureDate: '2026-08-14',
      stops: 0,
      timeline: [],
      trackingEnabled: true,
      status: status,
      isShared: false,
      riskLevel: 'high',
      delayMinutes: delayMinutes,
      resolutionDismissed: dismissed,
    );
AlertModel alert(
        {String event = 'Flight Delayed',
        String? date = '2026-08-14',
        bool read = false}) =>
    AlertModel(
      id: 'alert',
      userId: 'user',
      flightCode: 'LH 594',
      airline: 'Lufthansa',
      priority: 'HIGH',
      eventType: event,
      message: '',
      isRead: read,
      source: 'Sentinel',
      createdAt: '2026-08-14T10:00:00Z',
      flightDate: date,
    );

void main() {
  test(
      'LH594 picks the requested international occurrence, never the first domestic leg',
      () {
    final result = FlightStatusModel.fromJson({
      'response': [
        flight('ABV', 'PHC', '2026-08-14'),
        flight('FRA', 'ABV', '2026-08-14'),
      ]
    },
        flightNumber: 'LH594',
        flightDate: '2026-08-14',
        expectedOrigin: 'FRA',
        expectedDestination: 'ABV');
    expect(result.departure.iata, 'FRA');
    expect(result.arrival.iata, 'ABV');
    expect(result.statusLabel, 'In Flight');
    expect(result.delayMinutes, 45);
    expect(result.departure.scheduled, '2026-08-14T11:15');
    expect(result.arrival.timezone, 'Africa/Lagos');
  });
  test('wrong date, route, and flight are rejected', () {
    final json = {'response': flight('FRA', 'ABV', '2026-08-14')};
    expect(() => selectFlightOccurrence(json, flightDate: '2026-08-13'),
        throwsStateError);
    expect(() => selectFlightOccurrence(json, expectedOrigin: 'ABV'),
        throwsStateError);
    expect(() => selectFlightOccurrence(json, flightNumber: 'LH595'),
        throwsStateError);
  });
  test('ambiguous legs require a route instead of guessing', () {
    expect(
        () => selectFlightOccurrence({
              'response': [
                flight('FRA', 'ABV', '2026-08-14'),
                flight('ABV', 'PHC', '2026-08-14'),
              ]
            }),
        throwsStateError);
  });
  test('position follows the same route and date validation', () {
    expect(
        () => LiveFlightPositionModel.fromJson(
            {'response': flight('ABV', 'PHC', '2026-08-14')},
            flightNumber: 'LH594', expectedOrigin: 'FRA'),
        throwsStateError);
  });
  test('high risk and gate notifications do not create resolution cases', () {
    expect(tripNeedsResolution(trip(), []), isFalse);
    expect(tripNeedsResolution(trip(), [alert(event: 'Gate Change')]), isFalse);
  });
  test('reading a delay alert does not remove the disrupted occurrence', () {
    expect(tripNeedsResolution(trip(), [alert(read: true)]), isTrue);
    expect(tripNeedsResolution(trip(status: 'active_delayed'), []), isTrue);
    expect(tripNeedsResolution(trip(status: 'cancelled'), []), isTrue);
  });
  test('recurring flight alerts cannot affect another date', () {
    expect(tripNeedsResolution(trip(), [alert(date: '2026-08-13')]), isFalse);
    expect(tripNeedsResolution(trip(), [alert(date: null)]), isFalse);
  });
  test('both entry points preserve Lufthansa route, date and identity', () {
    final context = resolutionForTrip(trip(status: 'cancelled'), []);
    expect(context.flightCode, 'LH594');
    expect(context.airline, 'Lufthansa');
    expect(context.message, contains('(FRA → ABV)'));
    expect(context.flightDate, '2026-08-14');
    expect(context.bookingReference, isNull);
  });
  test(
      'landed flight keeps observed delay eligible; dismissal preserves operational status',
      () {
    final landed = trip(status: 'landed', delayMinutes: 180);
    expect(tripNeedsResolution(landed, []), isTrue);
    expect(resolutionForTrip(landed, []).eventType, 'Flight Delayed');
    final dismissed = trip(status: 'cancelled', dismissed: true);
    expect(tripNeedsResolution(dismissed, [alert()]), isFalse);
    expect(dismissed.status, 'cancelled');
  });
  test('claim progress accepts percentage and fraction storage', () {
    expect(ClaimModel.fromJson({'progress': 10}).progress, 0.1);
    expect(ClaimModel.fromJson({'progress': 0.5}).progress, 0.5);
    expect(ClaimModel.fromJson({'progress': 150}).progress, 1.0);
  });
  testWidgets(
      'international disruption details never substitute a sample domestic flight',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
      child: DisruptionDetailsCard(
          alert: resolutionForTrip(trip(status: 'cancelled'), [])),
    ))));
    expect(find.text('Flight LH594'), findsOneWidget);
    expect(find.text('Lufthansa'), findsOneWidget);
    expect(find.text('FRA → ABV'), findsOneWidget);
    expect(find.text('August 14, 2026'), findsOneWidget);
    expect(find.text('Departure time unavailable'), findsOneWidget);
    expect(find.text('Air Peace'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('case card fits a narrow screen without losing flight identity',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
      child: CaseCard(
          flightCode: 'LH594',
          airline: '',
          route: 'FRA → ABV',
          disruptionType: 'Flight Cancelled',
          status: CaseStatus.inProgress,
          onDismiss: () {}),
    ))));
    expect(find.text('LH594'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
