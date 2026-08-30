# ParkinToday — Flutter App

A complete smart parking app built with a professional design system, focusing exclusively on parking booking, management, and history.

---

## ✨ Features

### Auth
- **Existing users** → phone number only, **no OTP** (instant login)
- **New users** → OTP verification (demo code: `123456`)
- Smooth tab switcher between Login / Register

### Splash Screen
- Extended logo animation: **2.0 seconds** (original 1.5s + 0.5s extra)
- Total splash duration: **3.5 seconds**
- Dark gradient background with animated loading dots

### Dashboard
- Professional layout with Inter typography
- Greeting with time-of-day detection
- Service cards: Find Parking, Offers & Deals
- Quick actions: Parking History, Wallet, Refer & Earn, Rewards
- Active vehicle display with default vehicle
- Promo banner
- Recent activity list

### Find Parking
- Interactive map view using OpenStreetMap (FlutterMap)
- Filter by: All / Available / Covered / Open
- Spot cards with availability badges
- **Booking sheet** → auto-fills vehicle details
- **Booking confirmation page** with slot number, duration, total, booking ID

### Offers & Deals
- Coupons tab: copy promo codes with animation
- Deals tab: bundle packages with discounts
- Rewards tab: tier progress (Bronze → Platinum)

### Parking History
- Stats: trips, total spent, hours parked
- Expandable session cards with receipt download
- Filter chips

### Notifications
- Swipe to dismiss
- Mark all as read
- Unread dot indicators

### Profile
- **Vehicles section: Cars and SUVs only**
- + button to add new vehicles via bottom sheet
- Set default vehicle (auto-used in booking)
- Menu with all feature links

---

## 🏗 Project Structure

```
lib/
├── main.dart
├── theme/
│   └── app_theme.dart          # Inter/Space Mono, color palette, custom styling
├── models/
│   ├── app_state.dart          # AppState provider, Vehicle, UserProfile
│   └── parking_models.dart     # ParkingSpot, mock data
└── screens/
    ├── splash_screen.dart
    ├── auth_screen.dart         # Login (no OTP) / Register (OTP)
    ├── profile_setup_screen.dart # New user onboarding + AddVehicleSheet
    ├── main_shell.dart          # Bottom nav shell
    ├── dashboard_screen.dart
    ├── find_parking_screen.dart  # With booking confirmation
    ├── offers_screen.dart
    ├── parking_history_screen.dart
    ├── notifications_screen.dart
    └── profile_screen.dart
```

---

## 🚀 Setup

### Prerequisites
- Flutter SDK ≥ 3.1.0
- Dart ≥ 3.1.0
- Android Studio or VS Code with Flutter plugin

### Steps

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on device/emulator
flutter run
```

---

## 🎨 Design System

| Token | Value |
|-------|-------|
| Font | Inter & Space Mono (Google Fonts) |
| Accent | `#25D9E6` (cyan) |
| Dark BG | `#0F1720` (navy) |
| Card | `#FFFFFF` |
| App BG | `#F6FAFB` |
| Text 1 | `#16232E` |
| Text 2 | `#64748B` |
| Green | `#16C47F` |
| Red | `#E53935` |

---

## 🔑 Demo Credentials

| Phone | Type | Login |
|-------|------|-------|
| `9876543210` | Existing user | Direct (no OTP) |
| `9123456789` | Existing user | Direct (no OTP) |
| `6379474664` | Existing user | Direct (no OTP) |
| Any other number | New user | OTP: `123456` |

---

## 📦 Dependencies

```yaml
google_fonts: ^6.1.0        # Typography
provider: ^6.1.1            # State management
pinput: ^5.0.0              # OTP input boxes
uuid: ^4.2.2                # Vehicle IDs
shimmer: ^3.0.0             # Loading skeletons
animations: ^2.0.11         # Page transitions
intl: ^0.19.0               # Date formatting
flutter_map: ^6.1.0         # OpenStreetMap support
```
