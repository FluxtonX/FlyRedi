# Flight consistency review

The six supplied screenshots describe three linked failures: LH594 displayed as ABV–PHC instead of FRA–ABV; flight times and status contradicted the selected occurrence; Resolve substituted a sample domestic flight and treated monitoring as a claim trigger. The forwarded APK deadline is historical context, not a new build instruction.

## Implementation plan and completed changes

1. Validate flight number, departure date and route before accepting status or position responses. Reject absent and ambiguous matches. Include route in cache/request keys.
2. Keep local airport times independent of the device timezone. Show timezone context, use UTC schedule fields for international durations, and show missing gate data explicitly.
3. Persist observed delays alongside status. Share delay/cancellation eligibility between Resolve and View Disruption. Risk, gate changes and reading alerts do not create or remove claims.
4. Carry the selected flight, route, flight date and booking reference into resolution. Remove sample domestic identities, invented booking references and fixed financial amounts. Filing a claim no longer changes operational flight status.
5. Replace the static disruptions screen with actual saved disrupted occurrences. Preserve claim resolution choice in email preview and normalize claim progress.
6. Add regression coverage for international leg selection, date/route rejection, repeated flight numbers, risk-only flights, read alerts and shared resolution context.

## Verification boundaries

Regression tests use deterministic provider-shaped responses; they do not prove that the live AirLabs subscription returns schedules, gates or historical dates. If the real-time endpoint returns a different occurrence, the app now refuses it. Previously saved incorrect routes need to be re-entered from a verified lookup rather than silently guessed or overwritten.

Device UI, authenticated Firestore writes, email delivery and end-to-end claim submission require a configured runtime/account. The screenshot's August 2026 schedule is a reference fixture, not a verified current schedule. Existing legal content, document upload simulation and claim delivery infrastructure are outside this flight consistency regression suite.
