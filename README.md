# Sutradhaar — Offline Calendar & Indian Panchang App

**Version:** 2.4.0+8  
**Platform:** Flutter (Mobile-first)  
**Developer:** Aman Yadav — Mainpuri, Uttar Pradesh, India  
**Coding since:** 2020 (7th class)

---

## About the Developer

Sutradhaar is built by **Aman Yadav**, a student developer from **Mainpuri, Uttar Pradesh**. Aman started his coding journey in **2020, while in 7th class**, and has since grown Sutradhaar into a full-featured offline-first Flutter application combining an Indian Panchang calendar with a suite of productivity, security, and utility tools.

Built with passion, late nights, and a commitment to making useful tools accessible — Sutradhaar reflects Aman's vision of a self-reliant, offline-capable app for everyday Indian users.

---

## Overview

Sutradhaar is a mobile-first Flutter application that blends a traditional Indian Panchang calendar with a comprehensive toolkit for daily life. Designed to work offline-first with Firebase sync, secure local storage, and biometric protection, it is a one-stop app for calendar, finance, health, security, study, and utility needs.

---

## Key Features

| Category | Features |
|----------|----------|
| **Calendar & Panchang** | Indian Panchang, Tithi, Nakshatra, Rahu Kaal, sunrise/sunset, festival dates |
| **Finance** | Apna Khata (expense tracker), Money Counter, Pocket Calc, Warranty Vault, Mandi prices |
| **Security** | App lock, 4-digit PIN, biometric auth (fingerprint/face), section guards, intruder alerts, stealth mode, Password Vault, Hidden Vault, Doc Vault |
| **Productivity** | Notes, Habit tracker, Study tracker, Timer/Stopwatch, Date calculator, QR Suite, Flashlight |
| **AI & Support** | Copilot AI assistant, Tawk support chat, Membership tiers |
| **Sync & Updates** | Firebase sync, OneSignal push notifications, APK auto-update downloader, remote maintenance gate |
| **Auth** | Firebase Auth, Google Sign-In, GitHub, Apple, 2FA, biometric sign-in, session management |

---

## Tech Stack

- **Framework:** Flutter (Dart SDK ≥3.3.0)
- **State:** ChangeNotifier / singletons with Hive local DB
- **Backend:** Firebase (Auth, Firestore, Cloud Functions, Crashlytics)
- **Notifications:** OneSignal
- **Security:** flutter_secure_storage, local_auth, crypto (SHA-256 PIN hashing)
- **Media:** audioplayers, flutter_tts, camera, image_picker, webview_flutter
- **Storage:** Hive, shared_preferences, path_provider, file_picker
- **Other:** lucide_icons_flutter, intl, http, wakelock_plus, share_plus, timezone, device_info_plus, package_info_plus, google_sign_in

---

## 📱 App Features in Detail

### 1. Calendar & Indian Panchang
- **Daily Panchang:** View Tithi (lunar day), Paksha (waxing/waning phase), Nakshatra (constellation), Yoga, Karana for any date
- **Rahu Kaal & Yamaganda:** Auspicious and inauspicious time periods for planning daily activities
- **Sunrise & Sunset:** Accurate daily sunrise and sunset timings
- **Festival Calendar:** Indian festivals and vrat dates throughout the year
- **Date Navigation:** Browse past and future dates with month/year picker
- **Offline Panchang Data:** Works without internet using locally computed astronomical data

### 2. Finance & Money Tools
- **Apna Khata (Expense Tracker):** Record daily income and expenses, categorize transactions, view spending history
- **Money Counter:** Count cash by denomination, calculate total amount instantly
- **Pocket Calc:** Quick calculator for everyday calculations
- **Warranty Vault:** Store product warranties with expiry dates, get alerts before warranty expires
- **Mandi Prices:** Check commodity/market prices for farmers and traders

