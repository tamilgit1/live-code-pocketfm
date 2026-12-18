# live_code

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Flutter flavors

Android, iOS and macOS support `dev` (default), `staging` and `prod`. Set the corresponding API roots in [config/flavors.json](config/flavors.json) and pass the file at build or run time.

```sh
flutter run --flavor dev --dart-define-from-file=config/flavors.json
flutter run --flavor staging --dart-define-from-file=config/flavors.json
flutter build apk --flavor prod --dart-define-from-file=config/flavors.json
```

Each build reads its own URL from `DEV_API_BASE_URL`, `STAGING_API_BASE_URL` or `PROD_API_BASE_URL`. A nonempty URL selects remote data. Empty or omitted URLs default to mock data, including in prod. Check the production URL before release. An explicit `API_BASE_URL` overrides the flavor URL, and `DATA_SOURCE` overrides automatic source selection. All flavors share the original application ID. Build defines are visible in the app, so keep credentials out of the file.

### Android BuildConfig

Kotlin code can read `BuildConfig.FLAVOR`, `BuildConfig.API_BASE_URL` and `BuildConfig.DATA_SOURCE`. Gradle uses the global URL override first, then the flavor-specific Dart define, then the matching entry in `config/flavors.json`. Pass `--dart-define-from-file=config/flavors.json` to Flutter so Dart receives the same file values as Android. Rebuild after changes.

## Quiz data sources

- `flutter run` uses the mock HTTP client with a 500 ms delay per request.
- `flutter run --dart-define=DATA_SOURCE=local` reads bundled quiz data directly.
- `flutter run --dart-define=DATA_SOURCE=remote --dart-define=API_BASE_URL=https://example.org/api` uses a live server. Replace the example URL with the API root. Restart the app after changing build defines.

The client appends these routes to the API root and expects UTF-8 JSON arrays. IDs must be unique within each response.

- `GET /categories` returns objects with string `id`, `name`, and `image` (URL), plus integer `color` (ARGB).
- `GET /questions/{categoryId}` returns objects with string `id` and `question`, an `inputType`, and an answer key as shown below.

| `inputType` | Widget | `answer` example |
|---|---|---|
| `single_selection` (default) | Radio buttons | `1` |
| `mult_selection` or `multi_selection` | Checkboxes | `[0, 2]` |
| `oneliner` | Single-line field | `"Africa"` |
| `textBox` | Multiline field | `"Seine"` |

Choice questions include an `options` array of at least two strings. Indices start at zero. Selecting any checkbox enables navigation. Scoring requires the exact set in any order. Text fields require nonblank input. Without keywords, scoring compares the entire answer ignoring case and extra whitespace.

### Keyword scoring

For text and checkbox questions, supply a nonempty `keywords` array alongside or instead of `answer`. Matching ignores case and treats punctuation and whitespace as word separators.

- Text requires every keyword or phrase in any order. With `["Seine"]`, “The Seine flows through Paris” passes. Matching checks words only and cannot detect negation.
- For checkboxes, each keyword must match exactly one option label. With `["Asia", "Europe"]`, select both matching labels and no others. Reordering options works without updating indices when you omit `answer`.
- If both fields are present the reference text must contain all keywords, or the checkbox indices must match the labels identified by the keywords.

Scores are calculated on the device. Failed requests show a retry action. A successful empty array shows an empty state.

## Dependency injection and test-driven development

`QuizDependencies` in `lib/main.dart` owns an isolated `get_it` container configured in `lib/di/dependencies.dart`. GetIt registers the configured API service and repository implementations. Flutter providers expose the repositories by interface so screens and BLoCs remain independent of GetIt. Removing the dependency provider resets its container. In remote mode it owns one HTTP client created by `clientFactory` and closes it when the provider is disposed. Supply a fresh client from the factory.

For feature tests, wrap `MyApp` from `lib/app.dart` in `MultiRepositoryProvider` with fake `CategoryRepository` and `QuestionsRepository` values. See `test/dependency_injection_test.dart` for an example that covers retry and navigation.

For each behavior change, write a failing test first. Run the focused test and verify why it fails, implement the smallest change that passes, then refactor and run the full checks.

```sh
flutter test test/dependency_injection_test.dart
flutter test
flutter analyze
```
