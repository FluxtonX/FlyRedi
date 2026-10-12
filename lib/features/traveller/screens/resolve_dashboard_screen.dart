import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/trip_model.dart';
import '../models/alert_model.dart';
import '../utils/disruption_context.dart';
import 'resolution_workflow_screen.dart';
import '../widgets/traveller_bottom_nav.dart';
import '../widgets/resolve_header_gradient.dart';
import '../widgets/case_card.dart';
import '../presentation/providers/claim_provider.dart';
import '../presentation/providers/trips_provider.dart';
import '../presentation/providers/alert_provider.dart';

class ResolveDashboardScreen extends StatefulWidget {
  final bool showBottomNav;

  const ResolveDashboardScreen({
    super.key,
    this.showBottomNav = true,
  });

  @override
  State<ResolveDashboardScreen> createState() => _ResolveDashboardScreenState();
}

class _ResolveDashboardScreenState extends State<ResolveDashboardScreen> {
  final TextEditingController _flightController = TextEditingController();
  final TextEditingController _baggageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadClaims();
    });
  }

  Future<void> _loadClaims() async {
    if (!mounted) return;
    try {
      await context.read<ClaimProvider>().loadClaims();
    } catch (_) {}
  }

  @override
  void dispose() {
    _flightController.dispose();
    _baggageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final claimProvider = context.watch<ClaimProvider>();
    final claims = claimProvider.claims;
    final isLoading = claimProvider.isLoading && claims.isEmpty;

    // Use user's real trips for Active Cases
    final tripsProvider = context.watch<TripsProvider>();
    final trips = tripsProvider.trips;
    final isTripsLoading = tripsProvider.isLoading;

    final completedCases = claims
        .where((c) =>
            c.status.toUpperCase() == 'COMPLETED' ||
            c.status.toUpperCase() == 'REJECTED')
        .toList();
    bool isEmptyCompleted = completedCases.isEmpty;

    final alerts = context.watch<AlertProvider>().alerts;
    final disruptedTrips =
        trips.where((trip) => tripNeedsResolution(trip, alerts)).toList();

    final activeClaims = claims
        .where((c) =>
            c.status.toUpperCase() != 'COMPLETED' &&
            c.status.toUpperCase() != 'REJECTED')
        .toList();

    final unclaimedDisruptedTrips = disruptedTrips
        .where((trip) => !activeClaims.any((claim) =>
            claim.tripId == trip.id ||
            (normalizeFlightCode(claim.flightCode) ==
                    normalizeFlightCode(trip.flightNumber) &&
                claim.flightDate != null &&
                claim.flightDate!.split('T').first ==
                    trip.departureDate.split('T').first)))
        .toList();

    final activeCasesCount =
        activeClaims.length + unclaimedDisruptedTrips.length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _loadClaims,
          color: const Color(0xFFFFC229),
          backgroundColor: Theme.of(context).colorScheme.surface,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ResolveHeaderGradient(),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Active Cases',
                                style: TextStyle(
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$activeCasesCount in progress',
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.38),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _showSelectFlightClaimBottomSheet(
                                context, trips),
                            icon: const Icon(Icons.add_rounded,
                                color: Colors.black, size: 18),
                            label: const Text(
                              'File Claim',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFC229),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (isTripsLoading || isLoading)
                        Container(
                          height: 140,
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFFFFC229)),
                          ),
                        )
                      else if (trips.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            children: [
                              Icon(Icons.flight_takeoff_rounded,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.25),
                                  size: 36),
                              const SizedBox(height: 10),
                              Text(
                                'No flights added yet',
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.4),
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Add a trip from the Trips tab',
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.25),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (activeCasesCount == 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 36, horizontal: 20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            children: [
                              const Icon(
                                Icons.verified_outlined,
                                color: Color(0xFF10B981),
                                size: 36,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No active disruptions',
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.6),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Sentinel is monitoring your flights.\nDisrupted flights will appear here automatically.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.38),
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    _showSelectFlightClaimBottomSheet(
                                        context, trips),
                                icon: const Icon(Icons.note_add_rounded,
                                    color: Colors.black, size: 18),
                                label: const Text(
                                  'File Claim Manually',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFC229),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        ...activeClaims.map((claim) => CaseCard(
                              flightCode: claim.flightCode,
                              airline: claim.airline,
                              route: claim.route,
                              disruptionType: claim.disruptionType,
                              status: CaseStatus.inProgress,
                              progress: claim.progress,
                              stepText: claim.status,
                              buttonText: 'Continue Claim Workflow',
                              onPressed: () => _openResolution(AlertModel(
                                id: claim.id,
                                userId: '',
                                flightCode: claim.flightCode,
                                airline: claim.airline,
                                priority: 'HIGH',
                                eventType: claim.disruptionType,
                                message: claim.route == null
                                    ? ''
                                    : '(${claim.route})',
                                flightDate: claim.flightDate,
                                isRead: false,
                                source: 'Claim',
                                createdAt: '',
                              )),
                              onDismiss: () => _confirmRemoveClaim(
                                  context, claim.id, claim.flightCode),
                            )),
                        ...unclaimedDisruptedTrips.map((trip) {
                          final isCancelled =
                              trip.status.toLowerCase().contains('cancel');
                          final isDelayed =
                              trip.status.toLowerCase().contains('delay');
                          final disruptionLabel = isCancelled
                              ? 'Flight Cancelled'
                              : isDelayed
                                  ? 'Flight Delayed'
                                  : (trip.status.isNotEmpty
                                      ? trip.status[0].toUpperCase() +
                                          trip.status.substring(1)
                                      : 'Flight Disrupted');
                          final code = trip.flightNumber.isNotEmpty
                              ? trip.flightNumber
                              : trip.tripName;
                          return CaseCard(
                            flightCode: code,
                            airline: resolutionForTrip(trip, alerts).airline,
                            route: '${trip.origin} → ${trip.destination}',
                            disruptionType: disruptionLabel,
                            status: CaseStatus.inProgress,
                            progress: 0.25,
                            stepText: 'Confirm disruption details',
                            buttonText: 'Start Resolution',
                            onPressed: () => _openResolution(
                                resolutionForTrip(trip, alerts)),
                            onDismiss: () =>
                                _confirmRemoveTripCase(context, trip.id, code),
                          );
                        }),
                      ],
                      const SizedBox(height: 32),
                      Text(
                        'Completed Cases',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (isLoading)
                        Container(
                          height: 100,
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFFFFC229)),
                          ),
                        )
                      else if (isEmptyCompleted)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'No completed cases yet',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.4),
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else
                        ...completedCases.map((claim) => CaseCard(
                              flightCode: claim.flightCode,
                              airline: claim.airline,
                              disruptionType: claim.disruptionType,
                              status: CaseStatus.completed,
                              compensationAmount:
                                  claim.compensationAmount ?? 'N/A',
                            )),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? const TravellerBottomNav(activeIndex: 2)
          : null,
    );
  }

  void _showSelectFlightClaimBottomSheet(
      BuildContext context, List<TripModel> savedTrips) {
    final alerts = context.read<AlertProvider>().alerts;
    final trips =
        savedTrips.where((t) => tripNeedsResolution(t, alerts)).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8),
          child: SingleChildScrollView(
              child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Flight for Compensation',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'File a claim for flight cancellation, delay, or lost baggage.',
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                if (trips.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(
                      child:
                          Text('No delayed or cancelled flights to resolve.'),
                    ),
                  )
                else
                  ...trips.map(
                    (trip) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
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
                          Expanded(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trip.flightNumber,
                                style: TextStyle(
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${trip.origin} → ${trip.destination}  ·  ${trip.departureDate}',
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.5),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          )),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFC229),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              _openResolution(resolutionForTrip(trip, alerts));
                            },
                            child: const Text(
                              'File Claim',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          )),
        );
      },
    );
  }

  void _openResolution(AlertModel alert) {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResolutionWorkflowScreen(alert: alert),
        ));
  }

  void _confirmRemoveClaim(
      BuildContext context, String claimId, String flightCode) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove Case?',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to remove flight $flightCode from Active Cases?',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final claimProvider = context.read<ClaimProvider>();
              Navigator.pop(dialogContext);
              final success = await claimProvider.deleteClaim(claimId);
              if (!mounted) return;
              if (success) {
                messenger.showSnackBar(
                  SnackBar(
                    content:
                        Text('Case $flightCode removed from Active Cases.'),
                    backgroundColor: const Color(0xFF10B981),
                  ),
                );
              }
            },
            child: const Text(
              'Remove',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmRemoveTripCase(
      BuildContext context, String tripId, String flightCode) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove Case?',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to remove flight $flightCode from Active Cases?',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final tripsProvider = context.read<TripsProvider>();
              Navigator.pop(dialogContext);
              final success = await tripsProvider.dismissTripResolution(tripId);
              if (!success) return;
              if (!mounted) return;
              _loadClaims();
              messenger.showSnackBar(
                SnackBar(
                  content: Text('Case $flightCode removed from Active Cases.'),
                  backgroundColor: const Color(0xFF10B981),
                ),
              );
            },
            child: const Text(
              'Remove',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
