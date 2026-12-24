# Flutter Direct-Build Design & Engineering Specification (`design.md`)

**Core Directive:** Build complete, production-grade Flutter (Dart) applications directly from scratch with a modern **React + Tailwind CSS / shadcn/ui** aesthetic and engineering rigor. 

**STRICTLY FORBIDDEN:**
1. **Zero Material/Native Visuals:** NEVER use default Material Design widgets (`Card`, `AlertDialog`, `SimpleDialog`, `BottomSheet`, `ElevatedButton`, `TextButton`, `FilledButton`, `OutlinedButton`, `ListTile`, `AppBar`, `showDatePicker`, `showTimePicker`) or `Theme.of(context)` lookups.
2. **Zero Stubs or Placeholders:** Never use `TODO`s, `...`, mock logic, or placeholder widgets. Every feature, picker, timer, animation, sound, and haptic interaction must be 100% implemented and compilable.

---

## 1. Fundamental Philosophy (The "Anti-Material" Rule)

AI agents naturally default to Material Design 3 in Flutter, resulting in heavy drop shadows, thick rounded corners, ripple effects, and dated OS-native pickers/dialogs.

**Treat Flutter like a DOM/Canvas engine (React + Tailwind):**
* **Primitives Over Pre-builts:** Build all UI using `Container`, `DecoratedBox`, `Row`, `Column`, `Stack`, `Padding`, `GestureDetector`, `MouseRegion`, and `CustomPaint`.
* **Borders Over Shadows:** Use crisp `1px` (`width: 1.0`) hairline borders for visual hierarchy and surface separation instead of Material `elevation` shadows.
* **Explicit Tokens Over Context Theme:** Never call `Theme.of(context).colorScheme` or `Theme.of(context).textTheme`. Bind every text label, number, icon, border, badge, input, and surface directly to active light/dark `AppColors` and `AppText` tokens.
* **Zero Material Ripples:** Configure `MaterialApp` with `useMaterial3: false`, `splashFactory: NoSplash.splashFactory`, and custom hover/press scale/color transitions.

---

## 2. Active Light/Dark Color Tokens (`AppColors`)

Inspired by Tailwind CSS Slate/Zinc palettes. Never hardcode static colors in widgets; always reference active theme tokens so Light and Dark modes work seamlessly.

