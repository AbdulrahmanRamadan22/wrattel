<div align="center">
  <img src="assets/screenshots/ورتل ايقون.png" width="200" alt="Wratil Logo" />
  <h1>Wratil</h1>
  <p>The Ultimate Ecosystem for Quranic Mastery & Digital Education</p>
</div>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-brightgreen?style=for-the-badge" />
  <img src="https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge" />
</p>

<hr>

## 📑 Table of Contents

- ⚡ [Quick Start](#-quick-start)
- 💎 [Features](#-features)
- 🚀 [Technologies Used](#-technologies-used)
- 🏗 [Architecture](#-architecture)
- 📱 [Screenshots](#-screenshots)
- 📂 [Project Structure](#-project-structure)
- 🏁 [Setup and Installation](#-setup-and-installation)
- 💡 [Challenges & Solutions](#-challenges--solutions)
- 📬 [Get In Touch](#-get-in-touch)
- 📄 [License](#-license)

<hr>

## ⚡ Quick Start

```bash
git clone https://github.com/AbdulrahmanRamadan22/wratil.git
cd wratil
flutter pub get
flutter run
```

<hr>

## 💎 Features

- 📱 **Onboarding Experience:** Interactive walkthrough to introduce users to the platform's core values and features.
- 🔐 **Advanced Authentication:** Secure login and registration with multi-step validation, including OTP verification via **Pinput** and automated country selection.
- 🏠 **Smart Home Dashboard:** A dynamic hub featuring featured teachers, educational tracks, and a live banner system for promotions.
- 🎙️ **Live Sessions (Agora RTC):** High-fidelity real-time voice and video communication supporting direct calls, scheduled sessions, and broadcasting.
- 📖 **Interactive Quran Reader:** A professional reading experience utilizing **Syncfusion PDF** with optimized reading modes for study and recitation.
- 👨‍🏫 **Teacher Discovery:** Advanced multi-filter search system (Riwaya, Specialty, Nationality) with detailed teacher profiles and favorites.
- 📅 **Session Booking System:** Real-time slot management browsing teacher availability and automated session reminders.
- 💳 **Commerce & Wallet Ecosystem:** Subscription packages, coupon support, and a unique **Gifting** system for sharing educational plans.
- 🌐 **Global Localization:** Full native support for Arabic and English with automated RTL/LTR layout switching.
- 🎭 **Animations & Feedback:** Engaging UI using **Lottie** animations and **Skeletonizer** for modern shimmer loading effects.
- 🛠️ **Error Handling & Reliability:** Global standardized error messages and advanced network logging for maintainability.
- 💾 **State Persistence:** Secure management of sensitive data and tokens using encrypted local storage.

<hr>

## 🚀 Technologies Used

**State & DI**
<br>
<img src="https://img.shields.io/badge/BLoC-593196?style=flat-square&logo=bloc" /> <img src="https://img.shields.io/badge/GetIt-blue?style=flat-square" />

**Networking**
<br>
<img src="https://img.shields.io/badge/Dio-red?style=flat-square" /> <img src="https://img.shields.io/badge/Retrofit-orange?style=flat-square" /> <img src="https://img.shields.io/badge/Pusher-blueviolet?style=flat-square&logo=pusher" />

**UI & Media**
<br>
<img src="https://img.shields.io/badge/Lottie-green?style=flat-square" /> <img src="https://img.shields.io/badge/Skeletonizer-blue?style=flat-square" /> <img src="https://img.shields.io/badge/Chewie-orange?style=flat-square" /> <img src="https://img.shields.io/badge/Syncfusion-brightgreen?style=flat-square" />

**Storage**
<br>
<img src="https://img.shields.io/badge/Secure--Storage-blue?style=flat-square" /> <img src="https://img.shields.io/badge/Shared--Preferences-darkblue?style=flat-square" />

<hr>

## 🏗 Architecture

The project follows a **Feature-Driven Modular Architecture** paired with the **Repository Pattern**. This ensures a clean separation of concerns between the UI, business logic, and data layers.

- **Presentation Layer:** Uses BLoC/Cubit for predictable state management.
- **Domain Layer:** Pure Dart entities and data models.
- **Data Layer:** Repositories handling remote (Retrofit/Dio) and local (SharedPrefs/SecureStorage) data sources.

<hr>

## 📱 Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center"><img src="assets/screenshots/onboarding.png" width="200" /><br><b>✨ Onboarding</b></td>
      <td align="center"><img src="assets/screenshots/home.png" width="200" /><br><b>🏠 Home Hub</b></td>
      <td align="center"><img src="assets/screenshots/quran.png" width="200" /><br><b>📖 Quran Reader</b></td>
    </tr>
    <tr>
      <td align="center"><img src="assets/screenshots/my_sessions.png" width="200" /><br><b>📅 My Sessions</b></td>
      <td align="center"><img src="assets/screenshots/booking.png" width="200" /><br><b>📅 Booking</b></td>
      <td align="center"><img src="assets/screenshots/packages.png" width="200" /><br><b>💳 Subscription Packages</b></td>
    </tr>
  </table>
</div>

<hr>

## 📂 Project Structure

### Directory Descriptions

- **`/assets`**: Contains static resources such as images, Cairo fonts, Lottie animations, and JSON localization files.
- **`/lib/core`**: The backbone of the application, containing shared infrastructure and global configurations:
  - **`/cache`**: Management of local storage using `Shared Preferences` and `Secure Storage` for tokens.
  - **`/config`**: App-wide environment configurations and global settings (e.g., Base URLs).
  - **`/constants`**: Reusable string constants, asset paths, and API endpoint keys.
  - **`/di`**: Dependency Injection setup using `GetIt` for service locator pattern.
  - **`/helpers`**: Extension methods and utility helper functions (e.g., date formatting).
  - **`/localization`**: Configuration for multi-language support (Arabic/English).
  - **`/networking`**: Centralized API logic including `Dio` factory, `Retrofit` services, and `Pusher` integration.
  - **`/routing`**: Decoupled navigation logic and route name definitions.
  - **`/theme`**: Global design system including color palettes, typography, and theme data.
  - **`/widgets`**: Reusable global UI components used across multiple features.
- **`/lib/features`**: Modular feature-based structure where each feature is a self-contained unit:
  - **`/{feature_name}/data`**: Contains data models (DTOs) and Repository implementations.
  - **`/{feature_name}/logic`**: Business logic layer utilizing `Cubit` or `BLoC` for state management.
  - **`/{feature_name}/ui`**: Presentation layer containing individual screens and feature-specific widgets.
- **`/test`**: Unit, widget, and integration tests to ensure code quality and reliability.

---

### Feature Breakdown Example

*Every module in the `features/` directory follows a consistent sub-structure:*

- **`/models`**: Data structures and JSON serialization logic.
- **`/repos`**: Abstract and concrete implementations for data fetching.
- **`/logic`**: State and Cubit files handling user events and UI updates.
- **`/ui`**: Highly modular screens and small UI components specific to the feature.

<hr>

## 🏁 Setup and Installation

### Prerequisites

Ensure the following are installed on your development machine:

- **[Flutter SDK](https://docs.flutter.dev/get-started/install):** (v3.19.0 or above recommended)
- **Dart SDK:** Bundled with Flutter.
- **[Android Studio](https://developer.android.com/studio):** Required for Android development and emulators.
- **[Xcode](https://developer.apple.com/xcode/):** (macOS only) Required for iOS development and simulators.
- **[CocoaPods](https://cocoapods.org/):** Dependency manager for iOS projects.
- **[Git](https://git-scm.com/downloads):** Required for version control.

---

### 📥 Cloning the Repository

```bash
git clone https://github.com/AbdulrahmanRamadan22/wratil.git
cd wratil
```

---

### 📦 Installing Dependencies

```bash
flutter pub get
```

---

### 🔑 Configuring API Keys & Environment

To enable real-time features, you must configure your API keys:

1. **Obtain Keys:**
   - **[Agora Console](https://console.agora.io/):** Create a project and get your **App ID**.
   - **[Pusher Dashboard](https://dashboard.pusher.com/):** Set up a channel and get your **App Key**.

2. **Update Environment File:**
   Edit the `lib/core/config/env_config.dart` file with your credentials:

   ```dart
   class EnvConfig {
     static const String agoraAppId = 'your_agora_app_id';
     static const String pusherAppKey = 'your_pusher_key';
   }
   ```

---

### ⚙️ Code Generation

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

### 📱 Running the App

#### Android

```bash
flutter run
```

#### iOS

```bash
cd ios && pod install && cd ..
flutter run
```

---

### 🛠️ Troubleshooting

| Issue | Fix |
|---|---|
| General issues | `flutter doctor` |
| iOS build failure | `rm -rf ios/Pods ios/Podfile.lock && cd ios && pod install && cd ..` |
| Android build failure | `cd android && ./gradlew clean` |
| State/cache issues | `flutter clean && flutter pub get` |

<hr>

## 💡 Challenges & Solutions

Real-world technical challenges faced during development and how they were solved:

### 1. Managing BLoC State Across Multi-Step Booking Flows
* **Problem**: The reservation process for Quran study sessions involves a multi-step flow (selecting a teacher, selecting dates/times from `TableCalendar`, and choosing packages/gifting). Keeping data consistent across these steps while allowing the user to seamlessly navigate back and forth to edit choices without resetting the state was difficult.
* **Solution**: I designed a unified `BookingCubit` that holds the entire form lifecycle using an immutable state object. Each intermediate screen dispatches actions that emit partial updates using `copyWith()`. By scoping the `BookingCubit` at the route group level via `BlocProvider`, navigating back and forward preserves previously selected parameters perfectly. The Cubit is automatically closed and garbage collected once the flow is finalized or exited.

### 2. Preventing Race Conditions During Token Refresh
* **Problem**: When a secure access token expires mid-session, multiple parallel API requests triggered simultaneously would all return a `401 Unauthorized` status. This would trigger multiple redundant token refresh API calls in parallel, leading to server-side race conditions and invalidating fresh tokens.
* **Solution**: I implemented a centralized `Dio` Interceptor equipped with a locking mechanism using a Dart `Completer`. The first request that encounters a `401` status locks the interceptor and initiates the token refresh call. All subsequent concurrent `401` requests wait on the same `Completer`'s future. Once the token is successfully refreshed and updated in `FlutterSecureStorage`, the lock is released, and all queued requests are retried with the fresh authorization header automatically.

### 3. High-Performance Quran PDF Reader with Offline Caching
* **Problem**: Integrating a premium reading experience using `Syncfusion PDF Viewer` meant dealing with large Quranic manuscript files. Fetching these files directly from remote URLs every time caused major delays, high mobile data consumption, and rendered the reader completely unusable when offline.
* **Solution**: I created an offline-first caching framework. Before opening the reader, the app queries the local documents directory via `path_provider`. If the file is not present locally, a single background download is initialized using `Dio` with real-time download progress visual indicators. Once the file is fetched, it is cached permanently to the device's storage. Future reads load instantly from the local file using `SfPdfViewer.file`, enabling lightning-fast offline reading.

### 4. Responsive & Adaptive UI Across Phones & Tablets
* **Problem**: The media-dense dashboard—featuring interactive teacher listings, search filters, and horizontal Lottie/shimmer elements—rendered beautifully on standard-sized phones but suffered from layout overflow and uncomfortably large typography on small screens and tablets.
* **Solution**: I integrated `flutter_screenutil` to establish a responsive design baseline (375 × 812 dp). All UI elements, fonts, margins, and border radii leverage responsive extensions (`.sp`, `.w`, `.h`, `.r`). Additionally, I wrote media-query breakpoint logic within the custom Cairo typography styles to dynamically switch to a multi-column grid view on tablets and scale font weights, ensuring a visually stunning and ergonomic UX on any screen size.

<hr>

## 📬 Get In Touch

<div align="center">

  <a href="https://www.linkedin.com/in/abdelrahman-ramadan22/">
    <img src="https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white" />
  </a>
  &nbsp;
  <a href="mailto:abdelrahmanramadan1910@gmail.com">
    <img src="https://img.shields.io/badge/Gmail-EA4335?style=for-the-badge&logo=gmail&logoColor=white" />
  </a>
  &nbsp;
  <a href="https://github.com/AbdulrahmanRamadan22">
    <img src="https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white" />
  </a>

</div>

<hr>

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for more details.

Copyright (c) 2024 Abdulrahman Ramadan

<hr>

<div align="center">
  Built with ❤️ by <a href="https://github.com/AbdulrahmanRamadan22">Abdulrahman Ramadan</a>
</div>
