import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'calendar_core.dart';
import 'models/sutradhaar_models.dart';
import 'habit/modals_and_main.dart';
import 'converter/converter_entry.dart';
import 'calculator/calculator_screen.dart';
import 'pocket_calc/pocket_calc_entry.dart';
import 'pocket_calc/models/calc_models.dart';
import 'timer_stopwatch/timer_stopwatch_entry.dart';
import 'timer_stopwatch/models/timer_models.dart';
import 'date_calc/date_calc_screen.dart' show DateCalcScreen;
import 'notes/main.dart' show NotesScreen;
import 'mandi/main.dart' show MandiScreen;
import 'warranty_vault/main.dart' show WarrantyVaultScreen;
import 'password_vault/main.dart' show PasswordVaultScreen;
import 'qr_suite/main.dart' show QrSuiteScreen;
import 'history/history_screen.dart' show UnifiedHistoryScreen;
import 'apna_khata/apna_khata_screen.dart' show ApnaKhataScreen;

class DashboardTool {
  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color accentSoft;
  final Widget Function(BuildContext context) builder;

  const DashboardTool({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.accentSoft,
    required this.builder,
  });
}

class DashboardScreen extends StatefulWidget {
  final CalendarController controller;
  final Widget Function(CalendarController controller) calendarBuilder;

