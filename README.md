# 📈 Trading Journal — Flutter App

A professional Android trading journal built with **Flutter + Material Design 3**,
featuring local storage (Hive), auto-calculated P/L & Risk:Reward, dashboards,
calendar heatmap, charts, and CSV/JSON backup.

---

## ✨ Features

- **Material 3** UI with full **Dark / Light / System** theme support
- **Local database** via Hive (fast, offline, no backend needed)
- Add / Edit / Delete trades with:
  - Date, Symbol, Buy/Sell, Entry, Exit, Stop Loss, Target, Quantity, Brokerage
  - **Auto-calculated** Profit/Loss and Risk:Reward
  - Strategy, Timeframe, Emotion tags
  - Notes + Screenshot attachment (image picker)
- **Dashboard**
  - Total Trades, Win Rate, Total P/L, Average RR stat cards
  - Equity curve line chart
  - Win/Loss pie chart
  - Calendar heatmap (green/red days), tap a day to view trades
- **Reports**
  - Monthly P/L report with bar chart
  - Weekly P/L report with bar chart
- **Settings**
  - Theme switcher
  - Backup & Restore (JSON, shareable)
  - Export CSV / Import CSV

---

## 📂 Project Structure

```
trading_journal/
├── android/                     # Android platform config (manifest, permissions)
├── assets/images/                # App assets
├── lib/
│   ├── core/
│   │   ├── theme/app_theme.dart          # Material 3 light/dark theme
│   │   └── utils/
│   │       ├── csv_helper.dart           # CSV export/import
│   │       └── backup_helper.dart        # JSON backup/restore
│   ├── models/
│   │   ├── trade.dart                    # Trade Hive model + auto-calc fields
│   │   └── trade.g.dart                  # Hive TypeAdapter
│   ├── providers/
│   │   ├── theme_provider.dart           # Theme state (persisted in Hive)
│   │   └── trade_provider.dart           # CRUD + dashboard/report stats
│   ├── screens/
│   │   ├── main_screen.dart              # Bottom navigation shell
│   │   ├── dashboard/
│   │   │   ├── dashboard_screen.dart
│   │   │   └── widgets/                  # stat_card, pl_chart, win_loss_chart, pl_calendar
│   │   ├── trades/
│   │   │   ├── trade_list_screen.dart
│   │   │   ├── add_edit_trade_screen.dart
│   │   │   └── trade_detail_screen.dart
│   │   ├── reports/reports_screen.dart   # Monthly / Weekly tabs
│   │   └── settings/settings_screen.dart
│   ├── widgets/trade_card.dart
│   └── main.dart                          # Hive init + app entry point
├── pubspec.yaml
└── analysis_options.yaml
```

---

## 🚀 Setup Instructions

### 1. Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.22+ installed and on your `PATH`
- Android Studio (for the Android SDK/emulator) or a physical Android device
- Run `flutter doctor` and resolve any issues

### 2. Get the project running

Since platform folders (`android/`, build gradle files, etc.) are best generated
by your local Flutter SDK version, run this **once** inside the project root
(this will NOT overwrite `lib/`, `pubspec.yaml`, or the `AndroidManifest.xml`
already included here — it only fills in what's missing):

```bash
cd trading_journal
flutter create .
```

Then install dependencies:

```bash
flutter pub get
```

### 3. (Optional) Regenerate Hive adapters

The Hive `TypeAdapter` (`lib/models/trade.g.dart`) is already hand-written and
ready to use. If you modify `lib/models/trade.dart` (add/remove fields), regenerate it with:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Run the app

```bash
flutter run
```

### 5. Build a release APK

```bash
flutter build apk --release
```

The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

---

## 🔑 Permissions

The app requests storage/media permissions (via `AndroidManifest.xml`, already
configured) to:
- Attach trade screenshots (`image_picker`)
- Export/import CSV and JSON backups (`file_picker`, `share_plus`)

On Android 13+, only the scoped `READ_MEDIA_IMAGES` permission is used — no
broad storage access is required.

---

## 🧱 Architecture Notes

- **State management:** `provider` (`ChangeNotifier`) — simple and predictable for this app's scope.
- **Persistence:** `Hive` for trades (binary, fast) + a settings box for theme preference.
- **Auto-calculated fields:** `profitLoss` and `riskReward` are **computed getters** on
  the `Trade` model (not stored), so they're always accurate and never go stale.
- **Backup format:** JSON (full fidelity, includes all fields) — recommended for
  restoring on a new device.
- **CSV format:** flat, spreadsheet-friendly — recommended for importing into
  Excel/Google Sheets, or bulk-importing trades from a broker export you've mapped
  to the same headers.

---

## 🛠️ Customization Ideas

- Add multi-currency support (currently uses ₹ symbol — change in `dashboard_screen.dart` / `trade_card.dart`)
- Add cloud sync (Firebase) as an alternative to local-only Hive storage
- Add strategy/emotion analytics charts (breakdown data is already exposed via
  `TradeProvider.strategyBreakdown` / `emotionBreakdown`)
- Add biometric lock screen for privacy

---

## 📄 License

This generated project is provided as-is for you to use and modify freely.
