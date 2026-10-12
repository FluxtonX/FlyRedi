import '../tracking/flight_service.dart';
import '../tracking/models.dart' as radar;

/// Select a single occurrence; never substitute another date or leg.
Map<String, dynamic> selectFlightOccurrence(
  Map<String, dynamic> json, {
  String flightNumber = '',
  String flightDate = '',
  String expectedOrigin = '',
  String expectedDestination = '',
}) {
  String normalize(String value) =>
      value.trim().toUpperCase().replaceAll(' ', '');
  final response = json['response'] ?? json;
  final candidates = response is List ? response : [response];
  final matches = candidates.whereType<Map>().where((item) {
    final number = normalize('${item['flight_iata'] ?? ''}');
    final icao = normalize('${item['flight_icao'] ?? ''}');
    final requested = normalize(flightNumber);
    final date = '${item['dep_time'] ?? ''}';
    return (requested.isEmpty || number == requested || icao == requested) &&
        (flightDate.isEmpty || date.startsWith(flightDate)) &&
        (expectedOrigin.isEmpty ||
            normalize('${item['dep_iata'] ?? ''}') ==
                normalize(expectedOrigin)) &&
        (expectedDestination.isEmpty ||
            normalize('${item['arr_iata'] ?? ''}') ==
                normalize(expectedDestination));
  }).toList();
  if (matches.isEmpty) {
    throw StateError(
        'No verified flight found for the selected date and route.');
  }
  if (matches.length > 1) {
    throw StateError('Multiple flight legs found. Please specify the route.');
  }
  return Map<String, dynamic>.from(matches.single);
}

class FlightStatusEndpoint {
  final String airport;
  final String iata;
  final String icao;
  final String? terminal;
  final String? gate;
  final String? baggage;
  final int? delay;
  final String scheduled;
  final String estimated;
  final String? actual;
  final String? estimatedRunway;
  final String? actualRunway;
  final String timezone;
  final String? scheduledUtc;

  const FlightStatusEndpoint({
    required this.airport,
    required this.iata,
    required this.icao,
    this.terminal,
    this.gate,
    this.baggage,
    this.delay,
    required this.scheduled,
    required this.estimated,
    this.actual,
    this.estimatedRunway,
    this.actualRunway,
    required this.timezone,
    this.scheduledUtc,
  });

  factory FlightStatusEndpoint.fromJson(Map<String, dynamic> json) {
    return FlightStatusEndpoint(
      airport: json['airport'] as String? ?? '',
      iata: json['iata'] as String? ?? '',
      icao: json['icao'] as String? ?? '',
      terminal: json['terminal'] as String?,
      gate: json['gate'] as String?,
      baggage: json['baggage'] as String?,
      delay: (json['delay'] as num?)?.toInt(),
      scheduled: json['scheduled'] as String? ?? '',
      estimated:
          json['estimated'] as String? ?? json['scheduled'] as String? ?? '',
      actual: json['actual'] as String?,
      estimatedRunway: json['estimated_runway'] as String?,
      actualRunway: json['actual_runway'] as String?,
      timezone: json['timezone'] as String? ?? 'UTC',
    );
  }
}

class FlightAirline {
  final String name;
  final String iata;
  final String icao;

  const FlightAirline({
    required this.name,
    required this.iata,
    required this.icao,
  });

  factory FlightAirline.fromJson(Map<String, dynamic> json) {
    return FlightAirline(
      name: json['name'] as String? ?? '',
      iata: json['iata'] as String? ?? '',
      icao: json['icao'] as String? ?? '',
    );
  }
}

class FlightAircraft {
  final String? registration;
  final String? iata;
  final String? icao;
  final String? icao24;

  const FlightAircraft({
    this.registration,
    this.iata,
    this.icao,
    this.icao24,
  });

  factory FlightAircraft.fromJson(Map<String, dynamic> json) {
    return FlightAircraft(
      registration: json['registration'] as String?,
      iata: json['iata'] as String?,
      icao: json['icao'] as String?,
      icao24: json['icao24'] as String?,
    );
  }
}

