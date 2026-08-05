# NutriTrack 🥗📱

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)
[![Supabase](https://img.shields.io/badge/Supabase-Database%20%26%20Auth-3ECF8E?logo=supabase)](https://supabase.com)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**NutriTrack** is a modern, cross-platform mobile nutrition tracking and health management application built with **Flutter** and **Supabase**. It provides scientific macro calculations, meal logging, hydration tracking, body weight analytics, and a comprehensive admin panel.

---

## 🌟 Key Features

### 👤 Authentication & User Roles
- **Secure Authentication:** User signup, login, and session persistence managed via Supabase Auth.
- **Role-Based Access Control:** Separate navigation and features for regular users and administrative users.

### 📐 Scientific Nutrition Engine
- **BMI Calculation:** Body Mass Index evaluation following WHO standards with visual status indicators.
- **BMR Engine:** Basal Metabolic Rate estimation using the **Mifflin-St Jeor** equation.
- **TDEE & Calorie Target:** Total Daily Energy Expenditure calculated across multiple activity tiers (Sedentary, Light, Moderate, Very Active, Athlete) with goal-based calorie adjustments (Fat Loss, Muscle Gain, Maintenance).
- **Evidence-Based Macro Recommendations:** Precision calculations for daily Protein (g/kg), Carbs, Healthy Fats, Dietary Fiber, and Water intake.
- **Meal Quality Score (0–100):** Automated score rating meals based on protein density, fiber content, and sugar percentages.

### 📊 Dashboard & Daily Tracking
- **Interactive Macro Visualizations:** Visual breakdown of target vs. consumed Calories, Protein, Carbs, and Fats powered by `fl_chart`.
- **Water Hydration Tracker:** Quick-log water consumption against custom daily hydration goals.
- **Goal Compliance Score:** Real-time tracking of goal adherence percentages.

### 🍽️ Meal Builder & Food Logging
- **Multi-Meal Support:** Log food items across Breakfast, Lunch, Dinner, and Snacks.
- **Food Library Search:** Query database food items with real-time nutrient calculations per serving size.

### 📈 Weight & Body Progress Analytics
- **Weight Progress Log:** Historical weight entries visualized over time with interactive trend lines.

### 🛠️ Admin Dashboard Panel
- **Analytics Overview:** Real-time platform metrics (Total Users, Active Meals Logged, Food Database items count).
- **Food Database Management:** Add, edit, and organize nutritional entries in the master food database.
- **User Directory:** View and manage registered platform users.

---

## 🛠️ Tech Stack & Libraries

| Technology | Purpose |
| :--- | :--- |
| **[Flutter](https://flutter.dev)** | Cross-platform mobile framework (Android & iOS) |
| **[Dart](https://dart.dev)** | Core programming language (SDK `^3.10.8`) |
| **[Supabase](https://supabase.com)** | Backend-as-a-Service (PostgreSQL database, Row-Level Security, Auth) |
| **[Provider](https://pub.dev/packages/provider)** | Reactive State Management architecture |
| **[fl_chart](https://pub.dev/packages/fl_chart)** | Interactive charts for weight tracking and nutrition progress |
| **[google_fonts](https://pub.dev/packages/google_fonts)** | Typography system (Inter font styling) |
| **[shimmer](https://pub.dev/packages/shimmer)** | Skeleton loading UI feedback animations |
| **[intl](https://pub.dev/packages/intl)** | Date/Time formatting and internationalization helper |
| **[flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons)** | App icon generation and device branding |

---

## 📁 Project Structure

```
lib/
├── config/             # Theme tokens, colors, Supabase credentials
├── models/             # Data models (Food, Meal, UserProfile, WeightLog)
├── providers/          # State management (AuthProvider, DashboardProvider, AdminProvider)
├── screens/
│   ├── admin/          # Admin panel & food management screens
│   ├── auth/           # Login & Registration screens
│   ├── home/           # Main dashboard & summary view
│   ├── meals/          # Meal builder & food logger
│   ├── profile/        # User profile & target setup
│   └── tracking/       # Water & macro tracking screens
└── services/           # Services (AuthService, DatabaseService, NutritionCalculator)
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.10.8 or later)
- Android Studio / VS Code with Flutter extensions
- A [Supabase](https://supabase.com) project instance

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Thilina-Samarasinghe/NutriTrack-APK.git
   cd NutriTrack-APK
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Supabase:**
   - Run `supabase_setup.sql` in your Supabase SQL Editor to generate required tables (`profiles`, `foods`, `meals`, `weight_logs`) and setup RLS policies.
   - Update `lib/config/supabase_config.dart` with your Supabase URL and Anon Key:
     ```dart
     class SupabaseConfig {
       static const String supabaseUrl = 'YOUR_SUPABASE_URL';
       static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
     }
     ```

4. **Run the Application:**
   ```bash
   flutter run
   ```

---

## 📜 Database Setup
Refer to `supabase_setup.sql`, `fix_profiles_rls.sql`, and `fix_recursive_policy.sql` included in the repository for database tables, functions, and security policies.

---

## 📄 License
This project is licensed under the MIT License.
