/// Determines which aviation passenger-rights law applies to a given flight.
///
/// Rules (in order of precedence):
/// 1. Both origin AND destination are Nigerian airports → NCAA (Nigerian Civil
///    Aviation Authority Consumer Protection Regulations Part 19).
/// 2. The departure airport is in the EU / UK / EEA → EU Regulation 261/2004.
/// 3. All other international routes → Montreal Convention 1999.
library aviation_law_resolver;

enum AviationLaw {
  ncaa,       // Nigerian domestic flights
  eu261,      // EU/UK departures (EU Reg 261/2004)
  montreal,   // All other international routes
}

class AviationLawInfo {
  final AviationLaw law;
  final String displayName;
  final String protectionBody;
  final String protectionDescription;
  final String currency;
  final String cancellationShortHaul;
  final String cancellationMediumHaul;
  final String cancellationLongHaul;
  final String delayCompensation;
  final String fullRefundDescription;
  final String rebookingDescription;
  final String compensationRegulation;
  final String careDescription;
  final String refundRegulation;
  final String rebookingRegulation;
  final String careRegulation;
  final String whyItMatters;

  const AviationLawInfo({
    required this.law,
    required this.displayName,
    required this.protectionBody,
    required this.protectionDescription,
    required this.currency,
    required this.cancellationShortHaul,
    required this.cancellationMediumHaul,
    required this.cancellationLongHaul,
    required this.delayCompensation,
    required this.fullRefundDescription,
    required this.rebookingDescription,
    required this.compensationRegulation,
    required this.careDescription,
    required this.refundRegulation,
    required this.rebookingRegulation,
    required this.careRegulation,
    required this.whyItMatters,
  });
}

class AviationLawResolver {
  // ── Nigerian airport IATA codes ──────────────────────────────────────────
  static const _nigerianAirports = <String>{
    'LOS', 'ABV', 'KAN', 'PHC', 'ENE', 'ILR', 'MIU', 'AKR',
    'BNI', 'CLR', 'IBA', 'ILO', 'JOS', 'KAD', 'MXJ',
    'QOW', 'QRW', 'SKO', 'YOL', 'ZAR', 'MDI', 'ABB', 'BCU',
    'QUO', 'NAN', 'ENU', 'OWE',
  };

  // ── EU / UK / EEA airport IATA codes (major ones) ────────────────────────
  static const _euAirports = <String>{
    // Germany
    'FRA', 'MUC', 'BER', 'HAM', 'DUS', 'CGN', 'STR', 'NUE', 'HAJ',
    // UK (UK 261 post-Brexit still applies)
    'LHR', 'LGW', 'MAN', 'STN', 'LTN', 'EDI', 'BHX', 'GLA', 'BRS',
    'LCY', 'NCL', 'LBA', 'ABZ', 'BFS',
    // France
    'CDG', 'ORY', 'NCE', 'LYS', 'MRS', 'BOD', 'TLS', 'NTE', 'SXB',
    // Netherlands
    'AMS', 'EIN', 'RTM',
    // Spain
    'MAD', 'BCN', 'AGP', 'PMI', 'ALC', 'VLC', 'SVQ', 'BIO', 'TFN', 'TFS',
    // Italy
    'FCO', 'MXP', 'LIN', 'VCE', 'NAP', 'BLQ', 'PSA', 'CTA', 'PMO',
    // Switzerland (bilateral)
    'ZRH', 'GVA', 'BSL',
    // Belgium
    'BRU', 'CRL',
    // Austria
    'VIE', 'GRZ', 'SZG', 'INN',
    // Portugal
    'LIS', 'OPO', 'FAO',
    // Sweden
    'ARN', 'GOT', 'MMX',
    // Norway
    'OSL', 'BGO', 'TRD',
    // Denmark
    'CPH', 'AAR',
    // Finland
    'HEL',
    // Poland
    'WAW', 'KRK', 'GDN', 'WRO', 'POZ',
    // Greece
    'ATH', 'SKG', 'HER', 'RHO', 'CFU',
    // Ireland
    'DUB', 'SNN', 'ORK',
    // Czech Republic
    'PRG',
    // Hungary
    'BUD',
    // Romania
    'OTP', 'CLJ',
    // Croatia
    'ZAG', 'SPU', 'DBV',
    // Luxembourg
    'LUX',
    // Malta
    'MLA',
    // Cyprus
    'LCA', 'PFO',
    // Iceland
    'KEF',
  };

  /// Resolves the applicable law for a flight.
  static AviationLaw resolve({
    required String origin,
    required String destination,
    String flightCode = '',
  }) {
    final o = origin.toUpperCase().trim();
    final d = destination.toUpperCase().trim();

    // Both Nigerian → NCAA
    if (_nigerianAirports.contains(o) && _nigerianAirports.contains(d)) {
      return AviationLaw.ncaa;
    }

    // Departure from EU/UK airport → EU 261/2004
    if (_euAirports.contains(o)) {
      return AviationLaw.eu261;
    }

    // All other routes → Montreal Convention
    return AviationLaw.montreal;
  }