### 3. Security & Privacy
- **App Lock:** Lock the entire app with PIN or biometric authentication
- **4-Digit PIN:** Secure passcode with SHA-256 hashing stored in encrypted secure storage
- **Biometric Authentication:** Fingerprint and Face ID unlock support
- **Section Guards:** Individually lock specific tools/modules (Calculator, Vault, Notes, etc.)
- **Intruder Alert:** Capture intruder selfie after 3 failed PIN attempts
- **Auto-Lock:** Automatic app lock after configurable idle time
- **Stealth Mode:** Blur screen in recent apps, mask notifications, hide app content
- **Password Vault:** Store and manage website/app passwords securely
- **Hidden Vault:** Hide private files, photos, and documents from gallery
- **Doc Vault:** Store important documents with OCR text extraction
- **Screen Privacy:** FLAG_SECURE to prevent screenshots while app is locked

### 4. Productivity Tools
- **Notes:** Create, edit, and organize personal notes with pinned important notes
- **Habit Tracker:** Build daily habits, track streaks, view weekly progress calendar
- **Study Tracker:** Plan study schedule, track syllabus completion, mock test scores, focus timer
- **Timer & Stopwatch:** Countdown timer, lap stopwatch, background notifications for running timers
- **Date Calculator:** Calculate date differences, age, add/subtract days from a date
- **QR Suite:** Scan QR codes and generate QR codes for text/URLs
- **Flashlight:** Bright screen flashlight tool with toggle
- **Magic Search:** Global search across all tools and notes from the dashboard

### 5. AI & Support
- **Copilot AI Assistant:** AI-powered chat assistant for help and queries
- **Tawk Support Chat:** Live customer support chat integrated in the app
- **Membership Tiers:** Standard and premium membership levels with feature access

### 6. Authentication & Account
- **Sutradhaar ID:** Custom login, register, and profile system
- **Firebase Auth:** Email/password authentication
- **Social Sign-In:** Google, GitHub, and Apple OAuth login
- **Two-Factor Authentication (2FA):** OTP-based verification for extra security
- **Biometric Sign-In:** Login using fingerprint or face recognition
- **Session Management:** Auto check-in streak, remember me, secure session tokens
- **Profile Management:** Edit name, email, phone, location, bio, avatar

### 7. Sync & Updates
- **Firebase Sync:** Cloud sync for notes, vaults, and settings across devices
- **OneSignal Push Notifications:** Real-time notifications for alerts, reminders, and updates
- **APK Auto-Update Downloader:** Automatic update checks and APK download on app resume
- **Remote Maintenance Gate:** Remote app maintenance mode controlled from server
- **Global Sync Engine:** Background synchronization engine for offline-first data

### 8. Dashboard
- **Tool Grid:** One-tap access to all installed tools and modules
- **Timeline Strip:** Recent activity timeline across the app
- **Pinned Notes Section:** Quick access to important pinned notes
- **Hero Command Dock:** Frequently used actions docked for quick launch
- **Dashboard Header:** Current date, greeting, and user info display

### 9. Splash & Onboarding
- **3D Splash Screen:** Animated splash screen on app launch
- **Welcome Transition:** Smooth onboarding with welcome animation after login/signup
- **Theme Toggle:** Light and dark mode support across the entire app

---

## 🛡️ Proprietary Software — Not Open Source

Sutradhaar is **proprietary software** owned exclusively by **Aman Yadav**, Mainpuri, Uttar Pradesh, India.

**You are NOT permitted to:**
- Copy, clone, fork, or duplicate this repository or any part of its source code
- Modify, edit, or create derivative works from this codebase
- Distribute, sell, or sublicense the app or its source code
- Use any part of this code in your own projects

All rights reserved. Unauthorized copying, editing, or redistribution is strictly prohibited.

---

## 📄 License & Copyright

Sutradhaar is **proprietary and closed-source**. All rights are reserved by **Aman Yadav**, Mainpuri, Uttar Pradesh, India.

© 2020–2026 Aman Yadav. All rights reserved.

No part of this application — including source code, assets, designs, documentation, or related materials — may be copied, reproduced, modified, edited, distributed, or used without express written permission from the owner.

---

## 📞 Contact

**Developer:** Aman Yadav  
**Location:** Mainpuri, Uttar Pradesh, India  
**Coding since:** 2020 (7th class)  
**Project:** Sutradhaar — Offline Calendar & Indian Panchang App

Built with ❤️ in Mainpuri, U.P.