class FlightCodeshare {
  final String? airlineName;
  final String? airlineIata;
  final String? airlineIco;
  final String? flightNumber;
  final String? flightIata;
  final String? flightIco;

  const FlightCodeshare({
    this.airlineName,
    this.airlineIata,
    this.airlineIco,
    this.flightNumber,
    this.flightIata,
    this.flightIco,
  });

  factory FlightCodeshare.fromJson(Map<String, dynamic> json) {
    return FlightCodeshare(
      airlineName: json['airline_name'] as String?,
      airlineIata: json['airline_iata'] as String?,
      airlineIco: json['airline_icao'] as String?,
      flightNumber: json['flight_number'] as String?,
      flightIata: json['flight_iata'] as String?,
      flightIco: json['flight_icao'] as String?,
    );
  }
}

class FlightLiveTelemetry {
  final String? updated;
  final double? latitude;
  final double? longitude;
  final int? altitude;
  final int? speedHorizontal;
  final int? speedVertical;
  final double? direction;
  final bool isGround;

  const FlightLiveTelemetry({
    this.updated,
    this.latitude,
    this.longitude,
    this.altitude,
    this.speedHorizontal,
    this.speedVertical,
    this.direction,
    required this.isGround,
  });

  factory FlightLiveTelemetry.fromJson(Map<String, dynamic> json) {
    return FlightLiveTelemetry(
      updated: json['updated'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      altitude: (json['altitude'] as num?)?.toInt(),
      speedHorizontal: (json['speed_horizontal'] as num?)?.toInt(),
      speedVertical: (json['speed_vertical'] as num?)?.toInt(),
      direction: (json['direction'] as num?)?.toDouble(),
      isGround: json['is_ground'] as bool? ?? true,
    );
  }
}

class FlightStatusModel {
  final String flightNumber;
  final String flightDate;
  final String status;
  final int delayMinutes;
  final FlightStatusEndpoint departure;
  final FlightStatusEndpoint arrival;
  final FlightAirline airline;
  final FlightAircraft? aircraft;
  final FlightCodeshare? codeshare;
  final FlightLiveTelemetry? live;
  final String? flightIcao;
  final String? callsign;

  const FlightStatusModel({
    required this.flightNumber,
    required this.flightDate,
    required this.status,
    required this.delayMinutes,
    required this.departure,
    required this.arrival,
    required this.airline,
    this.aircraft,
    this.codeshare,
    this.live,
    this.flightIcao,
    this.callsign,
  });

