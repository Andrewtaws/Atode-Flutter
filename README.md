# Atode (Flutter)

Atode helps you park a worry now and collect it at a set time, based on the CBT technique of worry postponement. This is the Flutter app for Android and iOS. The web prototype it is based on lives in [Andrewtaws/Atode](https://github.com/Andrewtaws/Atode).

Everything stays on the phone. There are no accounts and nothing is sent anywhere. Atode isn't for emergencies, and the help screen stays in every version.

The app must meet WCAG 2.2 Level AA. See [docs/accessibility.md](docs/accessibility.md) for how each criterion is met and checked.

## Run it

You need Flutter 3.50.3 (stable) and Android Studio with an Android emulator, or an Android phone with USB debugging on.

```sh
flutter pub get
flutter run
```

## Check it

```sh
dart format lib test
flutter analyze
flutter test
```

GitHub Actions runs the same checks on every pull request and builds a debug Android app. You can download it from the run's **Artifacts** section and install it on a phone.

## Test builds for Google Play

The **Release build** workflow makes a signed app bundle for Play Console internal testing. [docs/release.md](docs/release.md) has the one-time setup and the steps for each build.

## iOS

The `ios/` project is included so the same code runs on iPhone later. Building it needs a Mac with Xcode, and releasing it needs an Apple developer account.
