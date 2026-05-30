# 📍 Seydişehir 42 — Local Business & Community Portal

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/Riverpod-02569B?style=for-the-badge" alt="Riverpod" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="License" />
</p>

---

## 🌟 Overview

**Seydişehir 42** is an all-in-one localized business directory and community hub platform built for the residents and business owners of **Seydişehir, Turkey**. Designed with a modern mobile-first interface, it connects local merchants directly with customers through a rich coupon management system, local announcements directory, and interactive event calendar.

---

## ✨ Key Features

### 🔑 Secure Authentication & Role Management
* **Firebase Auth Integration:** Users can sign up securely using email/password.
* **Role-Based Views:** Transparent switching between normal user access (coupon consumers) and business owner access (coupon creators).

### 🏷️ Business Dashboard (Merchant Portal)
* **Coupon Creation Engine:** Local merchants can define discount rates, validation periods, descriptions, and publish deals in real-time.
* **Business Insights:** Local businesses can track active deals and manage their store presence.

### 🎫 Interactive Coupon Explorer
* **Deals Showcase:** Users can view, explore, and filter active local coupons and discounts.
* **Redemption Flow:** Quick redemption process to help users claim deals directly at physical stores.

### 📅 Local Events & News Feed
* **Community Calendar:** Dynamic directory displaying local Seydişehir news, updates, events, and community announcements.

---

## 🛠️ Architecture & Tech Stack

The project follows a modular **Feature-First** architecture (Clean Code guidelines) to ensure scalability and maintainability:

```text
lib/
├── core/
│   ├── router/          # App navigation routing with GoRouter
│   └── theme/           # Design system, custom palettes, typography
├── features/            # Modular feature components
│   ├── auth/            # Authentication screens (Login, Sign-Up)
│   ├── business/        # Business Dashboard & Coupon Creation
│   ├── coupons/         # Coupon listings & detail views
│   ├── events/          # Local events & news feed
│   ├── home/            # App dashboard/hub screen
│   ├── profile/         # User profile management
│   └── splash/          # Splash animation screen
└── models/              # Structured models (AppUser, Coupon, etc.)
```

* **Framework:** Flutter & Dart
* **Backend Services:** Firebase Firestore (real-time NoSQL DB) & Firebase Authentication
* **State Management:** Riverpod (efficient, testable, and compile-safe state control)
* **Routing:** GoRouter (declarative deep-link friendly navigation)
* **Responsiveness:** Sizer (adaptive layout ratios for all tablet/phone screens)

---

## 🚀 Getting Started

### Prerequisites
Make sure you have Flutter SDK installed on your system.

```bash
# Check your environment setup
flutter doctor
```

### Installation

1. **Clone the Repository:**
   ```bash
   git clone https://github.com/omrfarukkahraman/seydisehir-42.git
   cd seydisehir-42
   ```

2. **Install Dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase:**
   Create a new project on [Firebase Console](https://console.firebase.google.com/), add Android/iOS apps, and generate configuration files:
   * **Android:** Download `google-services.json` and place it in `android/app/`
   * **iOS:** Download `GoogleService-Info.plist` and place it in `ios/Runner/`
   * Alternatively, run the FlutterFire CLI command inside the directory.

4. **Launch the Project:**
   ```bash
   flutter run
   ```

---

## 🧑‍💻 Author

* **Ömer Faruk Kahraman**
* GitHub: [@omrfarukkahraman](https://github.com/omrfarukkahraman)
* LinkedIn: [Ömer Faruk Kahraman](https://www.linkedin.com/in/%C3%B6mer-faruk-kahraman-aa4808273/)

---

## 📄 License

This project is licensed under the MIT License.