  factory FlightStatusModel.fromJson(
    Map<String, dynamic> json, {
    String expectedOrigin = '',
    String expectedDestination = '',
    String flightNumber = '',
    String flightDate = '',
  }) {
    final flightData = selectFlightOccurrence(
      json,
      flightNumber: flightNumber,
      flightDate: flightDate,
      expectedOrigin: expectedOrigin,
      expectedDestination: expectedDestination,
    );

    final depTime =
        (flightData['dep_time'] as String? ?? '').replaceAll(' ', 'T');
    final depEst = (flightData['dep_estimated'] as String? ??
            flightData['dep_time'] as String? ??
            '')
        .replaceAll(' ', 'T');
    final depAct =
        (flightData['dep_actual'] as String? ?? '').replaceAll(' ', 'T');

    final arrTime =
        (flightData['arr_time'] as String? ?? '').replaceAll(' ', 'T');
    final arrEst = (flightData['arr_estimated'] as String? ??
            flightData['arr_time'] as String? ??
            '')
        .replaceAll(' ', 'T');
    final arrAct =
        (flightData['arr_actual'] as String? ?? '').replaceAll(' ', 'T');

    // Calculate delay minutes by comparing estimated departure vs scheduled departure times
    int computedDelay = 0;
    try {
      if (depTime.isNotEmpty && depEst.isNotEmpty) {
        final schedDt = DateTime.parse(depTime);
        final estDt = DateTime.parse(depEst);
        final diff = estDt.difference(schedDt).inMinutes;
        if (diff > 0) {
          computedDelay = diff;
        }
      }
    } catch (_) {}

    int depDelay = (flightData['dep_delayed'] as num?)?.toInt() ??
        (flightData['delayed'] as num?)?.toInt() ??
        0;
    if (computedDelay > depDelay) {
      depDelay = computedDelay;
    }

    final arrDelay = (flightData['arr_delayed'] as num?)?.toInt() ?? 0;

    final departure = FlightStatusEndpoint(
      airport: flightData['dep_name'] as String? ??
          flightData['dep_airport'] as String? ??
          flightData['dep_iata'] as String? ??
          '',
      iata: flightData['dep_iata'] as String? ?? '',
      icao: flightData['dep_icao'] as String? ?? '',
      terminal: flightData['dep_terminal'] as String?,
      gate: flightData['dep_gate'] as String?,
      baggage: null,
      delay: depDelay,
      scheduled: depTime,
      estimated: depEst,
      actual: depAct.isNotEmpty ? depAct : null,
      estimatedRunway: null,
      actualRunway: null,
      timezone: flightData['dep_timezone'] as String? ?? 'Airport local time',
      scheduledUtc: flightData['dep_time_utc'] as String?,
    );

    final arrival = FlightStatusEndpoint(
      airport: flightData['arr_name'] as String? ??
          flightData['arr_airport'] as String? ??
          flightData['arr_iata'] as String? ??
          '',
      iata: flightData['arr_iata'] as String? ?? '',
      icao: flightData['arr_icao'] as String? ?? '',
      terminal: flightData['arr_terminal'] as String?,
      gate: flightData['arr_gate'] as String?,
      baggage: flightData['arr_baggage'] as String?,
      delay: arrDelay,
      scheduled: arrTime,
      estimated: arrEst,
      actual: arrAct.isNotEmpty ? arrAct : null,
      estimatedRunway: null,
      actualRunway: null,
      timezone: flightData['arr_timezone'] as String? ?? 'Airport local time',
      scheduledUtc: flightData['arr_time_utc'] as String?,
    );

    final airline = FlightAirline(
      name: flightData['airline_name'] as String? ??
          flightData['airline_iata'] as String? ??
          '',
      iata: flightData['airline_iata'] as String? ?? '',
      icao: flightData['airline_icao'] as String? ?? '',
    );

    final String? regNumber = flightData['reg_number'] as String?;
    final String? aircraftIcao = flightData['aircraft_icao'] as String?;
    final String? hex = flightData['hex'] as String?;

    final FlightAircraft? aircraft =
        (regNumber != null || aircraftIcao != null || hex != null)
            ? FlightAircraft(
                registration: regNumber,
                iata: aircraftIcao,
                icao: aircraftIcao,
                icao24: hex,
              )
            : null;

    final double? lat = (flightData['lat'] as num?)?.toDouble();
    final double? lng = (flightData['lng'] as num?)?.toDouble();
    final int? alt = (flightData['alt'] as num?)?.toInt();
    final int? speed = (flightData['speed'] as num?)?.toInt();
    final int? vSpeed = (flightData['v_speed'] as num?)?.toInt();
    final double? dir = (flightData['dir'] as num?)?.toDouble();
    final bool isGround =
        flightData['is_ground'] as bool? ?? (alt != null && alt <= 0);
    final int? updatedTs = flightData['updated'] as int?;
    final String? updatedStr = updatedTs != null
        ? DateTime.fromMillisecondsSinceEpoch(updatedTs * 1000)
            .toIso8601String()
        : null;

    final FlightLiveTelemetry? live = (lat != null && lng != null)
        ? FlightLiveTelemetry(
            updated: updatedStr,
            latitude: lat,
            longitude: lng,
            altitude: alt,
            speedHorizontal: speed,
            speedVertical: vSpeed,
            direction: dir,
            isGround: isGround,
          )
        : null;

    final flightDateRaw = flightData['dep_time'] != null &&
            (flightData['dep_time'] as String).length >= 10
        ? (flightData['dep_time'] as String).substring(0, 10)
        : '';

    return FlightStatusModel(
      flightNumber: flightData['flight_iata'] as String? ??
          flightData['flight_number'] as String? ??
          '',
      flightDate: flightDateRaw,
      status: flightData['status'] as String? ?? 'scheduled',
      delayMinutes: depDelay > arrDelay ? depDelay : arrDelay,
      departure: departure,
      arrival: arrival,
      airline: airline,
      aircraft: aircraft,
      codeshare: null,
      live: live,
      flightIcao: flightData['flight_icao'] as String?,
      callsign: flightData['flight_icao'] as String? ??
          flightData['flight_number'] as String?,
    );
  }

