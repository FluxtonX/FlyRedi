import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../presentation/providers/alert_provider.dart';
import '../presentation/providers/trips_provider.dart';
import '../utils/disruption_context.dart';
import 'resolution_workflow_screen.dart';

/// Both Trips and Resolve use the same occurrence and disruption rules.
class ActiveDisruptionsScreen extends StatelessWidget {
  const ActiveDisruptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripsProvider>();
    final alerts = context.watch<AlertProvider>().alerts;
    final trips =
        provider.trips.where((t) => tripNeedsResolution(t, alerts)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Disruptions')),
      body: provider.isLoading && trips.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : trips.isEmpty
              ? const Center(
                  child: Text('No delayed or cancelled flights to resolve.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: trips.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final trip = trips[index];
                    final alert = resolutionForTrip(trip, alerts);
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(trip.flightNumber,
                                style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 8),
                            Text(
                                '${alert.airline}\n${trip.origin} → ${trip.destination}\n${trip.departureDate}'),
                            const SizedBox(height: 12),
                            Text(alert.eventType),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ResolutionWorkflowScreen(alert: alert),
                                  )),
                              child: const Text('View Disruption'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
