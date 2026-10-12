import 'package:flutter/material.dart';
import '../screens/resolution_workflow_screen.dart';
import '../models/alert_model.dart';
import '../utils/airline_name_resolver.dart';

enum CaseStatus { inProgress, pending, completed }

class CaseCard extends StatelessWidget {
  final String flightCode;
  final String airline;
  final String? route;
  final String disruptionType;
  final CaseStatus status;
  final double progress; // 0.0 to 1.0
  final String? stepText;
  final String? compensationAmount;
  final String? buttonText;
  final VoidCallback? onPressed;
  final VoidCallback? onDismiss;

  const CaseCard({
    super.key,
    required this.flightCode,
    required this.airline,
    this.route,
    required this.disruptionType,
    required this.status,
    this.progress = 0.25,
    this.stepText,
    this.compensationAmount,
    this.buttonText,
    this.onPressed,
    this.onDismiss,
  });

  String _resolveAirlineName(String code, String givenAirline) =>
      AirlineNameResolver.resolve(code, givenAirline);

  @override
  Widget build(BuildContext context) {
    final airlineName = _resolveAirlineName(flightCode, airline);
    final isDisruptionCancelled =
        disruptionType.toLowerCase().contains('cancel');

    Color badgeColor;
    Color badgeBgColor;
    String badgeText;
    IconData trailingIcon;

    switch (status) {
      case CaseStatus.inProgress:
        if (isDisruptionCancelled) {
          badgeColor = const Color(0xFFEF4444); // Red for Cancelled
          badgeBgColor = const Color(0xFFEF4444).withOpacity(0.12);
          badgeText = 'CANCELLED';
          trailingIcon = Icons.cancel_outlined;
        } else {
          badgeColor = const Color(0xFFFFC229); // Yellow for In Progress
          badgeBgColor = const Color(0xFFFFC229).withOpacity(0.12);
          badgeText = 'IN PROGRESS';
          trailingIcon = Icons.access_time_rounded;
        }
        break;
      case CaseStatus.pending:
        badgeColor = const Color(0xFFF97316); // Orange
        badgeBgColor = const Color(0xFFF97316).withOpacity(0.12);
        badgeText = 'CLAIM ELIGIBLE';
        trailingIcon = Icons.stars_rounded;
        break;
      case CaseStatus.completed:
        badgeColor = const Color(0xFF10B981); // Green
        badgeBgColor = const Color(0xFF10B981).withOpacity(0.12);
        badgeText = 'COMPLETED';
        trailingIcon = Icons.check_circle_outline;
        break;
    }

    final subtitleText = route != null && route!.isNotEmpty
        ? '$airlineName  •  $route  •  $disruptionType'
        : '$airlineName  •  $disruptionType';

    final effectiveStepText = stepText ??
        (isDisruptionCancelled
            ? 'Confirm disruption details'
            : 'Confirm disruption details');

    return Container(
      padding: const EdgeInsets.all(22),
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: badgeColor.withOpacity(0.3),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                  child: Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    flightCode,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBgColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: badgeColor.withOpacity(0.4),
                      ),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              )),
              const SizedBox(width: 8),
              Row(
                children: [
                  Icon(
                    trailingIcon,
                    color: badgeColor,
                    size: 20,
                  ),
                  if (onDismiss != null) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onDismiss,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFFEF4444),
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitleText,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          if (status == CaseStatus.inProgress ||
              status == CaseStatus.pending) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    effectiveStepText,
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(0.55),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor:
                    Theme.of(context).colorScheme.surface.withOpacity(0.5),
                valueColor: AlwaysStoppedAnimation<Color>(isDisruptionCancelled
                    ? const Color(0xFFEF4444)
                    : const Color(0xFFFFC229)),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 18),
            _buildButton(
              context,
              buttonText ?? 'Start Resolution',
              onPressed: onPressed ??
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ResolutionWorkflowScreen(
                            alert: AlertModel(
                          id: '',
                          userId: '',
                          flightCode: flightCode,
                          airline: airlineName,
                          priority: 'HIGH',
                          eventType: disruptionType,
                          message: route == null ? '' : '($route)',
                          isRead: false,
                          source: 'Claim',
                          createdAt: '',
                        )),
                      ),
                    );
                  },
            ),
          ] else if (status == CaseStatus.completed) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resolution Status',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.4),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Compensation Received',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    compensationAmount ?? 'Amount unavailable',
                    style: const TextStyle(
                      color: Color(0xFF10B981),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildButton(BuildContext context, String text,
      {required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFC229), // Brand yellow
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              color: Colors.black,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