  int get scheduledDurationMinutes {
    try {
      if (departure.scheduledUtc == null || arrival.scheduledUtc == null) {
        if (departure.timezone == 'Airport local time' ||
            departure.timezone != arrival.timezone) return 0;
      }
      final dep = DateTime.parse(departure.scheduledUtc ?? departure.scheduled);
      final arr = DateTime.parse(arrival.scheduledUtc ?? arrival.scheduled);
      return arr.difference(dep).inMinutes;
    } catch (_) {
      return 0;
    }
  }

  String get durationLabel {
    final duration = scheduledDurationMinutes;
    if (duration <= 0) return '—';
    final hours = duration ~/ 60;
    final mins = duration % 60;
    return hours > 0 ? '${hours}h ${mins}m' : '${mins}m';
  }

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'active':
      case 'en-route':
      case 'airborne':
      case 'takeoff':
        return 'In Flight';
      case 'active_delayed':
        return 'In Flight (Delayed)';
      case 'landed':
        return 'Landed';
      case 'landed_estimated':
        return 'Landed (Est.)';
      case 'cancelled':
      case 'canceled':
        return 'Cancelled';
      case 'delayed':
        return 'Delayed';
      case 'diverted':
        return 'Diverted';
      case 'incident':
        return 'Incident';
      case 'scheduled':
      default:
        if (delayMinutes > 0) return 'Delayed';
        return 'Scheduled';
    }
  }

  bool get isDelayed =>
      delayMinutes > 0 ||
      status.toLowerCase() == 'delayed' ||
      status.toLowerCase() == 'active_delayed';

  bool get isCancelled =>
      status.toLowerCase() == 'cancelled' || status.toLowerCase() == 'canceled';
  bool get isActive =>
      status.toLowerCase() == 'active' ||
      status.toLowerCase() == 'en-route' ||
      status.toLowerCase() == 'airborne' ||
      status.toLowerCase() == 'takeoff' ||
      status.toLowerCase() == 'active_delayed';
  bool get isLanded =>
      status.toLowerCase() == 'landed' ||
      status.toLowerCase() == 'landed_estimated';
}

class LiveFlightPositionModel {
  final String flightNumber;
  final String status;
  final double? latitude;
  final double? longitude;
  final int? altitude;
  final int? speed;
  final double? direction;
  final bool isGround;
  final String? updated;
  final String origin;
  final String destination;
  final String originAirport;
  final String destinationAirport;
  final String departureTime;
  final String arrivalTime;
  final String airline;

  const LiveFlightPositionModel({
    required this.flightNumber,
    required this.status,
    this.latitude,
    this.longitude,
    this.altitude,
    this.speed,
    this.direction,
    required this.isGround,
    this.updated,
    required this.origin,
    required this.destination,
    required this.originAirport,
    required this.destinationAirport,
    required this.departureTime,
    required this.arrivalTime,
    required this.airline,
  });

