/// Resolves a human-readable airline name from an IATA flight code prefix.
///
/// Usage:
///   AirlineNameResolver.resolve('LH 595', 'Unknown')  → 'Lufthansa'
///   AirlineNameResolver.resolve('BA 234', '')          → 'British Airways'
///   AirlineNameResolver.resolve('W3 205', 'Air Peace') → 'Air Peace'
library airline_name_resolver;

class AirlineNameResolver {
  // Map of IATA 2-letter airline code → full airline name
  static const _airlineMap = <String, String>{
    'LH': 'Lufthansa',
    'BA': 'British Airways',
    'AF': 'Air France',
    'KL': 'KLM Royal Dutch Airlines',
    'EK': 'Emirates',
    'QR': 'Qatar Airways',
    'ET': 'Ethiopian Airlines',
    'MS': 'EgyptAir',
    'SA': 'South African Airways',
    'AT': 'Royal Air Maroc',
    'TK': 'Turkish Airlines',
    'AA': 'American Airlines',
    'UA': 'United Airlines',
    'DL': 'Delta Air Lines',
    'WN': 'Southwest Airlines',
    'B6': 'JetBlue Airways',
    'AS': 'Alaska Airlines',
    'SQ': 'Singapore Airlines',
    'CX': 'Cathay Pacific',
    'JL': 'Japan Airlines',
    'NH': 'All Nippon Airways',
    'CA': 'Air China',
    'MU': 'China Eastern Airlines',
    'CZ': 'China Southern Airlines',
    'AI': 'Air India',
    'EY': 'Etihad Airways',
    'GF': 'Gulf Air',
    'SV': 'Saudia',
    'RJ': 'Royal Jordanian',
    'ME': 'Middle East Airlines',
    'IB': 'Iberia',
    'AZ': 'ITA Airways',
    'OS': 'Austrian Airlines',
    'LX': 'SWISS International Air Lines',
    'SK': 'Scandinavian Airlines',
    'AY': 'Finnair',
    'TP': 'TAP Air Portugal',
    'VY': 'Vueling',
    'U2': 'easyJet',
    'FR': 'Ryanair',
    'W6': 'Wizz Air',
    // Nigerian carriers
    'W3': 'Air Peace',
    'P4': 'Air Peace',
    'QC': 'Camair-Co',
    'NG': 'Overland Airways',
    'WB': 'RwandAir',
    'UG': 'TunisAir Express',
    'VK': 'Air Burkina',
    'KP': 'ASKY Airlines',
    '4O': 'Ibom Air',
    'AJ': 'Arik Air',
    'Q9': 'United Nigeria Airlines',
    'NU': 'Value Alliance',
    'VH': 'Virgin Nigeria',
  };

  /// Resolves the full airline name.
  ///
  /// [flightCode] — raw flight code like "LH595", "LH 595", "lh595".
  /// [rawAirlineName] — the name already stored in the model (may be empty /
  ///   generic like "Unknown" or "Pending Airline").
  ///
  /// Returns the best resolved name, falling back to [rawAirlineName] and then
  /// to 'the airline' if nothing can be determined.
  static String resolve(String flightCode, String rawAirlineName) {
    // If we already have a good stored name, use it
    final cleaned = rawAirlineName.trim();
    if (cleaned.isNotEmpty &&
        cleaned.toLowerCase() != 'unknown' &&
        cleaned.toLowerCase() != 'pending airline' &&
        cleaned.toLowerCase() != 'n/a') {
      return cleaned;
    }

    // Extract IATA prefix from flight code (1–2 letters at start)
    final match = RegExp(r'^([A-Za-z0-9]{2})').firstMatch(flightCode.trim());
    if (match != null) {
      final prefix = match.group(1)!.toUpperCase();
      final name = _airlineMap[prefix];
      if (name != null) return name;
    }

    // Last resort
    return cleaned.isNotEmpty ? cleaned : 'the airline';
  }
}
