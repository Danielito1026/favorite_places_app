# Favorite Places App

A Flutter application that allows users to save and manage their favorite places. The app integrates with Google Maps and uses location services to display and select places on a map.

## Prerequisites

Before running the project, you must provide a Google Maps API key for both Flutter and the native Android configuration.

## Environment Setup

### 1. Create a `.env` file

Create a `.env` file in the project root:

```env
GOOGLE_MAP_API_KEY=YOUR_GOOGLE_MAPS_API_KEY
```

This key is used by the Flutter application through the `flutter_dotenv` package.

### 2. Configure Android API Key

Open `android/local.properties` and add:

```properties
MAPS_API_KEY=YOUR_GOOGLE_MAPS_API_KEY
```

This key is used by the native Android Google Maps SDK and is injected into `AndroidManifest.xml` during the build process.

### Example

```env
# .env
GOOGLE_MAP_API_KEY=AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

```properties
# android/local.properties
MAPS_API_KEY=AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

## Important

The following files contain secrets and should **not** be committed to source control:

- `.env`
- `android/local.properties`

Make sure they are included in `.gitignore`.

## Installation

1. Clone the repository.
2. Create the required `.env` file.
3. Add your Google Maps API key to `android/local.properties`.
4. Install dependencies:

```bash
flutter pub get
```

5. Run the application:

```bash
flutter run
```

## Resources

- https://docs.flutter.dev/get-started/learn-flutter
- https://docs.flutter.dev/get-started/codelab
- https://docs.flutter.dev/reference/learning-resources
- https://docs.flutter.dev/

For additional Flutter documentation, tutorials, and API references, visit the official Flutter documentation site.