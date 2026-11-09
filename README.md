# Card Management Screen

This Flutter app implements a CRED-inspired card management experience with a mock API-backed data source, animated card stack interactions, and a detail sheet overlay.

## Architecture

- Clean feature-first structure under the `lib/features/bills` domain.
- Data layer: API client, remote data source, repository, and model parsing.
- Presentation layer: BLoC state handling, card stack widget, and detail overlay UI.
- Dependency injection: `GetIt` service locator is used to centralize repository and remote data source creation.

## State management

- `flutter_bloc` is used for UI state handling.
- `BillsBloc` exposes `BillsLoadRequested` and `BillsRefreshRequested` events.
- UI renders distinct states for initial loading, loaded data, and failure.

## Tech decisions

- The card collection uses a custom `ListView`/painted stack approach rather than a standard carousel to maintain smooth scroll and custom unfold animation behavior.
- The app is intentionally designed to avoid frame-heavy layout rebuilds by minimizing expensive nested rebuilds and using simplified transforms during scroll.
- A mock API contract is used to simulate network-driven data and keep the app faithful to real-world production patterns.

## API and mock data

- API base is configured in `lib/core/constants/api_constants.dart`.
- The repository reads the `card-management` endpoint as a mock data source.
- The response is mapped into domain entities used by the UI.

## DI setup

- Initialization is defined in `lib/core/di/service_locator.dart`.
- The app entry point in `lib/main.dart` calls the dependency initialization before launching the UI.
- `lib/app.dart` accepts an optional repository override to make widget testing dependable and deterministic.

## Tests covered

- Repository parsing test for mock payload validation.
- Widget test for screen rendering.
- Frame-budget check for the animated stack to catch major jank.

## Assumptions

- The API response payload matches the mock JSON schema used in the project.
- The card list is intentionally visual rather than a true reusable carousel component.
- Image content is treated as remote network images with fallback handle support.
- The exact motion timing in the source reference video was approximated to remain performant and stable across devices.

## AI usage disclosure

This implementation involved AI-assisted refinement during planning, code generation, and test validation. The production logic was reviewed and adapted to fit the requested app behavior.

## Running locally

```bash
flutter pub get
flutter test
flutter run
```

## Submission notes

- Local Git repository is initialized for version tracking.
- Generated build artifacts should be removed before final upload packaging.
- APK or video walkthroughs require platform-side tooling outside this CLI environment; this project is prepared for those steps to be executed on a local machine or device farm.
