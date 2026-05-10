# 🌍 Carbon Footprint Personal Assistant Estimator

A Flutter mobile app that tracks your environmental impact and provides personalized recommendations.

## Screens

| Screen | Description |
|--------|-------------|
| **Onboarding** | Name entry + household member counter (Step 1 of 3) |
| **Auth** | Google / Email sign-up (Step 2 of 3) |
| **Email Signup** | Email + password account creation |
| **Daily Log** | Transportation, Diet, Daily Habits, Single-Use Plastic, Plastic-Free Goals |
| **Dashboard** | Carbon footprint card, Plastic usage card, Carbon breakdown, AI recommendations |
| **Extra Inputs** | Monthly home energy (electricity + gas) + Flight tracker |
| **Progress** | Stats cards, Emissions chart, Achievements |
| **Side Drawer** | Navigation between all screens |

## Setup

### Prerequisites
- Flutter SDK ≥ 3.10.0
- Dart SDK ≥ 3.0.0

### Install & Run

```bash
# 1. Navigate into the project
cd carbon_tracker

# 2. Get dependencies
flutter pub get

# 3. Run on connected device / emulator
flutter run

# 4. Build APK (Android)
flutter build apk --release

# 5. Build for iOS
flutter build ios --release
```

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── theme/
│   └── app_theme.dart           # Colors, ThemeData
├── models/
│   ├── models.dart              # DailyLog, EnergyData, FlightData, Achievement
│   └── app_state.dart           # ChangeNotifier state management
└── screens/
    ├── onboarding_screen.dart   # Step 1: Name + Household
    ├── auth_screen.dart         # Step 2: Google / Email auth
    ├── main_shell.dart          # Nav drawer shell
    ├── daily_log_screen.dart    # Daily activity logging
    ├── dashboard_screen.dart    # Overview + AI recommendations
    ├── extra_input_screen.dart  # Energy + Flights
    └── progress_screen.dart     # Progress + Achievements
```

## Carbon Calculation Logic

| Activity | Emission Factor |
|----------|----------------|
| Car | 0.21 kg CO₂/km |
| Bus | 0.089 kg CO₂/km |
| Train | 0.041 kg CO₂/km |
| Bike / Walk | 0 kg CO₂/km |
| Plant-based meal | 1.5 kg CO₂ |
| Veg/Poultry meal | 2.5 kg CO₂ |
| Meat-heavy meal | 4.0 kg CO₂ |
| Electricity | 0.233 kg CO₂/kWh |
| Gas | 0.203 kg CO₂/kWh |
| Flight | ~90 kg CO₂/hour (×2 for round-trip) |

## Dependencies

- `provider` — State management
- `fl_chart` — Emissions chart
- `shared_preferences` — Local persistence
- `intl` — Date formatting
- `google_fonts` — Typography
- `uuid` — Unique IDs
