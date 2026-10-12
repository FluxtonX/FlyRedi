import 'package:flutter/material.dart';
import '../models/alert_model.dart';
import '../utils/aviation_law_resolver.dart';

class PassengerRightsView extends StatefulWidget {
  final VoidCallback onContinue;
  // Bug 2 fix: alert carries origin/destination so we can resolve the correct law
  final AlertModel? alert;

  const PassengerRightsView({
    super.key,
    required this.onContinue,
    this.alert,
  });

  @override
  State<PassengerRightsView> createState() => _PassengerRightsViewState();
}

class _PassengerRightsViewState extends State<PassengerRightsView> {
  int? _selectedOption; // No default selection

  /// Parse origin/destination from the alert message or fall back to empty strings.
  /// Alert messages often contain "(LOS → ABV)" style route info.
  (String origin, String destination) _parseRoute() {
    final alert = widget.alert;
    if (alert == null) return ('', '');

    // Try extracting from message parentheses e.g. "(FRA → ABV)"
    final msg = alert.message;
    final paren = RegExp(r'\(([^)]+)\)').firstMatch(msg);
    if (paren != null) {
      final inner = paren.group(1) ?? '';
      // Support "→", "->", " to ", "-"
      for (final sep in ['→', '->', ' to ', '-']) {
        if (inner.contains(sep)) {
          final parts = inner.split(sep);
          if (parts.length >= 2) {
            return (parts[0].trim(), parts[1].trim());
          }
        }
      }
    }
    return ('', '');
  }

  @override
  Widget build(BuildContext context) {
    final (origin, destination) = _parseRoute();
    final law = AviationLawResolver.resolveInfo(
      origin: origin,
      destination: destination,
      flightCode: widget.alert?.flightCode ?? '',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title & Subtitle
        Text(
          'Step 2: Your Passenger Rights',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "You're protected under ${law.displayName}",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 24),

        // Legal Protection Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFB47C1C),
                Theme.of(context).colorScheme.surface,
              ],
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.15),
                  ),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: Color(0xFFFFC229),
                  size: 24,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Legal Protection',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      law.protectionDescription,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Rights List — law-specific content
        _buildRightCard(
          context,
          optionId: 1,
          title: 'Full Refund',
          description: law.fullRefundDescription,
          regulation: law.refundRegulation,
          icon: Icons.description_outlined,
        ),
        _buildRightCard(
          context,
          optionId: 2,
          title: 'Alternative Flight',
          description: law.rebookingDescription,
          regulation: law.rebookingRegulation,
          icon: Icons.description_outlined,
        ),
        _buildRightCard(
          context,
          optionId: 3,
          title: 'Compensation',
          description: law.law == AviationLaw.ncaa
              ? '${law.cancellationShortHaul} compensation for flight cancellation'
              : law.law == AviationLaw.eu261
                  ? '${law.cancellationMediumHaul} for eligible EU/UK routes'
                  : law.cancellationLongHaul,
          regulation: law.compensationRegulation,
          icon: Icons.balance,
          isRecommended: true,
        ),
        _buildRightCard(
          context,
          optionId: 4,
          title: 'Care & Assistance',
          description: law.careDescription,
          regulation: law.careRegulation,
          icon: Icons.description_outlined,
        ),
        const SizedBox(height: 16),

        // Why This Matters Section
        Text(
          'Why This Matters',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          law.whyItMatters,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            fontSize: 13,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 32),

        // Bottom Button
        GestureDetector(
          onTap: _selectedOption != null ? widget.onContinue : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: _selectedOption != null
                  ? const Color(0xFFFFC229)
                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(
              'I Understand, Continue',
              style: TextStyle(
                color: _selectedOption != null
                    ? Colors.black
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRightCard(
    BuildContext context, {
    required int optionId,
    required String title,
    required String description,
    required String regulation,
    required IconData icon,
    bool isRecommended = false,
  }) {
    final isSelected = _selectedOption == optionId;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOption = optionId;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFFC229)
                : (isRecommended
                    ? const Color(0xFFFFC229).withOpacity(0.35)
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.05)),
            width: isSelected ? 2.0 : (isRecommended ? 1.5 : 1),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFFC229).withOpacity(0.2)
                    : Theme.of(context).colorScheme.outline.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: const Color(0xFFFFC229),
                size: 18,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isSelected)
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFC229),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.black,
                            size: 12,
                          ),
                        )
                      else if (isRecommended)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFC229).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Recommended',
                            style: TextStyle(
                              color: Color(0xFFFFC229),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else
                        Icon(
                          Icons.chevron_right,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                          size: 18,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.settings_outlined,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                        size: 12,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          regulation,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                            fontSize: 11,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
