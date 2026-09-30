# Smart Access System - IoT Access Control App

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/firebase-ffca28?style=for-the-badge&logo=firebase&logoColor=black)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)

The **Smart Access System** is a professional IoT-based smart door access control application that bridges physical hardware with a mobile interface via Firebase. This repository contains the Flutter mobile application that controls and monitors the access system.

## 📱 Project Overview

The Smart Access system connects a Flutter mobile application, Firebase Realtime Database, and a physical STM32 microcontroller (equipped with a Fingerprint sensor, keypad, relay, and SIM800L GPRS module). 

The mobile application provides two strictly separated experiences:
* **Admin Dashboard:** Complete management, user creation, device monitoring, and access log viewing.
* **Normal User Profile:** Personal access history and status.

## 🏗️ System Architecture

`Flutter App` → `Firebase Auth` → `Firebase Realtime Database` ↔ `SIM800L / GPRS` ↔ `STM32` ↔ `Fingerprint / Lock / Relay`

Firebase acts as the central real-time bridge between the mobile application and the physical access device.

## ✨ Key Features

### 🛡️ Admin Side
* **Real-time Dashboard:** Monitor device status (Online/Offline), total users, active users, inactive users, and total access statistics dynamically from Firebase.
* **User Management:** Add, edit, activate, or deactivate physical access users. Deactivating a user immediately blocks their fingerprint access without deleting their historical logs.
* **Fingerprint Enrollment:** Create users and assign Finger IDs. The app pushes enrollment requests to the hardware which physically handles the scanning and securely stores the template locally.
* **Live Access Logs:** Monitor every IN/OUT event in real-time, including User ID, method (Fingerprint/PIN), status (Granted/Denied), timestamp, and device location.
* **Device Monitoring:** View real-time hardware heartbeat and connection status via the SIM800L module.

### 👤 Normal User Side
* **Simple Dashboard:** Users can see their own daily access count, last access time, and the status of the door.
* **My Activity:** Normal users can only view their own personal access history, preventing them from seeing admin logs.

## 🔒 Security & Identity Design
* **Google Authentication:** Secure login using Firebase Google Auth.
* **Role-based Access:** Admins and Users are separated based on Firebase role definitions.
* **Identity Separation:** The App Identity (Google UID) is entirely separated from the Physical Access Identity (Numeric Fingerprint ID).
* **Hardware Autonomy:** The physical fingerprint template remains securely locked inside the hardware sensor and is never uploaded to Firebase.

## 🚀 Getting Started

### Prerequisites
* Flutter SDK (Latest Version)
* Dart SDK
* Firebase Project Configuration (`google-services.json` for Android)

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/thisal-wtc/iot-app-SMART-ACCESS-.git
   ```
2. Navigate to the project directory:
   ```bash
   cd iot-app-SMART-ACCESS-
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the application:
   ```bash
   flutter run
   ```

## 🧪 Demo / Testing Mode
The application includes a strict Demo/Test mode located under the `Device` tab (Admin only) to simulate hardware JSON payloads arriving at the Firebase Realtime Database. This allows for end-to-end software testing before the physical STM32 / SIM800L module is connected.

---
*Built for modern IoT Access Control Solutions.*
