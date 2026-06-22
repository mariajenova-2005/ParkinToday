# ParkinToday - Smart Parking & EV Charging App

A premium, state-of-the-art mobile application built with **React Native (Expo)** to help users locate nearby parking spots and EV charging stations, reserve slots, and track bookings seamlessly.

---

## 📱 Features & Interactive Flow

### 1. Animated Splash Screen (`App.js`)
* Interactive vector map-pin drop animation.
* Real-time vector-based fingerprint drawing animation of the app logo icon using customized stroke-dashoffset transitions.

### 2. Onboarding & Registration (`AuthScreen.js`)
* Double-tab switch UI between **Log in** and **Register**.
* Secure, auto-focusing 6-digit OTP entry module.
* Demo verification passcode set to `123456`.

### 3. Vehicle Profile Registration (`ProfileDetailsScreen.js` & `ReviewDetailsScreen.js`)
* Enter profile details: Name, license plate number (auto-uppercased), vehicle type (Car/Bike/SUV/Other), and model.
* Uses `expo-image-picker` to request camera/photo library access for uploading an RC book proof.
* Comprehensive review card enabling details confirmation or instant editing before accessing the dashboard.

### 4. Interactive Maps (`FindParkingScreen.js` & `EVChargingScreen.js`)
* Request location permission via `expo-location` and fetch real-time coordinates.
* Interactive `MapView` markers indicating nearby spots relative to the location.
* Bottom list carousel slider showing type tags (e.g. Covered, Open, Fast DC Charging), distance, connectors availability, and pricing.
* Tap indicators that slide up detailed cards for immediate slot bookings.

### 5. Unified Search Engine (`SearchScreen.js`)
* Search overlay activated from the header search button or direct map search bars.
* Categories filtering (e.g. Malls, Metro Stations, Airports) and search toggle (**Parking Spots** vs. **EV Charging**).
* Auto-filters suggestion lists as you type.
* Tapping a destination centers the maps and populates indicators dynamically around the searched coordinates.

### 6. Notifications Tray (`NotificationsScreen.js`)
* Custom alert panel indicating unread messages (Parking confirmations, EV charge completions, Wallet credits, Promos).
* Tapping an unread card marks it as read and clears notifications. Once clean, the header red alert badge disappears.
* Individual dismiss buttons to remove notifications.

### 7. Rapido-Style Profile Tab (`ParkinDashboard.js`)
* Custom Profile layout with custom user cards, avatar badge, average ratings view, detailed menu items, and list partners advertisements.

---

## 🛠️ Tech Stack & Dependencies

* **Framework**: React Native (Expo SDK ~54)
* **Maps**: `react-native-maps`
* **Sensor / Geolocation**: `expo-location`
* **Media / Camera Picker**: `expo-image-picker`
* **Styling**: Vanilla React Native StyleSheet for pixel-perfect HSL colors, elevations, and layout alignments.
* **Vector Graphics**: `react-native-svg` for all custom icons and splash shapes.

---

## 🚀 How to Run the Project

### 1. Install Dependencies
Open your terminal inside the project directory and run:
```bash
npm install
```

### 2. Start the Expo Server
Launch the Expo development server:
```bash
npx expo start
```
* **Clear Cache (Recommended on initial start)**:
  ```bash
  npx expo start -c
  ```

### 3. Open on Devices
* **Android Emulator**: Press `a` in the terminal log output.
* **iOS Simulator**: Press `i` in the terminal log output.
* **Physical Device**: Download **Expo Go** from the iOS App Store or Google Play Store, and scan the QR code printed in the terminal.

---

## 🧭 Future Roadmap / Additions Needed

1. **React Navigation Stack**: Migrate stage conditional state routing in `App.js` to React Navigation (`@react-navigation/native`) for clean stack history and parameter passing.
2. **Real-World SMS OTP Verification**: Link Twilio, AWS SNS, or Firebase Auth to replace the demo code `123456`.
3. **Backend Server Integration**: Hook up a REST/GraphQL API to save user coordinates, vehicle profiles, and booking histories to a database (Node.js/Python backend).
4. **Payment Gateway**: Connect Stripe, Razorpay, or standard UPI gateways to handle reservation booking fees.
5. **Image Server Storage**: Upload RC book images to AWS S3/Cloudinary instead of keeping them as local cache paths.