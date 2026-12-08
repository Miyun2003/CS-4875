# CS-4875 Project: Consumer Expiration Tracker

## Set-Up

1. Follow the directions for installing the Flutter SDK at [docs.flutter.dev/install](https://docs.flutter.dev/install) (Recommended to set up with VS Code).
2. Install the Dart and Flutter extensions by Dart Code for VS Code.
3. For access to the Android Emulator and SDK, install Android Studio at [developer.android.com/studio](https://developer.android.com/studio).
4. In the terminal, run `flutter doctor` to see if any dependencies or licenses are missing.


## Accessing the GitHub Repo

1. In a new terminal run:
```bash
git clone https://github.com/Miyun2003/CS-4875.git
```

2. Search for the `FreshGuard` folder and open it in VS Code

3. Make sure you're in the main branch by running this in the terminal:
```bash
git checkout main
```

4. Pull the changes from the main branch by running this in your terminal:
```bash
git pull origin main
```

## Getting the Project to Run

> **Note:** Make sure the `pubspec.yaml` file does not get moved from the `cet` directory.

1. Navigate from the `FreshGuard` directory to the `cet` directory by running this in your terminal:
   ```bash
   cd cet
   ```
2. Check if the `pubspec.yaml` file is configured and downloaded libraries properly by running:
   ```bash
   flutter pub get
   ```
3. If using an emulator, look at the bottom right next to the bell icon for a message saying **No Device**. Click it, and a search bar will appear at the top of the screen. If you do not see an Android emulator, create one, set it as your target device, and the emulator window will open.
4. Once the emulator is running, run the project on the device by running:
   ```bash
   flutter run
   ```
