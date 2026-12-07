# Architecture decisions

The course owner for each item is [student name to confirm].

| Decision | Reason | Rejected alternative | Owner |
| --- | --- | --- | --- |
| Feature-first folders | Keeps each flow together | Global folders for all screens and models | [Student] |
| Provider and ChangeNotifier | Supports scoped reactions with course tooling | Riverpod | [Student] |
| Constructor injection | Supports explicit dependencies and fakes | Service locator | [Student] |
| API clients behind repositories | Centralizes HTTP and mapping | Network calls in widgets | [Student] |
| Sealed API errors | Lets presentation handle each failure type | Untyped server errors | [Student] |
| Scoped session navigation | Disposes protected routes on sign-out | Global routes that outlive sessions | [Student] |
| Secure token storage | Persists only the demo session marker securely | Preferences for tokens | [Student] |
| Preferences for small settings | Keeps theme and settings available at startup | Files for individual settings | [Student] |
| Document-directory cache on Android | Retains matching search pages across launches | Temporary-directory cache | [Student] |
| Offline fake repositories | Covers key flows with deterministic records | A network-dependent demo account | [Student] |
| Query generation counter | Discards late search responses | A cancellation dependency | [Student] |
| Statistics derived from the collection | Shares current reading progress | A separate analytics backend | [Student] |
| Build-time environment values | Selects backend and fake mode at launch | Editing repository source per environment | [Student] |