```dart
class AppPalette {
  final Color background;
  final Color surfaceSubtle;
  final Color surfaceCard;
  final Color surfaceHover;
  final Color surfaceActive;
  final Color border;
  final Color borderSubtle;
  final Color borderFocus;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textInverse;
  final Color primary;
  final Color primaryHover;
  final Color accent;
  final Color onAccent;
  final Color successBg;
  final Color successText;
  final Color successBorder;
  final Color errorBg;
  final Color errorText;
  final Color errorBorder;
  final Color backdrop;

  const AppPalette({
    required this.background,
    required this.surfaceSubtle,
    required this.surfaceCard,
    required this.surfaceHover,
    required this.surfaceActive,
    required this.border,
    required this.borderSubtle,
    required this.borderFocus,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textInverse,
    required this.primary,
    required this.primaryHover,
    required this.accent,
    required this.onAccent,
    required this.successBg,
    required this.successText,
    required this.successBorder,
    required this.errorBg,
    required this.errorText,
    required this.errorBorder,
    required this.backdrop,
  });

  static const AppPalette light = AppPalette(
    background: Color(0xFFFFFFFF),       // Pure white canvas
    surfaceSubtle: Color(0xFFF8FAFC),    // Slate-50
    surfaceCard: Color(0xFFFFFFFF),      // Pure white card
    surfaceHover: Color(0xFFF1F5F9),     // Slate-100
    surfaceActive: Color(0xFFE2E8F0),    // Slate-200
    border: Color(0xFFE2E8F0),           // Slate-200 (1px border)
    borderSubtle: Color(0xFFF1F5F9),     // Slate-100
    borderFocus: Color(0xFF0F172A),      // Slate-900
    textPrimary: Color(0xFF0F172A),      // Slate-900 (NEVER #000000)
    textSecondary: Color(0xFF475569),    // Slate-600
    textMuted: Color(0xFF94A3B8),        // Slate-400
    textInverse: Color(0xFFFFFFFF),
    primary: Color(0xFF0F172A),          // Slate-900
    primaryHover: Color(0xFF1E293B),     // Slate-800
    accent: Color(0xFF2563EB),           // Blue-600
    onAccent: Color(0xFFFFFFFF),
    successBg: Color(0xFFF0FDF4),        // Green-50
    successText: Color(0xFF15803D),      // Green-700
    successBorder: Color(0xFFBBF7D0),    // Green-200
    errorBg: Color(0xFFFEF2F2),          // Red-50
    errorText: Color(0xFFB91C1C),        // Red-700
    errorBorder: Color(0xFFFECACA),      // Red-200
    backdrop: Color(0x660F172A),         // 40% Slate-900
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF09090B),       // Zinc-950
    surfaceSubtle: Color(0xFF18181B),    // Zinc-900
    surfaceCard: Color(0xFF09090B),      // Zinc-950
    surfaceHover: Color(0xFF27272A),     // Zinc-800
    surfaceActive: Color(0xFF3F3F46),    // Zinc-700
    border: Color(0xFF27272A),           // Zinc-800 (1px border)
    borderSubtle: Color(0xFF18181B),     // Zinc-900
    borderFocus: Color(0xFFFAFAFA),      // Zinc-50
    textPrimary: Color(0xFFFAFAFA),      // Zinc-50
    textSecondary: Color(0xFFA1A1AA),    // Zinc-400
    textMuted: Color(0xFF71717A),        // Zinc-500
    textInverse: Color(0xFF09090B),
    primary: Color(0xFFFAFAFA),          // Zinc-50
    primaryHover: Color(0xFFE4E4E7),     // Zinc-200
    accent: Color(0xFF3B82F6),           // Blue-500
    onAccent: Color(0xFFFFFFFF),
    successBg: Color(0xFF052E16),        // Green-950
    successText: Color(0xFF4ADE80),      // Green-400
    successBorder: Color(0xFF14532D),    // Green-900
    errorBg: Color(0xFF450A0A),          // Red-950
    errorText: Color(0xFFF87171),        // Red-400
    errorBorder: Color(0xFF7F1D1D),      // Red-900
    backdrop: Color(0x99000000),         // 60% Black
  );
}
```

---

## 3. Typography (`AppText`) & Spacing (`AppTokens`)

Use `Inter` / `Geist` with tight letter-spacing on headings and tabular figures (`FontFeature.tabularFigures()`) for timers, counters, and metrics.

```dart
abstract class AppText {
  static const String _fontFamily = 'Inter';

  static TextStyle h1(AppPalette p) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.75,
    height: 1.2,
    color: p.textPrimary,
  );

  static TextStyle h2(AppPalette p) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    height: 1.25,
    color: p.textPrimary,
  );

  static TextStyle h3(AppPalette p) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    height: 1.35,
    color: p.textPrimary,
  );

  static TextStyle body(AppPalette p) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
    height: 1.5,
    color: p.textPrimary,
  );

  static TextStyle bodyMuted(AppPalette p) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
    height: 1.5,
    color: p.textSecondary,
  );

  static TextStyle label(AppPalette p) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.2,
    color: p.textPrimary,
  );

  static TextStyle caption(AppPalette p) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    height: 1.4,
    color: p.textMuted,
  );

  static TextStyle tabular(AppPalette p, {double size = 24}) => TextStyle(
    fontFamily: _fontFamily,
    fontSize: size,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    fontFeatures: const [FontFeature.tabularFigures()],
    color: p.textPrimary,
  );
}
```

* **Spacing Scale:** `4, 8, 12, 16, 20, 24, 32, 48, 64`
* **Radii:** Inputs/Buttons `8.0`, Cards `12.0`, Modals/Sheets `16.0`, Pills `999.0`.
* **Shadows:** Ultra-subtle diffused shadows (`Color(0x080F172A)` blur `2`, offset `(0, 1)`) paired with a mandatory `1px` border.

---

## 4. Critical Engineering & Gap-Prevention Rules