  factory LiveFlightPositionModel.fromJson(
    Map<String, dynamic> json, {
    String flightNumber = '',
    String flightDate = '',
    String expectedOrigin = '',
    String expectedDestination = '',
  }) {
    final flightData = selectFlightOccurrence(
      json,
      flightNumber: flightNumber,
      flightDate: flightDate,
      expectedOrigin: expectedOrigin,
      expectedDestination: expectedDestination,
    );

    final depTime =
        (flightData['dep_time'] as String? ?? '').replaceAll(' ', 'T');
    final arrTime =
        (flightData['arr_time'] as String? ?? '').replaceAll(' ', 'T');
    final updatedTs = flightData['updated'] as int?;
    final updatedStr = updatedTs != null
        ? DateTime.fromMillisecondsSinceEpoch(updatedTs * 1000)
            .toIso8601String()
        : null;

    return LiveFlightPositionModel(
      flightNumber: flightData['flight_iata'] as String? ??
          flightData['flight_number'] as String? ??
          '',
      status: flightData['status'] as String? ?? 'scheduled',
      latitude: (flightData['lat'] as num?)?.toDouble(),
      longitude: (flightData['lng'] as num?)?.toDouble(),
      altitude: (flightData['alt'] as num?)?.toInt(),
      speed: (flightData['speed'] as num?)?.toInt(),
      direction: (flightData['dir'] as num?)?.toDouble(),
      isGround: flightData['is_ground'] as bool? ??
          (flightData['alt'] != null && (flightData['alt'] as num) <= 0),
      updated: updatedStr,
      origin: flightData['dep_iata'] as String? ?? '',
      destination: flightData['arr_iata'] as String? ?? '',
      originAirport: flightData['dep_name'] as String? ??
          flightData['dep_airport'] as String? ??
          flightData['dep_iata'] as String? ??
          '',
      destinationAirport: flightData['arr_name'] as String? ??
          flightData['arr_airport'] as String? ??
          flightData['arr_iata'] as String? ??
          '',
      departureTime: depTime,
      arrivalTime: arrTime,
      airline: flightData['airline_name'] as String? ??
          flightData['airline_iata'] as String? ??
          '',
    );
  }
}

class _CacheEntry<T> {
  final T data;
  final DateTime timestamp;

  _CacheEntry(this.data) : timestamp = DateTime.now();

  bool isExpired(Duration ttl) {
    return DateTime.now().difference(timestamp) > ttl;
  }
}

class FlightRemoteDatasource {
  static final FlightService _service = FlightService();
  static final Map<String, _CacheEntry<FlightStatusModel>> _cache = {};
  static final Map<String, Future<FlightStatusModel>> _pending = {};

  static Future<FlightStatusModel> fetchFlightStatus(
    String flightNumber, {
    String flightDate = '',
    String expectedOrigin = '',
    String expectedDestination = '',
    bool forceRefresh = false,
  }) async {
    final number = FlightService.normalize(flightNumber);
    if (number.isEmpty) throw StateError('Enter a flight number.');
    final key = '$number|$flightDate|$expectedOrigin|$expectedDestination';
    final cached = _cache[key];
    if (!forceRefresh && cached != null && !cached.isExpired(const Duration(seconds: 30))) return cached.data;
    if (_pending.containsKey(key)) return _pending[key]!;
    final future = _lookup(number, flightDate, expectedOrigin, expectedDestination);
    _pending[key] = future;
    try {
      final result = await future;
      _cache[key] = _CacheEntry(result);
      return result;
    } finally {
      _pending.remove(key);
    }
  }

