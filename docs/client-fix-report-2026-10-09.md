# FlyRedi — Issue Resolution Report

**Date:** 9 October 2026  
**Scope:** Flight monitoring consistency, resolution workflows and Android build compatibility  
**Status:** Code fixes completed; regression tests and Android debug build passed. Live device and service verification remain pending.

## Reported issues and completed fixes

| Reported issue | Resolution |
|---|---|
| LH594 displayed an incorrect domestic route instead of the selected international flight. | Status and position responses now validate flight number, departure date and route. Incorrect or ambiguous occurrences are rejected rather than substituted. |
| Repeated flight numbers could mix different dates or flight legs. | Status and position cache keys now include the selected date and route. Alert association also checks the specific flight occurrence. |
| Flight times, status and monitoring details were inconsistent. | Airport-local time handling was preserved and timezone context added. International duration calculations use UTC schedule fields when available. Observed delays are persisted alongside flight status. |
| Missing gate information was presented as if it would necessarily become available after activation. | The interface now explicitly identifies gate or terminal details that the data source has not supplied. |
| Newly monitored or high-risk flights appeared in Resolve without a delay or cancellation. | Resolve eligibility is shared across entry points and requires delay or cancellation evidence. High risk and gate notifications alone do not create resolution cases. |
| “Continue Claim” substituted sample domestic flight details. | Resolution now carries the selected flight context. Sample flight identities, booking references, passenger contact details and fixed financial amounts were removed from the reviewed workflow. Missing details are shown explicitly. |
| Resolve and “View Disruption” followed inconsistent paths. | Both use shared disruption rules and the same resolution workflow. The static disruptions screen was replaced with saved disrupted flight occurrences. |
| Filing or dismissing a case changed operational flight status. | Filing no longer marks a flight cancelled. Dismissal is stored separately and preserves the actual flight status. |
| Claim progress and resolution choice were inconsistent. | Percentage and fractional progress values are normalized. The passenger’s selected resolution option is passed into email preview. |
| Flutter could not build Android because the Gradle toolchain was below the installed SDK’s minimum requirements. | Gradle was upgraded to 8.14, Android Gradle Plugin to 8.11.1 and Kotlin to 2.2.20. Existing Flutter compatibility flags were retained. |

## Verification results

| Check | Result |
|---|---|
| Automated regression suite | **12 tests passed.** |
| International flight identity and occurrence matching | Passed, including rejection of incorrect dates, routes and flight numbers. |
| Resolution eligibility | Passed for risk-only flights, gate alerts, read delay alerts, repeated flight numbers and delayed arrivals. |
| Workflow context and presentation | Passed for Lufthansa international details, claim progress normalization and a 320-pixel-wide case card. |
| Flutter analyzer | No errors or warnings reported; 1,176 informational lint notices remain. |
| Git whitespace validation | Passed. |
| Android debug APK | **Successfully built** with `flutter build apk --debug`. |

**APK location:** `build/app/outputs/flutter-apk/app-debug.apk`

## Remaining verification before client acceptance

- Run the application on the Pixel XL and verify the complete monitoring-to-resolution journey with an authenticated account.
- Confirm live AirLabs responses for the selected flight date and route, including schedule, status and available gate data. Automated tests use deterministic fixtures and do not establish live provider coverage.
- Verify authenticated Firestore updates, document handling, email delivery and end-to-end claim submission in the configured runtime.
- Re-enter previously saved incorrect flight routes through a verified lookup. Existing records were not silently rewritten.

The supplied August 2026 flight schedule was used as a regression reference, not independently verified as a current schedule. Existing legal content and document upload simulation were not validated by this regression suite. The Android build still emits future-version and deprecation warnings; these did not prevent the debug APK from building.
