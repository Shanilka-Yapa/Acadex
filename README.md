# Acadex

**Acadex** is a Flutter-based academic management application designed to help university students manage their academic information in one place.

The application provides tools for managing **timetables, attendance, GPA calculations, and academic information** with data stored locally on the device.

---

## System Architecture

The following diagram illustrates the overall architecture and main components of the Acadex application.

<p align="center">
  <img src="acadex-architecture.png" alt="Acadex System Architecture" width="800">
</p>

## Features

* 🏠 **Home Dashboard**

  * Quick access to academic information
  * Overview of important details

* 📅 **Timetable**

  * Add and manage class schedules
  * View timetable information easily

* 📊 **Attendance**

  * Record attendance
  * Track attendance percentages

* 🎓 **GPA Calculator**

  * Calculate semester GPA
  * Supports different grades and credit values
  * Uses weighted GPA calculation

* ⚙️ **More**

  * Additional application settings and information

* 💾 **Local Data Storage**

  * Uses Hive CE for local data persistence
  * Data is stored on the user's device

---

## Technologies Used

* **Flutter**
* **Dart**
* **Hive CE**
* **Hive CE Flutter**
* **Material Design**

### Dependencies

Main packages used in the project:

```yaml
hive_ce: ^2.19.3
hive_ce_flutter: ^2.3.4
```

Development packages:

```yaml
build_runner: ^2.15.1
hive_ce_generator: ^1.11.1
flutter_lints: ^6.0.0
```

---

# Getting Started

## Requirements

Before running Acadex from source, install the following:

* [Flutter SDK](https://docs.flutter.dev/get-started/install)
* [Dart SDK](https://dart.dev/get-dart)
* Android Studio or VS Code
* Android SDK
* Git

The project currently requires:

```text
Dart SDK: ^3.11.0
```

You can verify your Flutter installation using:

```bash
flutter doctor
```

Resolve any issues reported by `flutter doctor` before continuing.

---

# Installation from Source

## 1. Clone the Repository

Clone the project using Git:

```bash
git clone https://github.com/<YOUR-USERNAME>/acadex.git
```

Move into the project directory:

```bash
cd acadex
```

---

## 2. Install Dependencies

Run:

```bash
flutter pub get
```

This downloads all required Flutter and Dart packages.

---

## 3. Generate Hive Files

Acadex uses Hive CE for local data storage.

Generate the required Hive adapter files using:

```bash
dart run build_runner build --delete-conflicting-outputs
```

If you modify Hive models later, run the same command again.

---

## 4. Check Connected Devices

Connect an Android phone using USB, or start an Android emulator.

Check available devices:

```bash
flutter devices
```

Example:

```text
2 connected devices:

Android SDK built for x86
Chrome
```

---

## 5. Run the Application

Run the application using:

```bash
flutter run
```

If multiple devices are connected, specify the device:

```bash
flutter run -d <device-id>
```

You can find the device ID using:

```bash
flutter devices
```

---

# Installing Acadex on an Android Phone

There are two ways to install Acadex on an Android phone.

## Method 1 — Install the APK

This is the easiest method if you only want to use the application.

### Step 1: Build the APK

From the project root directory, run:

```bash
flutter build apk --release
```

After the build completes, the APK will be located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### Step 2: Transfer the APK to Your Phone

Transfer `app-release.apk` to your Android phone using one of the following:

* USB cable
* Google Drive
* OneDrive
* WhatsApp
* Telegram
* Email

### Step 3: Install the APK

Open the APK on your Android phone.

If Android asks for permission to install applications from that source:

1. Open **Settings**
2. Allow installation from the application you used to open the APK
3. Return to the APK
4. Tap **Install**

After installation, open **Acadex** from your app drawer.

> **Note:** The exact permission name may differ depending on the Android version and phone manufacturer.

---

# Method 2 — Install Directly Using USB

You can also install and run Acadex directly from your computer.

### Step 1: Enable Developer Options

On your Android phone:

1. Open **Settings**
2. Go to **About phone**
3. Find **Build number**
4. Tap **Build number** seven times
5. Developer options will be enabled

### Step 2: Enable USB Debugging

Go to:

```text
Settings → Developer options → USB debugging
```

Enable **USB debugging**.

The exact location may vary depending on the phone manufacturer.

### Step 3: Connect Your Phone

Connect the phone to your computer using a USB cable.

When the phone displays:

```text
Allow USB debugging?
```

Tap:

```text
Allow
```

### Step 4: Check the Device

Run:

```bash
flutter devices
```

Your Android phone should appear in the device list.

### Step 5: Run Acadex

Run:

```bash
flutter run
```

Flutter will build and install Acadex on the connected phone.

---

# Building a Release APK

To generate a release APK:

```bash
flutter build apk --release
```

APK location:

```text
build/app/outputs/flutter-apk/app-release.apk
```

For a smaller APK targeted to individual CPU architectures, you can use:

```bash
flutter build apk --split-per-abi
```

The generated APK files will be located in:

```text
build/app/outputs/flutter-apk/
```

---

# Project Structure

A simplified project structure is:

```text
acadex/
│
├── android/
├── ios/
├── lib/
│   ├── main.dart
│   └── ...
│
├── test/
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

The main Flutter application code is located inside:

```text
lib/
```

---

# Local Storage

Acadex uses **Hive CE** to store application data locally.

The application does not require a remote database for its core functionality.

This means academic information can be stored and accessed directly from the device.

Hive-generated files may need to be regenerated after modifying Hive model classes:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

# Troubleshooting

## `flutter` command not found

Make sure Flutter is installed and added to your system PATH.

Check the installation:

```bash
flutter doctor
```

---

## Dependencies are missing

Run:

```bash
flutter clean
flutter pub get
```

Then try:

```bash
flutter run
```

---

## Hive generated files are missing

Run:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Android phone is not detected

Check:

```bash
flutter devices
```

If the phone does not appear:

* Make sure USB debugging is enabled
* Unlock the phone
* Accept the USB debugging authorization prompt
* Try another USB cable
* Try another USB port
* Run:

```bash
flutter doctor
```

---

## Build problems

Try cleaning the project:

```bash
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

---

# Development

To contribute to or modify Acadex:

1. Clone the repository
2. Install Flutter
3. Run `flutter pub get`
4. Generate Hive files
5. Connect an Android device or start an emulator
6. Run the application

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

---

# License

This project is currently intended for academic and educational purposes.

---

## Author

**Shanilka T. Yapa**

Computer Engineering Undergraduate
University of Ruhuna