### 1. Custom Date, Time, Duration & Timer Pickers (NO Native OS Pickers)
* **STRICTLY FORBIDDEN:** Never call `showDatePicker()`, `showTimePicker()`, or `CupertinoDatePicker()`. They break the custom React/Tailwind aesthetic.
* **Custom Implementation:** Build custom calendar grids (with month navigation, min/max bounds, today/selected pills) and custom wheel/stepper time/duration pickers inside `showAppModal` or `showAppSheet`, styled with `AppPalette` tokens.
* **Timers & Stopwatches:** Use `Ticker` / `AnimationController` or `Timer.periodic` with `FontFeature.tabularFigures()` so digits never jitter. Support pause, resume, lap, and reset states cleanly.

### 2. Sound & Haptic Feedback (Zero Dropped Feedback)
* Wrap every `HapticFeedback` (`selectionClick()`, `lightImpact()`, `mediumImpact()`, `heavyImpact()`, `vibrate()`) and `SystemSound.play(...)` call in a non-blocking helper with `try/catch` so Web, Desktop, and Emulators never throw or block UI state.
* Support optional bundled audio (`audioplayers` + assets registered in `pubspec.yaml`) for custom timer/alert sounds.

### 3. Animations, Physics & Transitions (Zero Dropped Motion)
* Every hover/press state, modal/sheet entrance, list insert/remove, expand/collapse, and progress bar must animate smoothly (`120ms–220ms`, `Curves.easeOutCubic`).
* Respect reduced-motion settings (`MediaQuery.disableAnimationsOf(context)`) gracefully.
* Use explicit scroll physics (`BouncingScrollPhysics` / `ClampingScrollPhysics`) and ensure keyboard `viewInsets` and `SafeArea` insets never clip modals, sheets, or inputs.

### 4. Icons (`lucide_icons` + Universal Fallback)
* Use `lucide_icons` (`pubspec.yaml`) with explicit `size` and explicit contrast-checked `color` (`p.textPrimary`, `p.accent`, `p.onAccent`) on every icon—never rely on implicit `IconTheme`.
* Provide a fallback stroke glyph (`CustomPaint` or verified icon) so no icon slot ever renders blank on Web/offline environments.

---

## 5. Custom Component Blueprints (No Material Widgets)

### A. Custom Card (`AppCard`)
```dart
class AppCard extends StatelessWidget {
  final Widget child;
  final AppPalette palette;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  const AppCard({
    super.key,
    required this.child,
    required this.palette,
    this.padding = const EdgeInsets.all(20),
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? palette.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border, width: 1),
        boxShadow: const [
          BoxShadow(color: Color(0x080F172A), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: child,
    );
  }
}
```

### B. Custom Modal & Bottom Sheet (`showAppModal` / `showAppSheet`)
Never use `AlertDialog` or `showModalBottomSheet`. Use `showGeneralDialog` with keyboard `viewInsets` padding, safe-area awareness, `1px` borders, and scale+fade or slide-up transitions.

```dart
Future<T?> showAppModal<T>({
  required BuildContext context,
  required AppPalette palette,
  required Widget child,
  double maxWidth = 440,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: palette.backdrop,
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (context, _, __) => AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      padding: MediaQuery.viewInsetsOf(context) + const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.border, width: 1),
              boxShadow: const [
                BoxShadow(color: Color(0x140F172A), blurRadius: 24, spreadRadius: -4, offset: Offset(0, 12)),
              ],
            ),
            child: DefaultTextStyle(style: AppText.body(palette), child: child),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
```

### C. Custom Button (`AppButton`) & Input (`AppInput`)
* **Buttons:** Built with `MouseRegion` + `GestureDetector` + `AnimatedScale` + `AnimatedContainer`. Supports `primary`, `secondary` (`1px` border), `ghost`, and `destructive` variants with haptic feedback on tap.
* **Inputs:** Always render a static `Text` label (`AppText.label`) `6px` **above** the input container (`Column`), never inside `InputDecoration.labelText`.

---

## 6. AI Agent Delivery & Verification Protocol

