# 💧 Kigali Water Tracker

**Theme:** Build Things People Need  
**Project Type:** Community Infrastructure Monitoring

### 🚀 The Problem
Kigali's water infrastructure often suffers from unverified outage reports, leading to slow response times and citizen frustration.

### 🧠 The Solution: Consensus Engine
This app doesn't just track data; it verifies it. We implemented a **Double-Consensus Protocol**:
* **Verification:** An area only turns **RED** once 2 unique users at that location report a dry tap.
* **Restoration:** The status only returns to **BLUE** when 2 unique users confirm the water is back.

### 🛠️ Technical Stack
* **Flutter & Dart**: For a cross-platform mobile experience.
* **Firebase Firestore**: Real-time cloud database for instant community updates.
* **Geolocator**: High-accuracy GPS verification to prevent "fake" reports.
* **NDK 27 & Gradle 8.9**: Hardened for modern Android performance.

### 👥 Demo Users
To test the consensus logic, use the in-app menu to switch between:
* User A, User B, User C, and User D.

### How to run
-The project uses phone as an emulator
-Enable usb debugging in developer option and the usb setting has be on transferring files
-Then use ""flutter run"" which indirectly download the app in your phone but you have to enable and allow location access to use the app features or it won't work

### Constraint
-The project uses longtitude and latitiude to determine location