  /// Returns a full [AviationLawInfo] object with display strings ready for UI.
  static AviationLawInfo resolveInfo({
    required String origin,
    required String destination,
    String flightCode = '',
  }) {
    final law = resolve(origin: origin, destination: destination, flightCode: flightCode);
    return _infoFor(law);
  }

  static AviationLawInfo _infoFor(AviationLaw law) {
    switch (law) {
      case AviationLaw.ncaa:
        return const AviationLawInfo(
          law: AviationLaw.ncaa,
          displayName: 'NCAA Consumer Protection Regulations',
          protectionBody: 'Nigerian Civil Aviation Authority (NCAA)',
          protectionDescription:
              'Your rights are enforced by the Nigerian Civil Aviation Authority (NCAA) '
              'under Consumer Protection Regulations Part 19.',
          currency: '₦',
          cancellationShortHaul: '₦45,000',
          cancellationMediumHaul: '₦45,000',
          cancellationLongHaul: '₦45,000',
          delayCompensation: '₦30,000 (delay care allowance)',
          fullRefundDescription:
              'Get a complete refund of your ticket cost within 7–14 business days',
          rebookingDescription:
              'Free rebooking on the next available flight to your destination',
          compensationRegulation: 'NCAA Regulation Part 19.2.5',
          careDescription:
              'Meals, refreshments, and accommodation if overnight stay required',
          refundRegulation: 'NCAA Regulation Part 19.2.1',
          rebookingRegulation: 'NCAA Regulation Part 19.2.2',
          careRegulation: 'NCAA Regulation Part 19.2.3',
          whyItMatters:
              'The NCAA requires airlines to comply with these regulations or face penalties. '
              'Understanding your rights ensures you receive fair compensation and treatment.',
        );

      case AviationLaw.eu261:
        return const AviationLawInfo(
          law: AviationLaw.eu261,
          displayName: 'EU Regulation 261/2004',
          protectionBody: 'European Union / National Enforcement Bodies',
          protectionDescription:
              'Your rights are protected under EU Regulation 261/2004, which applies to '
              'all flights departing from EU/UK airports regardless of the airline.',
          currency: '€',
          cancellationShortHaul: '€250 (flights under 1,500 km)',
          cancellationMediumHaul: '€400 (flights 1,500–3,500 km)',
          cancellationLongHaul: '€600 (flights over 3,500 km)',
          delayCompensation: 'Up to €600 (for delays over 3 hours)',
          fullRefundDescription:
              'Full ticket refund within 7 days, including return flight if applicable',
          rebookingDescription:
              'Re-routing to your final destination at earliest opportunity or a later date of your choice',
          compensationRegulation: 'EU Reg 261/2004 Article 7',
          careDescription:
              'Meals, refreshments, two telephone calls/emails, and hotel accommodation '
              'if an overnight stay is required',
          refundRegulation: 'EU Reg 261/2004 Article 8(1)(a)',
          rebookingRegulation: 'EU Reg 261/2004 Article 8(1)(b)',
          careRegulation: 'EU Reg 261/2004 Article 9',
          whyItMatters:
              'EU Regulation 261/2004 is one of the strongest passenger-rights frameworks '
              'in the world. Airlines departing from EU/UK airports must comply or face '
              'action from national enforcement bodies.',
        );

      case AviationLaw.montreal:
        return const AviationLawInfo(
          law: AviationLaw.montreal,
          displayName: 'Montreal Convention 1999',
          protectionBody: 'International Civil Aviation Organization (ICAO)',
          protectionDescription:
              'Your rights are governed by the Montreal Convention 1999, an international '
              'treaty establishing airline liability for delays, cancellations, and baggage issues.',
          currency: 'SDR',
          cancellationShortHaul: 'Up to 4,694 SDR (~\$6,300)',
          cancellationMediumHaul: 'Up to 4,694 SDR (~\$6,300)',
          cancellationLongHaul: 'Up to 4,694 SDR (~\$6,300)',
          delayCompensation: 'Up to 4,694 SDR for provable damages',
          fullRefundDescription:
              'Full refund of the unused portion of your ticket',
          rebookingDescription:
              'Re-routing to your destination on the next available flight',
          compensationRegulation: 'Montreal Convention Articles 19 & 22',
          careDescription:
              'Reasonable care including meals and accommodation for significant delays',
          refundRegulation: 'Montreal Convention Article 19',
          rebookingRegulation: 'Montreal Convention Article 19',
          careRegulation: 'Montreal Convention Article 19',
          whyItMatters:
              'Over 130 countries have ratified the Montreal Convention. It sets a uniform '
              'framework for airline liability on international routes, giving you the right '
              'to claim for provable damages.',
        );
    }
  }
}
