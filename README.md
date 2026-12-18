# mi-do

An android to-do list built with flutter, Riverpod and GoRouter.

## Run on Android

Connect an Android phone with USB debugging enabled or start an emulator.

```sh
flutter pub get
flutter run
```

Choose the Android device if Flutter asks.

## Saving tasks

The app converts the task list to JSON and saves it on the device with `shared_preferences`. When the app starts, it reads the saved JSON and restores the tasks, including their completion times.
