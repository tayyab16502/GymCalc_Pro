# GymCalc Pro 🏋️‍♂️

An offline-first, comprehensive fitness and nutrition companion designed to keep you consistent and on track with your health goals.

## 🚀 Overview
GymCalc Pro is a robust mobile application that manages workout schedules, tracks daily macros, and calculates dynamic health metrics (TDEE/BMR). Engineered with an offline-first architecture, it ensures a seamless user experience without internet dependency, while keeping data securely synchronized with the cloud in the background.

## ✨ Key Features
* **Smart Background Reminders:** Precision scheduling for hydration, meals, and workouts using `awesome_notifications`. Alerts trigger reliably even when the app is completely terminated.
* **Dynamic Goal Engine:** Auto-calculates BMR and TDEE (Mifflin-St Jeor equation) based on real-time user demographics, metrics, and activity levels.
* **Offline-First Architecture:** Utilizes **Isar Database** for lightning-fast local reads/writes, paired with a custom background sync service that pushes data to **Firebase Firestore** when online.
* **Advanced Notification Center:** Features grouped notifications (Today, Yesterday) with a dynamic unread badge count updating seamlessly via Riverpod.
* **Personalized Settings:** Granular control over smart reminders, exact macro splits (Protein, Carbs, Fats), and persistent theming (Light/Dark/AMOLED).

## 📱 Screenshots
<p align="center">
  <img src="assets/screenshots/splash_screen.jpeg" width="22%" />
  <img src="assets/screenshots/login.jpeg" width="22%" />
  <img src="assets/screenshots/sign_up.jpeg" width="22%" />
  <img src="assets/screenshots/forgot_password.jpeg" width="22%" />
  <img src="assets/screenshots/home.jpeg" width="22%" />
  <img src="assets/screenshots/diet_screen.jpeg" width="22%" />
  <img src="assets/screenshots/diet_1.jpeg" width="22%" />
  <img src="assets/screenshots/analytics.jpeg" width="22%" />
  <img src="assets/screenshots/profile.jpeg" width="22%" />
    <img src="assets/screenshots/setting_screen.jpeg" width="22%" />
</p>
![setting_screen.jpeg](../../OneDrive/Desktop/setting_screen.jpeg)
![splash_screen.jpeg](../../OneDrive/Desktop/splash_screen.jpeg)
![login.jpeg](../../OneDrive/Desktop/login.jpeg)
![forgot_password.jpeg](../../OneDrive/Desktop/forgot_password.jpeg)
![sign_up.jpeg](../../OneDrive/Desktop/sign_up.jpeg)
![home.jpeg](../../OneDrive/Desktop/home.jpeg)
![diet_screen.jpeg](../../OneDrive/Desktop/diet_screen.jpeg)
![diet_1.jpeg](../../OneDrive/Desktop/diet_1.jpeg)
![analytics.jpeg](../../OneDrive/Desktop/analytics.jpeg)
![profile.jpeg](../../OneDrive/Desktop/profile.jpeg)

## 🛠 Tech Stack
* **Framework:** Flutter
* **State Management:** Riverpod
* **Local Database:** Isar DB (NoSQL)
* **Backend & Auth:** Firebase Authentication & Cloud Firestore
* **Notifications:** Awesome Notifications
* **Routing:** Go Router

## 💡 Architecture Highlights
* **Single Source of Truth:** The app uses Isar DB as the primary data source to ensure zero latency, with Firestore acting as a secondary backup mechanism.
* **Reactive UI:** Leveraged Riverpod heavily for theme toggling, live sync progress indicators, and real-time UI updates across the application.

## 👨‍💻 Developer
 **Tayyab Khan**.