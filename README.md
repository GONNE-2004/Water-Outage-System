# Water Outage Community Tracker

A simple community-powered system for detecting water outages using real-time location reports from nearby users.

Built as a **hackathon prototype** to demonstrate how crowdsourced reporting can help identify water service interruptions quickly.

________________________________________________________________________________________________________________________

## Problem

Unexpected water outages are common in many communities. Residents often cannot tell whether:

* the issue is only in their home
* the entire neighborhood is affected
* water service has already been restored nearby

Utilities also lack fast, localized feedback from citizens experiencing outages.

________________________________________________________________________________________________________________________

## Solution

Water Outage Community Tracker allows users to report water outages directly from their device.
The app collects location-based reports and uses community verification to confirm whether a water outage is occurring.

________________________________________________________________________________________________________________________

## How It Works

1. The app retrieves the user's **location (latitude and longitude)**.
2. A user presses **"Report Dry Tap"** if there is no water.
3. The report is saved to **Firebase Firestore**.
4. When **two nearby users report no water**, the system confirms an outage.
5. The interface changes to **red** to indicate a confirmed outage.
6. When water returns, users press **"Water Is Back"**.
7. When **two users confirm restoration**, the system resets and the interface returns to **normal**.

________________________________________________________________________________________________________________________

## Features

* Location-based water outage reporting
* Community verification system
* Real-time updates using Firebase
* Simple visual indicators for outage status
* Cross-platform Flutter application

________________________________________________________________________________________________________________________

## Technology Stack

* **Flutter**
* **Firebase Firestore**
* **Geolocation services**
* **OpenStreetMap / Flutter Map**

________________________________________________________________________________________________________________________

## Verification Logic

2 users report NO WATER → outage confirmed
2 users report WATER BACK → water restored

________________________________________________________________________________________________________________________

## Running the Project

Install dependencies:

flutter pub get

Run in browser:

flutter run -d chrome

________________________________________________________________________________________________________________________

## Project Status

This is a **hackathon prototype** intended to demonstrate the concept of community-based infrastructure monitoring.

________________________________________________________________________________________________________________________

## Future Improvements

* user authentication
* spam protection
* smarter location clustering
* outage heatmaps
* dashboards for water utilities