  const DashboardScreen({
    super.key,
    required this.controller,
    required this.calendarBuilder,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  SutradhaarThemeId _themeId = SutradhaarThemeId.emeraldLight;
  String _searchQuery = '';
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    _themeId = widget.controller.darkMode
        ? SutradhaarThemeId.royalDark
        : SutradhaarThemeId.emeraldLight;
  }

  void _cycleTheme() {
    setState(() {
      const order = [
        SutradhaarThemeId.emeraldLight,
        SutradhaarThemeId.sageMist,
        SutradhaarThemeId.royalDark,
      ];
      final nextIdx = (order.indexOf(_themeId) + 1) % order.length;
      _themeId = order[nextIdx];
    });
  }

  void _openTool(BuildContext context, DashboardTool tool) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (ctx, _, __) => tool.builder(ctx),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 180),
      ),
    );
  }

  List<DashboardTool> _buildTools() {
    final dark = _themeId == SutradhaarThemeId.royalDark ||
        widget.controller.darkMode;
    return [
      DashboardTool(
        id: 'calendar',
        name: 'Calendar',
        subtitle: 'Panchang & Festivals',
        icon: LucideIcons.calendarDays,
        accent: AppColors.emerald500,
        accentSoft: AppColors.emerald500.withValues(alpha: 0.14),
        builder: (_) => widget.calendarBuilder(widget.controller),
      ),
      DashboardTool(
        id: 'calculator',
        name: 'Calculator',
        subtitle: 'Standard, Sci & Prog',
        icon: LucideIcons.calculator,
        accent: AppColors.blue500,
        accentSoft: AppColors.blue500.withValues(alpha: 0.14),
        builder: (_) => CalculatorScreen(darkMode: dark),
      ),
      DashboardTool(
        id: 'habits',
        name: 'Habit',
        subtitle: 'Daily Streaks & Goals',
        icon: LucideIcons.checkCheck,
        accent: AppColors.violet500,
        accentSoft: AppColors.violet500.withValues(alpha: 0.14),
        builder: (_) => const HabitHubApp(),
      ),
      DashboardTool(
        id: 'converter',
        name: 'Converter',
        subtitle: 'Units, Area & Currency',
        icon: LucideIcons.arrowLeftRight,
        accent: AppColors.amber500,
        accentSoft: AppColors.amber500.withValues(alpha: 0.14),
        builder: (_) => const ConverterToolPage(),
      ),
      DashboardTool(
        id: 'discount',
        name: 'Discount',
        subtitle: 'Sale Price & Savings',
        icon: LucideIcons.percent,
        accent: AppColors.rose500,
        accentSoft: AppColors.rose500.withValues(alpha: 0.14),
        builder: (_) => const PocketCalcScreen(initialTab: CalcTab.discount),
      ),
      DashboardTool(
        id: 'emi',
        name: 'Loan / EMI',
        subtitle: 'EMI & Interest Split',
        icon: LucideIcons.landmark,
        accent: AppColors.indigo500,
        accentSoft: AppColors.indigo500.withValues(alpha: 0.14),
        builder: (_) => const PocketCalcScreen(initialTab: CalcTab.emi),
      ),
      DashboardTool(
        id: 'timer',
        name: 'Timer',
        subtitle: 'Countdown & Presets',
        icon: LucideIcons.timer,
        accent: AppColors.amber500,
        accentSoft: AppColors.amber500.withValues(alpha: 0.14),
        builder: (_) => const TimerStopwatchScreen(initialMode: AppMode.timer),
      ),
      DashboardTool(
        id: 'stopwatch',
        name: 'Stopwatch',
        subtitle: 'Laps & Precision Split',
        icon: LucideIcons.gauge,
        accent: AppColors.rose500,
        accentSoft: AppColors.rose500.withValues(alpha: 0.14),
        builder: (_) =>
            const TimerStopwatchScreen(initialMode: AppMode.stopwatch),
      ),
      DashboardTool(
        id: 'date_calc',
        name: 'Date Calc',
        subtitle: 'Add, Diff, Age & Plan',
        icon: LucideIcons.calendarPlus,
        accent: AppColors.emerald500,
        accentSoft: AppColors.emerald500.withValues(alpha: 0.14),
        builder: (_) => DateCalcScreen(darkMode: dark),
      ),
      DashboardTool(
        id: 'notes',
        name: 'Notes',
        subtitle: 'Quick local notes',
        icon: LucideIcons.notebookPen,
        accent: AppColors.blue500,
        accentSoft: AppColors.blue500.withValues(alpha: 0.14),
        builder: (_) => NotesScreen(darkMode: dark),
      ),
      DashboardTool(
        id: 'mandi',
        name: 'Mandi',
        subtitle: 'Bhav, Weigh & Galla',
        icon: LucideIcons.wheat,
        accent: AppColors.emerald500,
        accentSoft: AppColors.emerald500.withValues(alpha: 0.14),
        builder: (_) => MandiScreen(darkMode: dark),
      ),
      DashboardTool(
        id: 'warranty_vault',
        name: 'Warranty',
        subtitle: 'Bills & Expiry Vault',
        icon: LucideIcons.shieldCheck,
        accent: AppColors.amber500,
        accentSoft: AppColors.amber500.withValues(alpha: 0.14),
        builder: (_) => WarrantyVaultScreen(darkMode: dark),
      ),
      DashboardTool(
        id: 'password_vault',
        name: 'Password',
        subtitle: 'Vault & Generator',
        icon: LucideIcons.keyRound,
        accent: AppColors.indigo500,
        accentSoft: AppColors.indigo500.withValues(alpha: 0.14),
        builder: (_) => PasswordVaultScreen(darkMode: dark),
      ),
      DashboardTool(
        id: 'qr_suite',
        name: 'QR Suite',
        subtitle: 'Scan & Generate QR',
        icon: LucideIcons.qrCode,
        accent: AppColors.emerald500,
        accentSoft: AppColors.emerald500.withValues(alpha: 0.14),
        builder: (_) => QrSuiteScreen(darkMode: dark),
      ),
      DashboardTool(
        id: 'history',
        name: 'History',
        subtitle: 'All Tools Activity',
        icon: LucideIcons.history,
        accent: AppColors.indigo500,
        accentSoft: AppColors.indigo500.withValues(alpha: 0.14),
        builder: (_) => UnifiedHistoryScreen(darkMode: dark),
      ),
      DashboardTool(
        id: 'apna_khata',
        name: 'Apna Khata',
        subtitle: 'Ledger & Cashbook',
        icon: LucideIcons.bookOpenCheck,
        accent: AppColors.emerald500,
        accentSoft: AppColors.emerald500.withValues(alpha: 0.14),
        builder: (_) => ApnaKhataScreen(darkMode: dark),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarPaletteTokens.all[_themeId]!;
    final tools = _buildTools();
    final filteredTools = _searchQuery.trim().isEmpty
        ? tools
        : tools
            .where((t) =>
                t.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                t.subtitle.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

    final quickActionIds = const [
      'calculator',
      'qr_suite',
      'notes',
      'apna_khata',
      'mandi',
      'history',
    ];
    final quickTools =
        tools.where((t) => quickActionIds.contains(t.id)).toList();

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sutradhaar',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              color: tokens.text,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Personal OS • ${tools.length} Tools',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: tokens.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: _cycleTheme,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: tokens.badgeBg,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: tokens.badgeBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _themeId == SutradhaarThemeId.royalDark
                                  ? LucideIcons.moon
                                  : LucideIcons.sun,
                              size: 14,
                              color: tokens.badgeText,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              tokens.badgeLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: tokens.badgeText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: () => _openTool(context, tools.first),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: tokens.heroGradient,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'TODAY & PANCHANG',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                  color: Color(0xFFA7F3D0),
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Open Calendar & Panchang',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Tithi, Nakshatra, Festivals & Muhurat',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFD1FAE5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            LucideIcons.calendarDays,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Text(
                  'QUICK ACTIONS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: tokens.textMuted,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 88,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: quickTools.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, idx) {
                    final tool = quickTools[idx];
                    return GestureDetector(
                      onTap: () => _openTool(context, tool),
                      child: Container(
                        width: 82,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                        decoration: BoxDecoration(
                          color: tokens.card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: tokens.tonal),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: tool.accentSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(tool.icon,
                                  color: tool.accent, size: 18),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              tool.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: tokens.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: TextStyle(fontSize: 13, color: tokens.text),
                  decoration: InputDecoration(
                    hintText: 'Search all tools...',
                    hintStyle: TextStyle(color: tokens.textMuted),
                    prefixIcon: Icon(LucideIcons.search,
                        size: 16, color: tokens.textMuted),
                    filled: true,
                    fillColor: tokens.card,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: tokens.tonal),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: tokens.tonal),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.32,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final tool = filteredTools[index];
                    return GestureDetector(
                      onTap: () => _openTool(context, tool),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: tokens.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: tokens.tonal),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: tool.accentSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(tool.icon,
                                  color: tool.accent, size: 20),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tool.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  tool.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: tokens.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: filteredTools.length,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: tokens.navBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: tokens.tonal),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavIconBtn(
              icon: LucideIcons.house,
              label: 'Home',
              active: _navIndex == 0,
              tokens: tokens,
              onTap: () => setState(() => _navIndex = 0),
            ),
            _NavIconBtn(
              icon: LucideIcons.layoutGrid,
              label: 'Tools',
              active: _navIndex == 1,
              tokens: tokens,
              onTap: () {
                setState(() => _navIndex = 1);
                _openTool(context, tools[1]);
              },
            ),
            _NavIconBtn(
              icon: LucideIcons.calendarDays,
              label: 'Calendar',
              active: _navIndex == 2,
              tokens: tokens,
              onTap: () {
                setState(() => _navIndex = 2);
                _openTool(context, tools[0]);
              },
            ),
            _NavIconBtn(
              icon: LucideIcons.history,
              label: 'History',
              active: _navIndex == 3,
              tokens: tokens,
              onTap: () {
                setState(() => _navIndex = 3);
                _openTool(context, tools.firstWhere((t) => t.id == 'history'));
              },
            ),
            _NavIconBtn(
              icon: LucideIcons.settings,
              label: 'Theme',
              active: _navIndex == 4,
              tokens: tokens,
              onTap: _cycleTheme,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIconBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final SutradhaarPaletteTokens tokens;
  final VoidCallback onTap;

  const _NavIconBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF064E3B) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          icon,
          size: 20,
          color: active ? Colors.white : tokens.textSub,
        ),
      ),
    );
  }
}
