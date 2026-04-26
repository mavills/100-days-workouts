# 11Ups

A Flutter workout-tracker app for the **100 pushups** and **50 pullups** challenges
([hundredpushups.com](https://hundredpushups.com) / [50pullups.com](https://www.50pullups.com)).

It buckets you into the right stage based on a self-test, walks you through each day's sets,
records history, and nudges you to retest when you cross a stage boundary. Paper-style UI.

## Run it

You need:

- **Flutter 3.22.1** — easiest via [mise](https://mise.jdx.dev/) (the repo's `mise.toml` pins it):
  ```sh
  mise trust && mise install
  ```
  Or install Flutter manually from [flutter.dev](https://docs.flutter.dev/get-started/install).
- **Android SDK + an Android device or emulator** (only the Android target is set up).
  Android Studio is the simplest way to get the SDK and an emulator.

Then:

```sh
flutter pub get
flutter run
```

## Run on a physical phone (remote debugging)

1. Enable **Developer options** on the phone, then turn on **USB debugging**.
2. Plug it in over USB and accept the RSA prompt. Check it's visible:
   ```sh
   adb devices
   flutter devices
   ```
3. `flutter run` will pick it up automatically. To target it explicitly:
   ```sh
   flutter run -d <device-id>
   ```

### Wireless (no cable after setup)

Android 11+ supports wireless debugging directly:

1. On the phone: **Developer options → Wireless debugging → Pair device with pairing code**.
2. On your machine:
   ```sh
   adb pair <phone-ip>:<pair-port>      # use the pairing code shown on the phone
   adb connect <phone-ip>:<connect-port>
   flutter run
   ```

For older Android, plug in once and run `adb tcpip 5555 && adb connect <phone-ip>:5555`,
then unplug.