When asked to build an app using this `design.md`:
1. **Plan & Inventory First:** Start with a concise checklist of features, custom pickers/timers, sound/haptic triggers, animations, and `lucide_icons` used.
2. **Complete Code (Multi-Part if Large):** Deliver 100% compilable, null-safe Dart code across structured parts (Part 1: Tokens, Models, Audio/Haptics & State; Part 2: Custom UI Primitives, Pickers & Animations; Part 3: Screens, `main.dart` & `pubspec.yaml`). Never truncate or leave `TODO`s.
3. **Final Audit Checklist:** Confirm zero Material widgets (`Card`, `AlertDialog`, `showDatePicker`, `Theme.of(context)`), full light/dark token binding, safe haptics/audio, and provide `flutter clean && flutter pub get && flutter run` instructions.

---

## 7. Money Count Feature Specification (Indian Cash Denomination Counter & Bank Deposit Slip)

### Architecture & Overview
The **Money Count Feature** (Cash Denomination Counter & Bank Slip Generator) is engineered for Indian shopkeepers, cashiers, petrol pumps, and businesses needing fast, zero-error cash counting.

### Core Features
1. **Indian Cash Denomination Matrix**:
   - **Notes**: ₹2000, ₹500, ₹200, ₹100, ₹50, ₹20, ₹10, ₹5, ₹2, ₹1.
   - **Coins / Loose Extra**: Dedicated loose cash entry field.
2. **Tabular Metric Calculations**:
   - **Total Grand Cash Amount**: Rendered in `AppText.tabular` typography using `FontFeature.tabularFigures()`.
   - **Total Notes Count**: Displays total physical note count (e.g. *"58 Notes & 12 Coins"*).
   - **Amount in Words Generator**: Automatic conversion of total cash amount into Indian currency words in English (e.g. *"Fifty-Four Thousand Three Hundred Rupees Only"*) and Hindi (e.g. *"चौवन हजार तीन सौ रुपये मात्र"*).
3. **Quick Utility Actions**:
   - **1-Tap Reset / Clear All**: Resets count with haptic feedback confirmation.
   - **Export Bank Deposit Slip**: Generates formatted text/PDF cash deposit slip for WhatsApp sharing or thermal printing.
   - **Inter-Module Event Dispatch**: Connects with `SutradhaarEventBus` to auto-post shift totals into **ArthaFlow Income** or **Apna Khata Cashbook**.

### Anti-Material Blueprint Implementation
```dart
import 'package:flutter/material.dart';

class MoneyCountState {
  final Map<int, int> counts; // Denomination -> Count
  final int looseCoins;

  const MoneyCountState({
    required this.counts,
    this.looseCoins = 0,
  });

  static const List<int> denominations = [2000, 500, 200, 100, 50, 20, 10, 5, 2, 1];

  int get totalNotes {
    int sum = 0;
    counts.forEach((_, c) => sum += c);
    return sum;
  }

  int get totalAmount {
    int sum = looseCoins;
    counts.forEach((denom, c) => sum += (denom * c));
    return sum;
  }

  String get amountInWordsEnglish {
    final amt = totalAmount;
    if (amt <= 0) return 'Zero Rupees Only';
    return _convertNumberToWordsEnglish(amt) + ' Rupees Only';
  }

  static String _convertNumberToWordsEnglish(int number) {
    if (number == 0) return 'Zero';
    final units = ['', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'];
    final tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];

    if (number < 20) return units[number];
    if (number < 100) return '${tens[number ~/ 10]}${number % 10 != 0 ? " " + units[number % 10] : ""}';
    if (number < 1000) return '${units[number ~/ 100]} Hundred${number % 100 != 0 ? " " + _convertNumberToWordsEnglish(number % 100) : ""}';
    if (number < 100000) return '${_convertNumberToWordsEnglish(number ~/ 1000)} Thousand${number % 1000 != 0 ? " " + _convertNumberToWordsEnglish(number % 1000) : ""}';
    if (number < 10000000) return '${_convertNumberToWordsEnglish(number ~/ 100000)} Lakh${number % 100000 != 0 ? " " + _convertNumberToWordsEnglish(number % 100000) : ""}';
    return '${_convertNumberToWordsEnglish(number ~/ 10000000)} Crore${number % 10000000 != 0 ? " " + _convertNumberToWordsEnglish(number % 10000000) : ""}';
  }
}
```