  static Future<FlightStatusModel> _lookup(String number, String date, String origin, String destination) async {
    final schedule = await _service.fetchSchedule(number,
      flightDate: date, expectedOrigin: origin, expectedDestination: destination);
    if (schedule == null) {
      throw StateError('No published flight schedule found for this date and route. Please try again later.');
    }
    final route = radar.FlightRoute(
      callsignIcao: schedule.callSign ?? number, callsignIata: number,
      airlineName: schedule.airlineName ?? '', airlineIata: '', airlineIcao: '',
      origin: schedule.departure.airport, destination: schedule.arrival.airport);
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final position = (date.isEmpty || date == today)
        ? await _service.fetchLive(number, route: route, hex: schedule.modeS) : null;
    final live = position != null && position.seenSeconds <= 90 ? position : null;
    FlightStatusEndpoint endpoint(radar.ScheduleLeg leg) {
      final delay = leg.scheduled != null && (leg.actual ?? leg.revised) != null
          ? (leg.actual ?? leg.revised)!.difference(leg.scheduled!).inMinutes : 0;
      return FlightStatusEndpoint(airport: leg.airport?.name ?? '',
        iata: leg.airport?.iata ?? '', icao: leg.airport?.icao ?? '',
        scheduled: leg.scheduled?.toUtc().toIso8601String() ?? '',
        scheduledUtc: leg.scheduled?.toUtc().toIso8601String(),
        estimated: leg.revised?.toUtc().toIso8601String() ?? '',
        actual: leg.actual?.toUtc().toIso8601String(), timezone: 'UTC',
        terminal: leg.terminal, gate: leg.gate, baggage: leg.baggage,
        delay: delay > 0 ? delay : 0);
    }
    final dep = endpoint(schedule.departure), arr = endpoint(schedule.arrival);
    final rawStatus = schedule.status.toLowerCase();
    final status = rawStatus.contains('cancel') ? 'cancelled'
        : rawStatus.contains('land') || rawStatus.contains('arrived') ? 'landed'
        : rawStatus.contains('divert') ? 'diverted'
        : live != null && !live.onGround ? 'active'
        : rawStatus.contains('delay') ? 'delayed'
        : rawStatus.contains('depart') || rawStatus.contains('en route') ? 'active' : 'scheduled';
    return FlightStatusModel(flightNumber: number,
      flightDate: schedule.departure.scheduled!.toUtc().toIso8601String().substring(0, 10),
      status: status, delayMinutes: (dep.delay ?? 0) > (arr.delay ?? 0) ? dep.delay! : arr.delay!,
      departure: dep, arrival: arr,
      airline: FlightAirline(name: schedule.airlineName ?? route.airlineName, iata: '', icao: ''),
      aircraft: FlightAircraft(registration: live?.registration ?? schedule.registration,
        icao: live?.aircraftType ?? schedule.aircraftModel, icao24: live?.hex ?? schedule.modeS),
      callsign: schedule.callSign, flightIcao: schedule.callSign,
      live: live == null ? null : FlightLiveTelemetry(
        latitude: live.lat, longitude: live.lon, altitude: live.altitudeFt,
        speedHorizontal: live.groundSpeedKt == null ? null : (live.groundSpeedKt! * 1.852).round(),
        speedVertical: live.verticalRateFpm, direction: live.track, isGround: live.onGround,
        updated: DateTime.now().toUtc().subtract(Duration(seconds: live.seenSeconds.round())).toIso8601String()));
  }

  static Future<LiveFlightPositionModel> fetchLiveFlightPosition(String flightNumber, {
    String flightDate = '', String expectedOrigin = '', String expectedDestination = '',
    bool forceRefresh = false,
  }) async {
    final s = await fetchFlightStatus(flightNumber, flightDate: flightDate,
      expectedOrigin: expectedOrigin, expectedDestination: expectedDestination, forceRefresh: forceRefresh);
    return LiveFlightPositionModel(flightNumber: s.flightNumber, status: s.status,
      latitude: s.live?.latitude, longitude: s.live?.longitude, altitude: s.live?.altitude,
      speed: s.live?.speedHorizontal, direction: s.live?.direction,
      isGround: s.live?.isGround ?? true, updated: s.live?.updated,
      origin: s.departure.iata, destination: s.arrival.iata,
      originAirport: s.departure.airport, destinationAirport: s.arrival.airport,
      departureTime: s.departure.actual ?? s.departure.estimated,
      arrivalTime: s.arrival.actual ?? (s.arrival.estimated.isNotEmpty ? s.arrival.estimated : s.arrival.scheduled),
      airline: s.airline.name);
  }
}
