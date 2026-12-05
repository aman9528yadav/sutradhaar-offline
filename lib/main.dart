import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'calendar_core.dart';
import 'dashboard_screen.dart';
import 'notifications/app_notification_hub.dart';
import 'security/localization/app_strings.dart' as sec_l10n;
import 'security/models/security_models.dart' as sec_models;
import 'security/screens/lock_screen_view.dart' as new_lock;
import 'security/state/security_controller.dart' as new_sec;
import 'security/security_controller.dart';
import 'splash_3d/features/splash/screens/sutradhaar_splash_screen.dart';

void main() {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  runApp(const MobileCalendarApp());
}

class MobileCalendarApp extends StatefulWidget {
  const MobileCalendarApp({super.key});

  @override
  State<MobileCalendarApp> createState() => _MobileCalendarAppState();
}

class _MobileCalendarAppState extends State<MobileCalendarApp> {
  late final CalendarController _controller;
  late final SecurityController _sec;

  @override
  void initState() {
    super.initState();
    _controller = CalendarController();
    _sec = SecurityController.instance;
    // ignore: discarded_futures
    _sec.loadFromStorage();
    AppNotificationHub.instance.requestStartupPermissionsIfNeeded();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final theme = _controller.activeTheme;
        final dark = _controller.darkMode;
        return MaterialApp(
          title: 'Calendar & Panchang',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: dark ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor:
                dark ? theme.shellDarkBg : theme.shellLightBg,
            useMaterial3: false,
          ),
          home: _AppLockRoot(
            sec: _sec,
            child: SutradhaarSplashScreen(
              isDark: dark,
              nextBuilder: (_) => DashboardScreen(
                controller: _controller,
                calendarBuilder: (c) => CalendarScreen(controller: c),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// Main Calendar Screen
// ============================================================================
class CalendarScreen extends StatefulWidget {
  final CalendarController controller;

  const CalendarScreen({super.key, required this.controller});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final ScrollController _dateScrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  int _lastScrollToken = -1;
  Offset _swipeStart = Offset.zero;

  CalendarController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _centerSelectedDateInScroller(animated: false);
    });
  }

  @override
  void dispose() {
    _dateScrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _centerSelectedDateInScroller({bool animated = true}) {
    if (!_dateScrollController.hasClients) return;
    const double itemWidth = 48.0;
    const double gap = 6.0;
    const int selectedIndex = 30; // Centered in 61-day window (-30..+30)
    final viewportWidth = _dateScrollController.position.viewportDimension;
    final targetOffset = (selectedIndex * (itemWidth + gap)) -
        (viewportWidth / 2.0) +
        (itemWidth / 2.0);
    final clamped = targetOffset.clamp(
      0.0,
      _dateScrollController.position.maxScrollExtent,
    );
    if (animated) {
      _dateScrollController.animateTo(
        clamped,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else {
      _dateScrollController.jumpTo(clamped);
    }
  }

  void _openPreferencesSheet() {
    showAppBottomSheet<void>(
      context: context,
      builder: (_) => PreferencesSheet(controller: c),
    );
  }

  void _openFestivalSheet(CalendarEvent fest) {
    showAppBottomSheet<void>(
      context: context,
      builder: (_) => FestivalInfoSheet(controller: c, festival: fest),
    );
  }

  void _openEventEditor({CalendarEvent? existing, String? initialDateKey}) {
    if (existing != null && existing.category == 'Festival') {
      _openFestivalSheet(existing);
      return;
    }
    showAppBottomSheet<void>(
      context: context,
      builder: (_) => EventEditorSheet(
        controller: c,
        existingEvent: existing,
        initialDateKey: initialDateKey ?? c.selectedDateKey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        if (_lastScrollToken != c.scrollToSelectedToken) {
          _lastScrollToken = c.scrollToSelectedToken;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _centerSelectedDateInScroller(animated: true);
          });
        }
        if (_searchController.text != c.searchQuery) {
          _searchController.text = c.searchQuery;
          _searchController.selection = TextSelection.collapsed(
            offset: _searchController.text.length,
          );
        }

        final theme = c.activeTheme;
        final dark = c.darkMode;
        final shellBg = dark ? theme.shellDarkBg : theme.shellLightBg;
        final frameBg = dark ? theme.frameDarkBg : theme.frameLightBg;
        final frameBorder =
            dark ? theme.frameDarkBorder : theme.frameLightBorder;
        final cardBg = dark ? theme.cardDarkBg : theme.cardLightBg;
        final cardBorder = dark ? theme.cardDarkBorder : theme.cardLightBorder;
        final textPrimary = dark ? AppColors.slate100 : AppColors.slate900;
        final mutedColor = dark ? AppColors.slate400 : AppColors.slate600;
        final borderColor = dark
            ? AppColors.slate800
            : AppColors.emerald200.withValues(alpha: 0.80);

        final screenWidth = MediaQuery.sizeOf(context).width;
        final isTabletOrWide = screenWidth >= 640.0;

        return Scaffold(
          backgroundColor: shellBg,
          body: Center(
            child: GestureDetector(
              onHorizontalDragStart: (details) {
                _swipeStart = details.globalPosition;
              },
              onHorizontalDragEnd: (details) {
                final dx = details.globalPosition.dx - _swipeStart.dx;
                if (dx.abs() > 60.0) {
                  if (c.viewMode == 'month') {
                    c.stepMonth(dx < 0 ? 1 : -1);
                  } else {
                    c.selectDate(
                      toDateKey(
                        addDaysSafe(c.selectedDateObj, dx < 0 ? 1 : -1),
                      ),
                      shouldCenter: true,
                    );
                  }
                }
              },
              child: Container(
                width: isTabletOrWide ? 430.0 : double.infinity,
                height: isTabletOrWide
                    ? (MediaQuery.sizeOf(context).height * 0.90)
                        .clamp(0.0, 860.0)
                    : double.infinity,
                decoration: BoxDecoration(
                  color: frameBg,
                  borderRadius: isTabletOrWide
                      ? BorderRadius.circular(32.0)
                      : BorderRadius.zero,
                  border: Border.all(color: frameBorder, width: 1.0),
                  boxShadow: isTabletOrWide
                      ? [
                          BoxShadow(
                            color: AppColors.slate950.withValues(alpha: 0.16),
                            blurRadius: 24.0,
                            offset: const Offset(0, 10),
                          ),
                        ]
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: isTabletOrWide
                      ? BorderRadius.circular(31.0)
                      : BorderRadius.zero,
                  child: Column(
                    children: [
                      // 1. Permanently Fixed Top Header
                      _buildHeader(
                        frameBg: frameBg,
                        borderColor: borderColor,
                        cardBg: cardBg,
                        cardBorder: cardBorder,
                        textPrimary: textPrimary,
                        mutedColor: mutedColor,
                      ),

                      // 2. Independently Scrollable Inner Content Area
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            14.0,
                            12.0,
                            14.0,
                            24.0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildTopControlCard(
                                theme: theme,
                                dark: dark,
                                frameBg: frameBg,
                                frameBorder: frameBorder,
                                cardBg: cardBg,
                                cardBorder: cardBorder,
                                textPrimary: textPrimary,
                                mutedColor: mutedColor,
                              ),
                              if (c.activeTab != 'month' &&
                                  c.activeTab != 'search') ...[
                                const SizedBox(height: 12.0),
                                _buildHorizontalDateScroller(
                                  theme: theme,
                                  dark: dark,
                                  frameBg: frameBg,
                                  frameBorder: frameBorder,
                                  cardBg: cardBg,
                                  cardBorder: cardBorder,
                                  mutedColor: mutedColor,
                                ),
                              ],
                              const SizedBox(height: 12.0),
                              if (c.activeTab == 'search')
                                _buildSearchView(
                                  cardBg: cardBg,
                                  cardBorder: cardBorder,
                                  textPrimary: textPrimary,
                                  mutedColor: mutedColor,
                                )
                              else if (c.activeTab == 'timeline')
                                _buildTimelineView(
                                  theme: theme,
                                  dark: dark,
                                  frameBg: frameBg,
                                  frameBorder: frameBorder,
                                  cardBg: cardBg,
                                  cardBorder: cardBorder,
                                  textPrimary: textPrimary,
                                  mutedColor: mutedColor,
                                )
                              else
                                _buildPrimaryCalendarAndAgendaView(
                                  theme: theme,
                                  dark: dark,
                                  frameBg: frameBg,
                                  frameBorder: frameBorder,
                                  cardBg: cardBg,
                                  cardBorder: cardBorder,
                                  textPrimary: textPrimary,
                                  mutedColor: mutedColor,
                                ),
                            ],
                          ),
                        ),
                      ),

                      // 3. Permanently Fixed Bottom Navigation Bar
                      _buildBottomNavigationBar(
                        theme: theme,
                        dark: dark,
                        frameBg: frameBg,
                        borderColor: borderColor,
                        mutedColor: mutedColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------------------------------
  // 1. Fixed Header Bar
  // --------------------------------------------------------------------------
  Widget _buildHeader({
    required Color frameBg,
    required Color borderColor,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color mutedColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: frameBg,
        border: Border(bottom: BorderSide(color: borderColor, width: 1.0)),
      ),
      child: SafeArea(
        top: true,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
          child: Row(
            children: [
              SpringPressable(
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    c.handleBackButton();
                  }
                },
                child: Container(
                  width: 36.0,
                  height: 36.0,
                  decoration: BoxDecoration(
                    color: cardBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: cardBorder, width: 1.0),
                  ),
                  alignment: Alignment.center,
                  child: Icon(LucideIcons.arrowLeft, size: 16.0, color: mutedColor),
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      c.headerTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 1.0),
                    Text(
                      c.selectedDateHeading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w500,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              SpringPressable(
                onTap: _openPreferencesSheet,
                child: Container(
                  width: 36.0,
                  height: 36.0,
                  decoration: BoxDecoration(
                    color: cardBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: cardBorder, width: 1.0),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    LucideIcons.slidersHorizontal,
                    size: 16.0,
                    color: mutedColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // Top Control Card (Day/Month Toggle, Today, Add, Category Pills, Search)
  // --------------------------------------------------------------------------
  Widget _buildTopControlCard({
    required AppThemeConfig theme,
    required bool dark,
    required Color frameBg,
    required Color frameBorder,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color mutedColor,
  }) {
    final isDayActive = c.viewMode == 'day' && c.activeTab != 'month';
    final isMonthActive = c.viewMode == 'month' || c.activeTab == 'month';
    final categoryList = ['All', ...kCategories.keys];

    return Container(
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cardBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (Navigator.of(context).canPop()) ...[
                SpringPressable(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32.0,
                    height: 32.0,
                    decoration: BoxDecoration(
                      color: frameBg,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: frameBorder, width: 1.0),
                    ),
                    child: Center(
                      child: Icon(
                        LucideIcons.arrowLeft,
                        size: 16.0,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
              ],
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(2.0),
                  decoration: BoxDecoration(
                    color: frameBg,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: frameBorder, width: 1.0),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SpringPressable(
                          onTap: () => c.setViewAndTab('day', 'day'),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(vertical: 5.0),
                            decoration: BoxDecoration(
                              color: isDayActive
                                  ? theme.activePillBg
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  LucideIcons.list,
                                  size: 14.0,
                                  color: isDayActive
                                      ? theme.activePillText
                                      : mutedColor,
                                ),
                                const SizedBox(width: 6.0),
                                Text(
                                  'Day',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: isDayActive
                                        ? theme.activePillText
                                        : mutedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: SpringPressable(
                          onTap: () => c.setViewAndTab('month', 'month'),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(vertical: 5.0),
                            decoration: BoxDecoration(
                              color: isMonthActive
                                  ? theme.activePillBg
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  LucideIcons.calendar,
                                  size: 14.0,
                                  color: isMonthActive
                                      ? theme.activePillText
                                      : mutedColor,
                                ),
                                const SizedBox(width: 6.0),
                                Text(
                                  'Month',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: isMonthActive
                                        ? theme.activePillText
                                        : mutedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              SpringPressable(
                onTap: c.jumpToToday,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: frameBg,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: frameBorder, width: 1.0),
                  ),
                  child: Text(
                    'Today',
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: mutedColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              SpringPressable(
                onTap: () => _openEventEditor(initialDateKey: c.selectedDateKey),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: theme.ctaBg,
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.plus, size: 14.0, color: theme.ctaText),
                      const SizedBox(width: 4.0),
                      Text(
                        'Add',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: theme.ctaText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          // Category Filter Chips (Horizontal Scroll)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(categoryList.length, (i) {
                final catName = categoryList[i];
                final active = c.selectedCategory == catName;
                final catMeta = kCategories[catName];
                return Padding(
                  padding: EdgeInsets.only(
                    right: i < categoryList.length - 1 ? 6.0 : 0.0,
                  ),
                  child: SpringPressable(
                    onTap: () => c.setSelectedCategory(catName),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: active ? theme.activePillBg : frameBg,
                        borderRadius: BorderRadius.circular(999.0),
                        border: Border.all(
                          color:
                              active ? theme.activePillBorder : frameBorder,
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (catMeta != null) ...[
                            Container(
                              width: 6.0,
                              height: 6.0,
                              decoration: BoxDecoration(
                                color: catMeta.dot,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6.0),
                          ],
                          Text(
                            catName,
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color:
                                  active ? theme.activePillText : mutedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8.0),
          // Borderless Search Field
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.5),
            decoration: BoxDecoration(
              color: dark ? AppColors.slate800 : AppColors.emerald50,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(
                color: dark ? AppColors.slate700 : AppColors.emerald200,
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.search, size: 14.0, color: mutedColor),
                const SizedBox(width: 8.0),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: c.setSearchQuery,
                    style: TextStyle(fontSize: 12.0, color: textPrimary),
                    decoration: InputDecoration.collapsed(
                      hintText:
                          'Search festivals (2020${AppSymbols.enDash}2050) or events${AppSymbols.ellipsis}',
                      hintStyle: TextStyle(
                        fontSize: 12.0,
                        color: dark ? AppColors.slate500 : AppColors.slate400,
                      ),
                    ),
                  ),
                ),
                if (c.searchQuery.isNotEmpty)
                  SpringPressable(
                    onTap: () => c.setSearchQuery(''),
                    child: Icon(LucideIcons.x, size: 14.0, color: mutedColor),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // Horizontal 61-Day Date Scroller
  // --------------------------------------------------------------------------
  Widget _buildHorizontalDateScroller({
    required AppThemeConfig theme,
    required bool dark,
    required Color frameBg,
    required Color frameBorder,
    required Color cardBg,
    required Color cardBorder,
    required Color mutedColor,
  }) {
    final eventsMap = c.eventsByDate;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cardBorder, width: 1.0),
      ),
      child: SingleChildScrollView(
        controller: _dateScrollController,
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(61, (idx) {
            final d = addDaysSafe(c.selectedDateObj, idx - 30);
            final key = toDateKey(d);
            final isSelected = key == c.selectedDateKey;
            final isToday = key == c.todayKey;
            final dayItems = eventsMap[key] ?? const <CalendarEvent>[];
            final hasFestival = dayItems.any((e) => e.category == 'Festival');
            final hasItems = dayItems.isNotEmpty;

            Color pillBg = frameBg;
            Color pillBorder = frameBorder;
            Color subTextColor = mutedColor;
            Color dayNumColor =
                dark ? AppColors.slate100 : AppColors.slate800;

            if (isSelected) {
              pillBg = theme.selectedDateBg;
              pillBorder = theme.selectedDateBg;
              subTextColor = theme.selectedDateText;
              dayNumColor = theme.selectedDateText;
            } else if (hasFestival) {
              pillBg = dark
                  ? AppColors.amber500.withValues(alpha: 0.15)
                  : AppColors.amber50;
              pillBorder = dark
                  ? AppColors.amber500.withValues(alpha: 0.35)
                  : AppColors.amber300;
              subTextColor =
                  dark ? AppColors.amber200 : AppColors.amber900;
            } else if (isToday) {
              pillBg = dark ? theme.todayDarkBg : theme.todayLightBg;
              pillBorder =
                  dark ? theme.todayDarkBorder : theme.todayLightBorder;
              subTextColor = dark ? theme.todayDarkText : theme.todayLightText;
            }

            return Padding(
              padding: EdgeInsets.only(right: idx < 60 ? 6.0 : 0.0),
              child: SpringPressable(
                onTap: () => c.selectDate(key, shouldCenter: false),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 48.0,
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: pillBorder, width: 1.0),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('E').format(d).toUpperCase(),
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 10.0,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                          color: subTextColor,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        '${d.day}',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                          color: dayNumColor,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        DateFormat('MMM').format(d),
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 9.0,
                          fontWeight: FontWeight.w500,
                          color: subTextColor.withValues(alpha: 0.8),
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Container(
                        width: 6.0,
                        height: 6.0,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasFestival
                              ? AppColors.amber400
                              : hasItems
                                  ? (isSelected
                                      ? theme.selectedDateText
                                      : theme.dot)
                                  : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // Search Results View
  // --------------------------------------------------------------------------
  Widget _buildSearchView({
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color mutedColor,
  }) {
    final results = c.categoryAndSearchFiltered.take(35).toList();
    if (results.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: cardBorder, width: 1.0),
        ),
        child: Column(
          children: [
            Text(
              'No matching events or festivals',
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              'Try another keyword or clear your category filter.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.0, color: mutedColor),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(results.length, (i) {
        final evt = results[i];
        final tag = getColorTag(evt.colorId);
        return Padding(
          padding: EdgeInsets.only(bottom: i < results.length - 1 ? 8.0 : 0.0),
          child: SpringPressable(
            onTap: () {
              c.selectDate(evt.date);
              _openEventEditor(existing: evt);
            },
            child: Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: cardBorder, width: 1.0),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6.0,
                    height: 32.0,
                    decoration: BoxDecoration(
                      color: tag.bar,
                      borderRadius: BorderRadius.circular(999.0),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          evt.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2.0),
                        Text(
                          '${evt.date} ${AppSymbols.midDot} ${formatTime12h(evt.startTime)} ${AppSymbols.midDot} ${evt.category}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.0, color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 16.0,
                    color: mutedColor,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  // --------------------------------------------------------------------------
  // 5 AM – 10 PM Day Timeline View
  // --------------------------------------------------------------------------
  Widget _buildTimelineView({
    required AppThemeConfig theme,
    required bool dark,
    required Color frameBg,
    required Color frameBorder,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color mutedColor,
  }) {
    final dayEvents = c.selectedDayEvents;
    final nowMinutes = c.today.hour * 60 + c.today.minute;
    final rowTopBorder = dark
        ? AppColors.slate800
        : AppColors.emerald200.withValues(alpha: 0.80);

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cardBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (Navigator.of(context).canPop()) ...[
                SpringPressable(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32.0,
                    height: 32.0,
                    decoration: BoxDecoration(
                      color: frameBg,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: frameBorder, width: 1.0),
                    ),
                    child: Center(
                      child: Icon(
                        LucideIcons.arrowLeft,
                        size: 16.0,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.selectedDateHeading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      'Day schedule ${AppSymbols.midDot} ${dayEvents.length} ${dayEvents.length == 1 ? 'item' : 'items'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.0, color: mutedColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              SpringPressable(
                onTap: () => _openEventEditor(initialDateKey: c.selectedDateKey),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: theme.ctaBg,
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.plus, size: 14.0, color: theme.ctaText),
                      const SizedBox(width: 4.0),
                      Text(
                        'Add Event',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: theme.ctaText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          ...List.generate(18, (idx) {
            final hour = idx + 5; // 5 AM to 10 PM
            final hourStart = hour * 60;
            final hourEnd = (hour + 1) * 60;
            final hourLabel = formatTime12h(
              '${hour.toString().padLeft(2, '0')}:00',
            ).replaceAll(':00', '');
            final hourItems = dayEvents.where((evt) {
              final startM = timeToMinutes(evt.startTime);
              return startM >= hourStart && startM < hourEnd;
            }).toList();
            final showNowLine = c.selectedDateKey == c.todayKey &&
                nowMinutes >= hourStart &&
                nowMinutes < hourEnd;

            return Padding(
              padding: EdgeInsets.only(bottom: idx < 17 ? 10.0 : 0.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 38.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 48.0,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8.0, top: 2.0),
                        child: Text(
                          hourLabel,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 10.0,
                            fontWeight: FontWeight.w600,
                            color: mutedColor,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.only(top: 4.0),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: rowTopBorder, width: 1.0),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (showNowLine)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2.0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8.0,
                                      height: 8.0,
                                      decoration: const BoxDecoration(
                                        color: AppColors.rose500,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 1.5,
                                        color: AppColors.rose500
                                            .withValues(alpha: 0.80),
                                      ),
                                    ),
                                    const SizedBox(width: 6.0),
                                    const Text(
                                      'Now',
                                      maxLines: 1,
                                      softWrap: false,
                                      style: TextStyle(
                                        fontSize: 9.0,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.rose500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ...hourItems.map((evt) {
                              final tag = getColorTag(evt.colorId);
                              final isFest = evt.category == 'Festival';
                              return Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: SpringPressable(
                                  onTap: () => _openEventEditor(existing: evt),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0,
                                      vertical: 8.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isFest
                                          ? (dark
                                              ? AppColors.amber500
                                                  .withValues(alpha: 0.15)
                                              : AppColors.amber50)
                                          : frameBg,
                                      borderRadius: BorderRadius.circular(12.0),
                                      border: Border.all(
                                        color: isFest
                                            ? (dark
                                                ? AppColors.amber400
                                                    .withValues(alpha: 0.40)
                                                : AppColors.amber300)
                                            : frameBorder,
                                        width: 1.0,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 6.0,
                                          height: 28.0,
                                          decoration: BoxDecoration(
                                            color: isFest
                                                ? AppColors.amber400
                                                : tag.bar,
                                            borderRadius:
                                                BorderRadius.circular(999.0),
                                          ),
                                        ),
                                        const SizedBox(width: 8.0),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                evt.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12.0,
                                                  fontWeight: FontWeight.w600,
                                                  decoration: evt.completed
                                                      ? TextDecoration
                                                          .lineThrough
                                                      : null,
                                                  color: evt.completed
                                                      ? mutedColor
                                                      : textPrimary,
                                                ),
                                              ),
                                              Text(
                                                '${formatTime12h(evt.startTime)} ${AppSymbols.enDash} ${formatTime12h(evt.endTime)}${evt.location.isNotEmpty ? ' ${AppSymbols.midDot} ${evt.location}' : ''}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 10.0,
                                                  color: mutedColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 6.0),
                                        SpringPressable(
                                          onTap: () => c.toggleComplete(evt.id),
                                          child: Padding(
                                            padding: const EdgeInsets.all(2.0),
                                            child: Icon(
                                              evt.completed
                                                  ? LucideIcons.circleCheck
                                                  : LucideIcons.circle,
                                              size: 16.0,
                                              color: evt.completed
                                                  ? AppColors.emerald500
                                                  : mutedColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          if (dayEvents.isEmpty) ...[
            const SizedBox(height: 8.0),
            Text(
              'No events on ${c.selectedDateHeading} yet.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.0, color: mutedColor),
            ),
            const SizedBox(height: 8.0),
            Center(
              child: SpringPressable(
                onTap: () => _openEventEditor(initialDateKey: c.selectedDateKey),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: theme.ctaBg,
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.plus, size: 14.0, color: theme.ctaText),
                      const SizedBox(width: 4.0),
                      Text(
                        'Schedule on ${c.selectedDateKey}',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: theme.ctaText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // Primary Day / Month / Panchang Composite View
  // --------------------------------------------------------------------------
  Widget _buildPrimaryCalendarAndAgendaView({
    required AppThemeConfig theme,
    required bool dark,
    required Color frameBg,
    required Color frameBorder,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color mutedColor,
  }) {
    final panchang = c.panchang;
    final dayFestivals = c.dayFestivals;
    final isPanchangCardOpen = c.activeTab == 'panchang' || c.panchangExpanded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Month Grid (with inline 2020-2050 Year & Month Picker)
        if (c.viewMode == 'month' && c.activeTab == 'month') ...[
          _buildMonthGridSection(
            theme: theme,
            dark: dark,
            frameBg: frameBg,
            frameBorder: frameBorder,
            cardBg: cardBg,
            cardBorder: cardBorder,
            textPrimary: textPrimary,
            mutedColor: mutedColor,
            panchang: panchang,
          ),
          const SizedBox(height: 12.0),
        ],

        // Festive Spotlight Banner
        if (dayFestivals.isNotEmpty) ...[
          _buildFestivalSpotlightCard(
            dark: dark,
            frameBg: frameBg,
            frameBorder: frameBorder,
            textPrimary: textPrimary,
            mutedColor: mutedColor,
            panchang: panchang,
            festivals: dayFestivals,
          ),
          const SizedBox(height: 12.0),
        ],

        // Indian Panchang Card
        if (c.showPanchang || c.activeTab == 'panchang') ...[
          _buildPanchangCard(
            dark: dark,
            frameBg: frameBg,
            frameBorder: frameBorder,
            cardBg: cardBg,
            cardBorder: cardBorder,
            textPrimary: textPrimary,
            mutedColor: mutedColor,
            panchang: panchang,
            isExpanded: isPanchangCardOpen,
          ),
          const SizedBox(height: 12.0),
        ],

        // Selected Day Agenda / Events List
        if (c.activeTab != 'panchang')
          _buildDayAgendaCard(
            theme: theme,
            dark: dark,
            frameBg: frameBg,
            frameBorder: frameBorder,
            cardBg: cardBg,
            cardBorder: cardBorder,
            textPrimary: textPrimary,
            mutedColor: mutedColor,
          ),
      ],
    );
  }

  Widget _buildMonthGridSection({
    required AppThemeConfig theme,
    required bool dark,
    required Color frameBg,
    required Color frameBorder,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color mutedColor,
    required PanchangData panchang,
  }) {
    final year = c.monthCursor.year;
    final month = c.monthCursor.month;
    final firstOfMonth = DateTime(year, month, 1, 12, 0, 0);
    final startWeekday = (jsWeekday(firstOfMonth) + 6) % 7; // Monday = 0
    final gridStart = addDaysSafe(firstOfMonth, -startWeekday);
    final eventsMap = c.eventsByDate;

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cardBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SpringPressable(
                onTap: () => c.stepMonth(-1),
                child: Container(
                  padding: const EdgeInsets.all(6.0),
                  decoration: BoxDecoration(
                    color: frameBg,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: frameBorder, width: 1.0),
                  ),
                  child: Icon(
                    LucideIcons.chevronLeft,
                    size: 16.0,
                    color: mutedColor,
                  ),
                ),
              ),
              Flexible(
                child: SpringPressable(
                  onTap: c.toggleMonthPicker,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: c.monthPickerOpen
                          ? theme.softBg
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                        color: c.monthPickerOpen
                            ? theme.softBorder
                            : Colors.transparent,
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                DateFormat('MMMM yyyy').format(c.monthCursor),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4.0),
                            Icon(
                              c.monthPickerOpen
                                  ? LucideIcons.chevronUp
                                  : LucideIcons.chevronDown,
                              size: 14.0,
                              color: textPrimary,
                            ),
                          ],
                        ),
                        Text(
                          '${panchang.lunarMonth} मास ${AppSymbols.midDot} विक्रम संवत् ${panchang.vikramSamvat}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10.0, color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SpringPressable(
                onTap: () => c.stepMonth(1),
                child: Container(
                  padding: const EdgeInsets.all(6.0),
                  decoration: BoxDecoration(
                    color: frameBg,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: frameBorder, width: 1.0),
                  ),
                  child: Icon(
                    LucideIcons.chevronRight,
                    size: 16.0,
                    color: mutedColor,
                  ),
                ),
              ),
            ],
          ),

          // Inline Year (2020–2050) & Month Picker
          if (c.monthPickerOpen) ...[
            const SizedBox(height: 10.0),
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: frameBg,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: frameBorder, width: 1.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Year (2020${AppSymbols.enDash}2050) & Month',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      AppFloatingDropdown<int>(
                        value: c.monthCursor.year,
                        items: List.generate(
                          31,
                          (i) => AppDropdownItem(
                            value: 2020 + i,
                            label: '${2020 + i}',
                          ),
                        ),
                        onChanged: (yr) =>
                            c.jumpToYearMonth(yr, c.monthCursor.month),
                        fieldBg: dark
                            ? AppColors.slate800
                            : AppColors.emerald50,
                        fieldBorder: dark
                            ? AppColors.slate700
                            : AppColors.emerald200,
                        fieldText: textPrimary,
                        menuBg: dark
                            ? AppColors.slate800
                            : AppColors.emerald50,
                        menuBorder: dark
                            ? AppColors.slate700
                            : AppColors.emerald200,
                        activeItemBg: theme.activePillBg,
                        activeItemText: theme.activePillText,
                        mutedText: mutedColor,
                        minMenuWidth: 96.0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 4.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  ...List.generate(3, (rowIdx) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: rowIdx < 2 ? 4.0 : 0.0),
                      child: Row(
                        children: List.generate(4, (colIdx) {
                          final mNum = rowIdx * 4 + colIdx + 1;
                          final mLabel = DateFormat('MMM')
                              .format(DateTime(2026, mNum, 1));
                          final isCurrentM = c.monthCursor.month == mNum;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: colIdx < 3 ? 4.0 : 0.0,
                              ),
                              child: SpringPressable(
                                onTap: () {
                                  c.jumpToYearMonth(c.monthCursor.year, mNum);
                                  c.closeMonthPicker();
                                },
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 5.0),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isCurrentM
                                        ? theme.activePillBg
                                        : cardBg,
                                    borderRadius: BorderRadius.circular(8.0),
                                    border: Border.all(
                                      color: isCurrentM
                                          ? theme.activePillBorder
                                          : cardBorder,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Text(
                                    mLabel,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.w600,
                                      color: isCurrentM
                                          ? theme.activePillText
                                          : mutedColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10.0),
          // Weekday Header Row
          Row(
            children: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                .map(
                  (d) => Expanded(
                    child: Text(
                      d,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 4.0),

          // 6x7 Month Cells Grid
          ...List.generate(6, (weekIdx) {
            return Padding(
              padding: EdgeInsets.only(bottom: weekIdx < 5 ? 4.0 : 0.0),
              child: Row(
                children: List.generate(7, (dayIdx) {
                  final idx = weekIdx * 7 + dayIdx;
                  final cellDate = addDaysSafe(gridStart, idx);
                  final key = toDateKey(cellDate);
                  final inMonth = cellDate.month == month;
                  final isToday = key == c.todayKey;
                  final isSelected = key == c.selectedDateKey;
                  final dayItems = eventsMap[key] ?? const <CalendarEvent>[];
                  final hasFestival =
                      dayItems.any((e) => e.category == 'Festival');
                  final dots = dayItems
                      .take(3)
                      .map((item) => getColorTag(item.colorId).bar)
                      .toList();

                  Color cellBg = Colors.transparent;
                  Border? cellBorder;
                  Color numColor = inMonth
                      ? (dark ? AppColors.slate200 : AppColors.slate800)
                      : mutedColor.withValues(alpha: 0.40);
                  FontWeight numWeight = FontWeight.w500;

                  if (isSelected) {
                    cellBg = theme.selectedDateBg;
                    numColor = theme.selectedDateText;
                    numWeight = FontWeight.w700;
                  } else if (hasFestival) {
                    cellBg = dark
                        ? AppColors.amber500.withValues(alpha: 0.15)
                        : AppColors.amber50;
                    cellBorder = Border.all(
                      color: dark
                          ? AppColors.amber500.withValues(alpha: 0.35)
                          : AppColors.amber300,
                      width: 1.0,
                    );
                    numColor =
                        dark ? AppColors.amber200 : AppColors.amber900;
                    numWeight = FontWeight.w600;
                  } else if (isToday) {
                    cellBg = dark ? theme.todayDarkBg : theme.todayLightBg;
                    cellBorder = Border.all(
                      color: dark
                          ? theme.todayDarkBorder
                          : theme.todayLightBorder,
                      width: 1.0,
                    );
                    numColor =
                        dark ? theme.todayDarkText : theme.todayLightText;
                    numWeight = FontWeight.w600;
                  }

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: dayIdx < 6 ? 4.0 : 0.0),
                      child: SpringPressable(
                        onTap: () => c.selectDate(key),
                        child: Container(
                          height: 40.0,
                          decoration: BoxDecoration(
                            color: cellBg,
                            borderRadius: BorderRadius.circular(12.0),
                            border: cellBorder,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${cellDate.day}',
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: numWeight,
                                  color: numColor,
                                ),
                              ),
                              const SizedBox(height: 2.0),
                              SizedBox(
                                height: 4.0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(dots.length, (di) {
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        right: di < dots.length - 1 ? 2.0 : 0.0,
                                      ),
                                      child: Container(
                                        width: 4.0,
                                        height: 4.0,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isSelected
                                              ? theme.selectedDateText
                                              : dots[di],
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFestivalSpotlightCard({
    required bool dark,
    required Color frameBg,
    required Color frameBorder,
    required Color textPrimary,
    required Color mutedColor,
    required PanchangData panchang,
    required List<CalendarEvent> festivals,
  }) {
    final accentAmber = dark ? AppColors.amber400 : AppColors.amber600;
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.amber500.withValues(alpha: 0.15)
            : AppColors.amber50,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: dark
              ? AppColors.amber400.withValues(alpha: 0.35)
              : AppColors.amber300,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.sparkles, size: 14.0, color: accentAmber),
                    const SizedBox(width: 6.0),
                    Flexible(
                      child: Text(
                        'पर्व विशेष (${festivals.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          color: accentAmber,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              Text(
                '${panchang.lunarMonth} ${AppSymbols.midDot} वि.सं. ${panchang.vikramSamvat}',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 10.0,
                  fontWeight: FontWeight.w600,
                  color: mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6.0),
          ...List.generate(festivals.length, (i) {
            final fest = festivals[i];
            return Padding(
              padding:
                  EdgeInsets.only(bottom: i < festivals.length - 1 ? 6.0 : 0.0),
              child: SpringPressable(
                onTap: () => _openFestivalSheet(fest),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 8.0,
                  ),
                  decoration: BoxDecoration(
                    color: frameBg,
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: frameBorder, width: 1.0),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fest.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            Text(
                              '${fest.holidayType} ${AppSymbols.midDot} ${fest.location}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  TextStyle(fontSize: 10.0, color: mutedColor),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amber500.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(999.0),
                        ),
                        child: Text(
                          'Festival',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 10.0,
                            fontWeight: FontWeight.w600,
                            color: dark
                                ? AppColors.amber300
                                : AppColors.amber700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPanchangCard({
    required bool dark,
    required Color frameBg,
    required Color frameBorder,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color mutedColor,
    required PanchangData panchang,
    required bool isExpanded,
  }) {
    final bilingual = c.bilingualPanchang;
    final omColor = dark ? AppColors.amber400 : AppColors.amber600;

    Widget metricBox(String label, String val, {Color? valColor}) {
      return Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: frameBg,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: frameBorder, width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.0,
                fontWeight: FontWeight.w600,
                color: mutedColor,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              val,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.w600,
                color: valColor ?? textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.amber500.withValues(alpha: 0.10)
            : AppColors.amber50.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: dark
              ? AppColors.amber500.withValues(alpha: 0.25)
              : AppColors.amber200,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SpringPressable(
                  onTap: c.togglePanchangExpanded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6.0,
                        runSpacing: 4.0,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${AppSymbols.om} भारतीय पंचांग',
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                              color: omColor,
                            ),
                          ),
                          Text(
                            '${AppSymbols.midDot} ${panchang.cityLabel} ${AppSymbols.midDot} ${panchang.lunarMonth} (${panchang.paksha}) ${AppSymbols.midDot} वि.सं. ${panchang.vikramSamvat}',
                            style: TextStyle(
                              fontSize: 10.0,
                              color: mutedColor,
                            ),
                          ),
                          if (panchang.isVrat)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.0,
                                vertical: 2.0,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.rose500.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(999.0),
                              ),
                              child: Text(
                                panchang.vratLabel,
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 9.0,
                                  fontWeight: FontWeight.w700,
                                  color: dark
                                      ? AppColors.rose400
                                      : AppColors.rose600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3.0),
                      Text(
                        '${bilingual ? 'तिथि (Tithi): ' : 'तिथि: '}${panchang.tithi} ${AppSymbols.midDot} ${bilingual ? 'नक्षत्र (Nakshatra): ' : 'नक्षत्र: '}${panchang.nakshatra} ${AppSymbols.midDot} ${bilingual ? 'राहु काल (Rahu Kaal): ' : 'राहु काल: '}${panchang.rahuKaal}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.0, color: mutedColor),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6.0),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SpringPressable(
                    onTap: c.toggleBilingualPanchang,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 3.0,
                      ),
                      decoration: BoxDecoration(
                        color: frameBg,
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(color: frameBorder, width: 1.0),
                      ),
                      child: Text(
                        bilingual ? 'हिं + EN' : 'हिंदी',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 10.0,
                          fontWeight: FontWeight.w600,
                          color: mutedColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4.0),
                  SpringPressable(
                    onTap: c.togglePanchangExpanded,
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        isExpanded
                            ? LucideIcons.chevronUp
                            : LucideIcons.chevronDown,
                        size: 16.0,
                        color: mutedColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (isExpanded) ...[
            const SizedBox(height: 10.0),
            Container(
              padding: const EdgeInsets.only(top: 10.0),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.amber500.withValues(alpha: 0.20),
                    width: 1.0,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: metricBox(
                            bilingual ? 'तिथि · TITHI' : 'तिथि',
                            panchang.tithi,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Expanded(
                          child: metricBox(
                            bilingual ? 'नक्षत्र · NAKSHATRA' : 'नक्षत्र',
                            panchang.nakshatra,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: metricBox(
                            bilingual ? 'योग · YOGA' : 'योग',
                            panchang.yoga,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Expanded(
                          child: metricBox(
                            bilingual ? 'करण · KARANA' : 'करण',
                            panchang.karana,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: metricBox(
                            bilingual
                                ? 'सूर्योदय / सूर्यास्त · SUN'
                                : 'सूर्योदय / सूर्यास्त',
                            '${panchang.sunrise} ${AppSymbols.midDot} ${panchang.sunset}',
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Expanded(
                          child: metricBox(
                            bilingual
                                ? 'अभिजीत मुहूर्त · ABHIJIT'
                                : 'अभिजीत मुहूर्त',
                            panchang.abhijitMuhurat,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: metricBox(
                            bilingual ? 'राहु काल · Rahu' : 'राहु काल',
                            panchang.rahuKaal,
                            valColor:
                                dark ? AppColors.rose400 : AppColors.rose600,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Expanded(
                          child: metricBox(
                            bilingual ? 'गुलिक काल · Gulika' : 'गुलिक काल',
                            panchang.gulikaKaal,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Expanded(
                          child: metricBox(
                            bilingual ? 'यमगंड · Yamaganda' : 'यमगंड काल',
                            panchang.yamaganda,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (panchang.choghadiyaSlots.isNotEmpty) ...[
                    const SizedBox(height: 8.0),
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: frameBg,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: frameBorder, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bilingual
                                ? 'प्रातः चौघड़िया · DAY CHOGHADIYA'
                                : 'प्रातः चौघड़िया',
                            style: TextStyle(
                              fontSize: 9.0,
                              fontWeight: FontWeight.w700,
                              color: mutedColor,
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          ...List.generate(
                            (panchang.choghadiyaSlots.length / 2).ceil(),
                            (rowIdx) {
                              final firstIdx = rowIdx * 2;
                              final secondIdx = firstIdx + 1;
                              Widget slotTile(ChoghadiyaSlot slot) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                    vertical: 5.0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cardBg,
                                    borderRadius: BorderRadius.circular(8.0),
                                    border: Border.all(
                                      color: cardBorder,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          bilingual
                                              ? '${slot.hiName} (${slot.enName})'
                                              : slot.hiName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10.0,
                                            fontWeight: FontWeight.w600,
                                            color: textPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4.0),
                                      Text(
                                        slot.window,
                                        maxLines: 1,
                                        softWrap: false,
                                        style: TextStyle(
                                          fontSize: 9.0,
                                          color: mutedColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: rowIdx == 0 ? 4.0 : 0.0,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: slotTile(
                                        panchang.choghadiyaSlots[firstIdx],
                                      ),
                                    ),
                                    const SizedBox(width: 4.0),
                                    Expanded(
                                      child: secondIdx <
                                              panchang.choghadiyaSlots.length
                                          ? slotTile(
                                              panchang
                                                  .choghadiyaSlots[secondIdx],
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDayAgendaCard({
    required AppThemeConfig theme,
    required bool dark,
    required Color frameBg,
    required Color frameBorder,
    required Color cardBg,
    required Color cardBorder,
    required Color textPrimary,
    required Color mutedColor,
  }) {
    final dayEvents = c.selectedDayEvents;
    final nextFest = c.nextFestival;

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: cardBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (Navigator.of(context).canPop()) ...[
                SpringPressable(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32.0,
                    height: 32.0,
                    decoration: BoxDecoration(
                      color: frameBg,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: frameBorder, width: 1.0),
                    ),
                    child: Center(
                      child: Icon(
                        LucideIcons.arrowLeft,
                        size: 16.0,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.selectedDateHeading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      '${dayEvents.length} ${dayEvents.length == 1 ? 'item' : 'items'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.0, color: mutedColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              SpringPressable(
                onTap: () => _openEventEditor(initialDateKey: c.selectedDateKey),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: theme.ctaBg,
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.plus, size: 14.0, color: theme.ctaText),
                      const SizedBox(width: 4.0),
                      Text(
                        'Add Event',
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: theme.ctaText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          if (dayEvents.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 20.0,
              ),
              child: Column(
                children: [
                  Text(
                    'No events scheduled for this day',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    'Add a task or reminder, or jump to the next upcoming Indian festival.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.0, color: mutedColor),
                  ),
                  const SizedBox(height: 12.0),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    alignment: WrapAlignment.center,
                    children: [
                      SpringPressable(
                        onTap: () =>
                            _openEventEditor(initialDateKey: c.selectedDateKey),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 6.0,
                          ),
                          decoration: BoxDecoration(
                            color: theme.ctaBg,
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.plus,
                                size: 14.0,
                                color: theme.ctaText,
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                'Add Event',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                  color: theme.ctaText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (nextFest != null)
                        SpringPressable(
                          onTap: () =>
                              c.selectDate(nextFest.date, shouldCenter: true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 6.0,
                            ),
                            decoration: BoxDecoration(
                              color: frameBg,
                              borderRadius: BorderRadius.circular(12.0),
                              border:
                                  Border.all(color: frameBorder, width: 1.0),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.sparkles,
                                  size: 14.0,
                                  color: AppColors.amber500,
                                ),
                                const SizedBox(width: 4.0),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 185.0),
                                  child: Text(
                                    'Next: ${nextFest.title} (${nextFest.date})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w600,
                                      color: mutedColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            )
          else
            Column(
              children: List.generate(dayEvents.length, (i) {
                final evt = dayEvents[i];
                final tag = getColorTag(evt.colorId);
                final cat = kCategories[evt.category] ?? kCategories['Work']!;
                final isFest = evt.category == 'Festival';

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: i < dayEvents.length - 1 ? 8.0 : 0.0,
                  ),
                  child: SpringPressable(
                    onTap: () => _openEventEditor(existing: evt),
                    child: Container(
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: isFest
                            ? (dark
                                ? AppColors.amber500.withValues(alpha: 0.10)
                                : AppColors.amber50)
                            : frameBg,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(
                          color: isFest
                              ? (dark
                                  ? AppColors.amber400.withValues(alpha: 0.35)
                                  : AppColors.amber300)
                              : frameBorder,
                          width: 1.0,
                        ),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              width: 4.0,
                              decoration: BoxDecoration(
                                color: isFest ? AppColors.amber400 : tag.bar,
                                borderRadius: BorderRadius.circular(999.0),
                              ),
                            ),
                            const SizedBox(width: 10.0),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          evt.title,
                                          style: TextStyle(
                                            fontSize: 12.0,
                                            fontWeight: FontWeight.w600,
                                            height: 1.3,
                                            decoration: evt.completed
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: evt.completed
                                                ? mutedColor
                                                : textPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8.0),
                                      SpringPressable(
                                        onTap: () => c.toggleComplete(evt.id),
                                        child: Padding(
                                          padding: const EdgeInsets.all(2.0),
                                          child: Icon(
                                            evt.completed
                                                ? LucideIcons.circleCheck
                                                : LucideIcons.circle,
                                            size: 16.0,
                                            color: evt.completed
                                                ? AppColors.emerald500
                                                : mutedColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4.0),
                                  Wrap(
                                    spacing: 10.0,
                                    runSpacing: 4.0,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            LucideIcons.clock,
                                            size: 12.0,
                                            color: mutedColor,
                                          ),
                                          const SizedBox(width: 4.0),
                                          Text(
                                            '${formatTime12h(evt.startTime)} ${AppSymbols.enDash} ${formatTime12h(evt.endTime)}',
                                            style: TextStyle(
                                              fontSize: 11.0,
                                              color: mutedColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (evt.location.isNotEmpty)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              LucideIcons.mapPin,
                                              size: 12.0,
                                              color: mutedColor,
                                            ),
                                            const SizedBox(width: 4.0),
                                            ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                maxWidth: 140.0,
                                              ),
                                              child: Text(
                                                evt.location,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11.0,
                                                  color: mutedColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6.0),
                                  Wrap(
                                    spacing: 6.0,
                                    runSpacing: 4.0,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0,
                                          vertical: 2.0,
                                        ),
                                        decoration: BoxDecoration(
                                          color: dark
                                              ? cat.badgeDarkBg
                                              : cat.badgeLightBg,
                                          borderRadius:
                                              BorderRadius.circular(999.0),
                                          border: Border.all(
                                            color: dark
                                                ? cat.badgeDarkBorder
                                                : cat.badgeLightBorder,
                                            width: 1.0,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 6.0,
                                              height: 6.0,
                                              decoration: BoxDecoration(
                                                color: cat.dot,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 4.0),
                                            Text(
                                              cat.label,
                                              maxLines: 1,
                                              softWrap: false,
                                              style: TextStyle(
                                                fontSize: 10.0,
                                                fontWeight: FontWeight.w600,
                                                color: dark
                                                    ? cat.badgeDarkText
                                                    : cat.badgeLightText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (evt.recurrence != 'none')
                                        Text(
                                          '${AppSymbols.midDot} Repeats ${evt.recurrence == 'weekly' && evt.repeatWeekdays.isNotEmpty ? formatSelectedWeekdaysSummary(evt.repeatWeekdays) : evt.recurrence}',
                                          style: TextStyle(
                                            fontSize: 10.0,
                                            fontWeight: FontWeight.w500,
                                            color: mutedColor,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // 3. Permanently Fixed Bottom Navigation Bar
  // --------------------------------------------------------------------------
  Widget _buildBottomNavigationBar({
    required AppThemeConfig theme,
    required bool dark,
    required Color frameBg,
    required Color borderColor,
    required Color mutedColor,
  }) {
    final accent = dark ? theme.accentDark : theme.accentLight;

    Widget navItem({
      required String id,
      required IconData icon,
      required String label,
      required VoidCallback onTap,
    }) {
      final active = c.activeTab == id;
      return Expanded(
        child: SpringPressable(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            decoration: BoxDecoration(
              color: active ? theme.softBg : Colors.transparent,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16.0, color: active ? accent : mutedColor),
                const SizedBox(height: 2.0),
                Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 10.0,
                    fontWeight: FontWeight.w600,
                    color: active ? accent : mutedColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: frameBg,
        border: Border(top: BorderSide(color: borderColor, width: 1.0)),
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
          child: Row(
            children: [
              navItem(
                id: 'day',
                icon: LucideIcons.list,
                label: 'Day',
                onTap: () => c.setViewAndTab('day', 'day'),
              ),
              const SizedBox(width: 4.0),
              navItem(
                id: 'month',
                icon: LucideIcons.calendar,
                label: 'Month',
                onTap: () => c.setViewAndTab('month', 'month'),
              ),
              const SizedBox(width: 4.0),
              navItem(
                id: 'timeline',
                icon: LucideIcons.clock,
                label: 'Timeline',
                onTap: () => c.setActiveTabOnly('timeline'),
              ),
              const SizedBox(width: 4.0),
              navItem(
                id: 'panchang',
                icon: LucideIcons.sparkles,
                label: 'Panchang',
                onTap: () => c.setActiveTabOnly('panchang'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// Sheet 1: Preferences Modal Sheet
// ============================================================================
class PreferencesSheet extends StatefulWidget {
  final CalendarController controller;

  const PreferencesSheet({super.key, required this.controller});

  @override
  State<PreferencesSheet> createState() => _PreferencesSheetState();
}

class _PreferencesSheetState extends State<PreferencesSheet> {
  late final TextEditingController _latController;
  late final TextEditingController _lngController;

  CalendarController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _latController = TextEditingController(text: c.customLat);
    _lngController = TextEditingController(text: c.customLng);
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final sheet = c.activeTheme.sheet(c.darkMode);
        final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.85;
        final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 430.0,
              maxHeight: maxSheetHeight,
            ),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: sheet.panelBg,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24.0)),
                border: Border.all(color: sheet.panelBorder, width: 2.0),
              ),
              child: SafeArea(
                top: false,
                bottom: true,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Preferences',
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.w700,
                                    color: sheet.panelText,
                                  ),
                                ),
                                Text(
                                  'Theme palette, mode, Panchang location & search',
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    color: sheet.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SpringPressable(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: const EdgeInsets.all(6.0),
                              decoration: BoxDecoration(
                                color: sheet.cardBg,
                                borderRadius: BorderRadius.circular(12.0),
                                border: Border.all(
                                  color: sheet.cardBorder,
                                  width: 1.0,
                                ),
                              ),
                              child: Icon(
                                LucideIcons.x,
                                size: 16.0,
                                color: sheet.panelText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14.0),

                      // Search Jump Button
                      SpringPressable(
                        onTap: () {
                          Navigator.of(context).pop();
                          c.setActiveTabOnly('search');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 10.0,
                          ),
                          decoration: BoxDecoration(
                            color: sheet.cardBg,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(
                              color: sheet.cardBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.search,
                                size: 16.0,
                                color: sheet.accentText,
                              ),
                              const SizedBox(width: 8.0),
                              Expanded(
                                child: Text(
                                  'Search Events & Festivals (2020${AppSymbols.enDash}2050)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.panelText,
                                  ),
                                ),
                              ),
                              Icon(
                                LucideIcons.chevronRight,
                                size: 16.0,
                                color: sheet.mutedText,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12.0),

                      // Light / Dark Mode Switcher
                      Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: sheet.cardBg,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: sheet.cardBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Appearance',
                                    style: TextStyle(
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.w700,
                                      color: sheet.panelText,
                                    ),
                                  ),
                                  Text(
                                    'Light or Dark mode',
                                    style: TextStyle(
                                      fontSize: 10.0,
                                      color: sheet.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SpringPressable(
                                  onTap: () => c.setDarkMode(false),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0,
                                      vertical: 5.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: !c.darkMode
                                          ? sheet.ctaBg
                                          : sheet.fieldBg,
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.sun,
                                          size: 12.0,
                                          color: !c.darkMode
                                              ? sheet.ctaText
                                              : sheet.mutedText,
                                        ),
                                        const SizedBox(width: 4.0),
                                        Text(
                                          'Light',
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w600,
                                            color: !c.darkMode
                                                ? sheet.ctaText
                                                : sheet.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4.0),
                                SpringPressable(
                                  onTap: () => c.setDarkMode(true),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0,
                                      vertical: 5.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.darkMode
                                          ? sheet.ctaBg
                                          : sheet.fieldBg,
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.moon,
                                          size: 12.0,
                                          color: c.darkMode
                                              ? sheet.ctaText
                                              : sheet.mutedText,
                                        ),
                                        const SizedBox(width: 4.0),
                                        Text(
                                          'Dark',
                                          style: TextStyle(
                                            fontSize: 11.0,
                                            fontWeight: FontWeight.w600,
                                            color: c.darkMode
                                                ? sheet.ctaText
                                                : sheet.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12.0),

                      // Color Theme Selector
                      Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: sheet.cardBg,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: sheet.cardBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Color Theme',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                                color: sheet.panelText,
                              ),
                            ),
                            const SizedBox(height: 8.0),
                            ...List.generate(
                              (kAppThemes.length / 2).ceil(),
                              (rowIdx) {
                                final themeList = kAppThemes.values.toList();
                                final first = themeList[rowIdx * 2];
                                final second = (rowIdx * 2 + 1 < themeList.length)
                                    ? themeList[rowIdx * 2 + 1]
                                    : null;

                                Widget themeBtn(AppThemeConfig t) {
                                  final selected = c.themeId == t.id;
                                  return SpringPressable(
                                    onTap: () => c.setThemeId(t.id),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12.0,
                                        vertical: 8.0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? sheet.fieldBg
                                            : sheet.panelBg,
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        border: Border.all(
                                          color: selected
                                              ? sheet.ctaBg
                                              : sheet.cardBorder,
                                          width: 1.2,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 12.0,
                                                height: 12.0,
                                                decoration: BoxDecoration(
                                                  color: t.swatch,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 8.0),
                                              Text(
                                                t.label,
                                                style: TextStyle(
                                                  fontSize: 12.0,
                                                  fontWeight: FontWeight.w600,
                                                  color: selected
                                                      ? sheet.panelText
                                                      : sheet.mutedText,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (selected)
                                            Icon(
                                              LucideIcons.check,
                                              size: 14.0,
                                              color: sheet.accentText,
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: rowIdx < 2 ? 6.0 : 0.0,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(child: themeBtn(first)),
                                      const SizedBox(width: 6.0),
                                      Expanded(
                                        child: second != null
                                            ? themeBtn(second)
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12.0),

                      // Panchang City & Preference Checkboxes
                      Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: sheet.cardBg,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: sheet.cardBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Panchang City',
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.panelText,
                                  ),
                                ),
                                AppFloatingDropdown<String>(
                                  value: c.cityId,
                                  items: kCities
                                      .map(
                                        (city) => AppDropdownItem(
                                          value: city.id,
                                          label:
                                              '${city.hi} ${AppSymbols.midDot} ${city.label}',
                                        ),
                                      )
                                      .toList(),
                                  onChanged: c.setCityId,
                                  fieldBg: sheet.fieldBg,
                                  fieldBorder: sheet.fieldBorder,
                                  fieldText: sheet.fieldText,
                                  menuBg: sheet.fieldBg,
                                  menuBorder: sheet.fieldBorder,
                                  activeItemBg: sheet.ctaBg,
                                  activeItemText: sheet.ctaText,
                                  mutedText: sheet.mutedText,
                                  minMenuWidth: 185.0,
                                ),
                              ],
                            ),
                            if (c.cityId == 'custom') ...[
                              const SizedBox(height: 10.0),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Latitude (${AppSymbols.degree}N)',
                                          style: TextStyle(
                                            fontSize: 10.0,
                                            fontWeight: FontWeight.w600,
                                            color: sheet.mutedText,
                                          ),
                                        ),
                                        const SizedBox(height: 4.0),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10.0,
                                            vertical: 7.0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: sheet.fieldBg,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            border: Border.all(
                                              color: sheet.fieldBorder,
                                              width: 1.0,
                                            ),
                                          ),
                                          child: TextField(
                                            controller: _latController,
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                              decimal: true,
                                              signed: true,
                                            ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'[-0-9.]'),
                                              ),
                                            ],
                                            onChanged: (v) =>
                                                c.setCustomCoords(lat: v),
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              color: sheet.fieldText,
                                            ),
                                            decoration:
                                                const InputDecoration.collapsed(
                                              hintText: '28.6139',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Longitude (${AppSymbols.degree}E)',
                                          style: TextStyle(
                                            fontSize: 10.0,
                                            fontWeight: FontWeight.w600,
                                            color: sheet.mutedText,
                                          ),
                                        ),
                                        const SizedBox(height: 4.0),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10.0,
                                            vertical: 7.0,
                                          ),
                                          decoration: BoxDecoration(
                                            color: sheet.fieldBg,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            border: Border.all(
                                              color: sheet.fieldBorder,
                                              width: 1.0,
                                            ),
                                          ),
                                          child: TextField(
                                            controller: _lngController,
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                              decimal: true,
                                              signed: true,
                                            ),
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'[-0-9.]'),
                                              ),
                                            ],
                                            onChanged: (v) =>
                                                c.setCustomCoords(lng: v),
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              color: sheet.fieldText,
                                            ),
                                            decoration:
                                                const InputDecoration.collapsed(
                                              hintText: '77.2090',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 10.0),
                            _buildCustomCheckboxRow(
                              sheet: sheet,
                              label: 'Show Indian Panchang Card',
                              value: c.showPanchang,
                              onChanged: c.setShowPanchang,
                            ),
                            const SizedBox(height: 8.0),
                            _buildCustomCheckboxRow(
                              sheet: sheet,
                              label: 'Bilingual Panchang (हिंदी + English)',
                              value: c.bilingualPanchang,
                              onChanged: c.setBilingualPanchang,
                            ),
                            const SizedBox(height: 8.0),
                            _buildCustomCheckboxRow(
                              sheet: sheet,
                              label: 'Hide Completed Events',
                              value: c.hideCompleted,
                              onChanged: c.setHideCompleted,
                            ),
                            const SizedBox(height: 10.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Default Category',
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.panelText,
                                  ),
                                ),
                                AppFloatingDropdown<String>(
                                  value: c.defaultCategory,
                                  items: kCategories.keys
                                      .map(
                                        (catKey) => AppDropdownItem(
                                          value: catKey,
                                          label: catKey,
                                        ),
                                      )
                                      .toList(),
                                  onChanged: c.setDefaultCategory,
                                  fieldBg: sheet.fieldBg,
                                  fieldBorder: sheet.fieldBorder,
                                  fieldText: sheet.fieldText,
                                  menuBg: sheet.fieldBg,
                                  menuBorder: sheet.fieldBorder,
                                  activeItemBg: sheet.ctaBg,
                                  activeItemText: sheet.ctaText,
                                  mutedText: sheet.mutedText,
                                  minMenuWidth: 130.0,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12.0),

                      // Reset Preferences Button
                      SpringPressable(
                        onTap: () {
                          c.resetPreferences();
                          _latController.text = c.customLat;
                          _lngController.text = c.customLng;
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9.0),
                          decoration: BoxDecoration(
                            color: sheet.cardBg,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: sheet.cardBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                LucideIcons.rotateCcw,
                                size: 14.0,
                                color: sheet.panelText,
                              ),
                              const SizedBox(width: 6.0),
                              Text(
                                'Reset Preferences',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                  color: sheet.panelText,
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
            ),
          ),
        );
      },
    );
  }

  Widget _buildCustomCheckboxRow({
    required HardSheetPalette sheet,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SpringPressable(
      pressedScale: 0.98,
      onTap: () => onChanged(!value),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.w600,
                color: sheet.panelText,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 18.0,
            height: 18.0,
            decoration: BoxDecoration(
              color: value ? sheet.ctaBg : sheet.fieldBg,
              borderRadius: BorderRadius.circular(5.0),
              border: Border.all(
                color: value ? sheet.ctaBg : sheet.fieldBorder,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: value
                ? Icon(LucideIcons.check, size: 12.0, color: sheet.ctaText)
                : null,
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Sheet 2: Read-Only Indian Festival Details Bottom Sheet
// ============================================================================
class FestivalInfoSheet extends StatelessWidget {
  final CalendarController controller;
  final CalendarEvent festival;

  const FestivalInfoSheet({
    super.key,
    required this.controller,
    required this.festival,
  });

  @override
  Widget build(BuildContext context) {
    final sheet = controller.activeTheme.sheet(controller.darkMode);
    final panchang = controller.panchang;

    Widget infoLine(String keyLabel, String valText) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6.0),
        child: RichText(
          text: TextSpan(
            style: TextStyle(fontSize: 12.0, color: sheet.panelText),
            children: [
              TextSpan(
                text: '$keyLabel: ',
                style: TextStyle(color: sheet.mutedText),
              ),
              TextSpan(
                text: valText,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 430.0,
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: sheet.panelBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
          border: Border.all(color: sheet.panelBorder, width: 2.0),
        ),
        child: SafeArea(
          top: false,
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                              vertical: 3.0,
                            ),
                            decoration: BoxDecoration(
                              color: sheet.cardBg,
                              borderRadius: BorderRadius.circular(999.0),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.sparkles,
                                  size: 12.0,
                                  color: sheet.accentText,
                                ),
                                const SizedBox(width: 4.0),
                                Text(
                                  'Indian Festival (Read-Only)',
                                  style: TextStyle(
                                    fontSize: 10.0,
                                    fontWeight: FontWeight.w700,
                                    color: sheet.accentText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            festival.title,
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w700,
                              color: sheet.panelText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SpringPressable(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(6.0),
                        decoration: BoxDecoration(
                          color: sheet.cardBg,
                          borderRadius: BorderRadius.circular(12.0),
                          border:
                              Border.all(color: sheet.cardBorder, width: 1.0),
                        ),
                        child: Icon(
                          LucideIcons.x,
                          size: 16.0,
                          color: sheet.panelText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: sheet.cardBg,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: sheet.cardBorder, width: 1.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      infoLine('Date', festival.date),
                      infoLine(
                        'Region',
                        festival.location.isNotEmpty
                            ? festival.location
                            : 'India',
                      ),
                      if (festival.holidayType.isNotEmpty)
                        infoLine(
                          'Observance / Muhurat',
                          festival.holidayType,
                        ),
                      infoLine(
                        'पंचांग',
                        '${panchang.lunarMonth} (${panchang.paksha}) ${AppSymbols.midDot} ${panchang.tithi} ${AppSymbols.midDot} वि.सं. ${panchang.vikramSamvat}',
                      ),
                      Padding(
                        padding: EdgeInsets.zero,
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 12.0,
                              color: sheet.panelText,
                            ),
                            children: [
                              TextSpan(
                                text: 'Details: ',
                                style: TextStyle(color: sheet.mutedText),
                              ),
                              TextSpan(
                                text: festival.notes.isNotEmpty
                                    ? festival.notes
                                    : 'Indian Festival',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12.0),
                SpringPressable(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: sheet.ctaBg,
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: sheet.ctaText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// Sheet 3: Create / Edit Event Bottom Sheet (with Date/Time Pickers & Weekday Checkboxes)
// ============================================================================
class EventEditorSheet extends StatefulWidget {
  final CalendarController controller;
  final CalendarEvent? existingEvent;
  final String initialDateKey;

  const EventEditorSheet({
    super.key,
    required this.controller,
    this.existingEvent,
    required this.initialDateKey,
  });

  @override
  State<EventEditorSheet> createState() => _EventEditorSheetState();
}

class _EventEditorSheetState extends State<EventEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;

  late String _dateInput;
  late String _startInput;
  late String _endInput;
  late String _categoryInput;
  late String _colorInput;
  late String _recurrenceInput;
  late List<int> _repeatWeekdays;
  late String _reminderInput;
  String _formError = '';

  CalendarController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    final evt = widget.existingEvent;
    final baseDateKey = evt?.date ?? widget.initialDateKey;
    final targetDate = parseDateKey(baseDateKey);

    _titleController = TextEditingController(text: evt?.title ?? '');
    _locationController = TextEditingController(text: evt?.location ?? '');
    _notesController = TextEditingController(text: evt?.notes ?? '');

    _dateInput = baseDateKey;
    _startInput = evt?.startTime ?? '09:00';
    _endInput = evt?.endTime ?? '10:00';
    _categoryInput = evt?.category ??
        (c.selectedCategory != 'All' ? c.selectedCategory : c.defaultCategory);
    _colorInput = evt?.colorId ?? 'indigo';
    _recurrenceInput = evt?.recurrence ?? 'none';
    _repeatWeekdays =
        (evt != null && evt.repeatWeekdays.isNotEmpty)
            ? List<int>.from(evt.repeatWeekdays)
            : [jsWeekday(targetDate)];
    _reminderInput = evt?.reminder ?? '15m';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  List<CalendarEvent> get _overlappingEvents {
    final sStart = timeToMinutes(_startInput);
    final sEnd = timeToMinutes(_endInput);
    if (sEnd <= sStart) return const [];
    return c.events.where((evt) {
      if (evt.id == widget.existingEvent?.id ||
          evt.date != _dateInput ||
          evt.category == 'Festival') {
        return false;
      }
      final eStart = timeToMinutes(evt.startTime);
      final eEnd = timeToMinutes(evt.endTime);
      return sStart < eEnd && sEnd > eStart;
    }).toList();
  }

  List<String> get _upcomingRepeatDatesPreview {
    if (_recurrenceInput == 'none') return const [];
    final baseDate = parseDateKey(_dateInput);
    final activeWeekdays =
        _repeatWeekdays.isNotEmpty ? _repeatWeekdays : [jsWeekday(baseDate)];
    final List<String> matched = [];

    for (int offset = 1; offset <= 28 && matched.length < 4; offset++) {
      final candidate = addDaysSafe(baseDate, offset);
      if (candidate.year > 2050) break;
      final dow = jsWeekday(candidate);
      bool matches = false;
      if (_recurrenceInput == 'daily') {
        matches = true;
      } else if (_recurrenceInput == 'weekdays') {
        matches = dow >= 1 && dow <= 5;
      } else if (_recurrenceInput == 'weekly') {
        matches = activeWeekdays.contains(dow);
      } else if (_recurrenceInput == 'monthly') {
        matches = candidate.day == baseDate.day;
      } else if (_recurrenceInput == 'yearly') {
        matches = candidate.month == baseDate.month &&
            candidate.day == baseDate.day;
      }
      if (matches) {
        matched.add(DateFormat('E, MMM d').format(candidate));
      }
    }
    return matched;
  }

  Future<void> _pickDate() async {
    final initial = parseDateKey(_dateInput);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(2050, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _dateInput = toDateKey(picked);
      });
    }
  }

  Future<void> _pickTime({required bool isStart}) async {
    final raw = isStart ? _startInput : _endInput;
    final parts = raw.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null && mounted) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (isStart) {
          _startInput = formatted;
        } else {
          _endInput = formatted;
        }
        _formError = '';
      });
    }
  }

  void _applyTemplate(QuickTemplate tpl) {
    setState(() {
      _titleController.text = tpl.title;
      _startInput = tpl.start;
      _endInput = tpl.end;
      _categoryInput = tpl.category;
      _colorInput = tpl.colorId;
      _formError = '';
    });
  }

  void _toggleRepeatWeekday(int dow) {
    setState(() {
      if (_repeatWeekdays.contains(dow)) {
        _repeatWeekdays = _repeatWeekdays.where((d) => d != dow).toList();
      } else {
        _repeatWeekdays = [..._repeatWeekdays, dow]..sort();
      }
    });
  }

  void _handleSave() {
    final cleanTitle = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : 'Scheduled Event';
    if (timeToMinutes(_endInput) <= timeToMinutes(_startInput)) {
      setState(() {
        _formError = 'End time must be later than start time.';
      });
      return;
    }

    c.saveEvent(
      editingId: widget.existingEvent?.id,
      title: cleanTitle,
      date: _dateInput,
      startTime: _startInput,
      endTime: _endInput,
      category: _categoryInput,
      colorId: _colorInput,
      recurrence: _recurrenceInput,
      repeatWeekdays: _repeatWeekdays,
      reminder: _reminderInput,
      location: _locationController.text.trim(),
      notes: _notesController.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final sheet = c.activeTheme.sheet(c.darkMode);
    final editingId = widget.existingEvent?.id;
    final recurrenceOptions =
        buildRecurrenceOptionsForDate(_dateInput, _repeatWeekdays);
    final selectedRecurrenceMeta = recurrenceOptions.firstWhere(
      (opt) => opt.id == _recurrenceInput,
      orElse: () => recurrenceOptions.first,
    );
    final overlaps = _overlappingEvents;
    final previewDates = _upcomingRepeatDatesPreview;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 430.0,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: sheet.panelBg,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24.0)),
            border: Border.all(color: sheet.panelBorder, width: 2.0),
          ),
          child: SafeArea(
            top: false,
            bottom: true,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        editingId != null ? 'Edit Event' : 'New Event',
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                          color: sheet.panelText,
                        ),
                      ),
                      SpringPressable(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(6.0),
                          decoration: BoxDecoration(
                            color: sheet.cardBg,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: sheet.cardBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Icon(
                            LucideIcons.x,
                            size: 16.0,
                            color: sheet.panelText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),

                  // Quick Templates (only when creating new event)
                  if (editingId == null) ...[
                    Text(
                      'Quick Templates',
                      style: TextStyle(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w600,
                        color: sheet.mutedText,
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    Wrap(
                      spacing: 6.0,
                      runSpacing: 6.0,
                      children: kQuickTemplates.map((tpl) {
                        return SpringPressable(
                          onTap: () => _applyTemplate(tpl),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 5.0,
                            ),
                            decoration: BoxDecoration(
                              color: sheet.cardBg,
                              borderRadius: BorderRadius.circular(8.0),
                              border: Border.all(
                                color: sheet.cardBorder,
                                width: 1.0,
                              ),
                            ),
                            child: Text(
                              tpl.label,
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.panelText,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12.0),
                  ],

                  if (_formError.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.red800,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Text(
                        _formError,
                        style: const TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.red50,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                  ],

                  if (overlaps.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.amber800,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Text(
                        'Overlap warning: clashes with "${overlaps.first.title}" (${formatTime12h(overlaps.first.startTime)} ${AppSymbols.enDash} ${formatTime12h(overlaps.first.endTime)}).',
                        style: const TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.amber50,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                  ],

                  // Title
                  Text(
                    'Title',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: sheet.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 9.0,
                    ),
                    decoration: BoxDecoration(
                      color: sheet.fieldBg,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: sheet.fieldBorder, width: 1.0),
                    ),
                    child: TextField(
                      controller: _titleController,
                      autofocus: true,
                      style: TextStyle(fontSize: 12.0, color: sheet.fieldText),
                      decoration: InputDecoration.collapsed(
                        hintText: 'Event title',
                        hintStyle: TextStyle(
                          fontSize: 12.0,
                          color: sheet.mutedText.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  // Date, Start Time, End Time Row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Date',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.mutedText,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            SpringPressable(
                              onTap: _pickDate,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 9.0,
                                ),
                                decoration: BoxDecoration(
                                  color: sheet.fieldBg,
                                  borderRadius: BorderRadius.circular(12.0),
                                  border: Border.all(
                                    color: sheet.fieldBorder,
                                    width: 1.0,
                                  ),
                                ),
                                child: Text(
                                  _dateInput,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.fieldText,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Start',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.mutedText,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            SpringPressable(
                              onTap: () => _pickTime(isStart: true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 9.0,
                                ),
                                decoration: BoxDecoration(
                                  color: sheet.fieldBg,
                                  borderRadius: BorderRadius.circular(12.0),
                                  border: Border.all(
                                    color: sheet.fieldBorder,
                                    width: 1.0,
                                  ),
                                ),
                                child: Text(
                                  formatTime12h(_startInput),
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.fieldText,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'End',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.mutedText,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            SpringPressable(
                              onTap: () => _pickTime(isStart: false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 9.0,
                                ),
                                decoration: BoxDecoration(
                                  color: sheet.fieldBg,
                                  borderRadius: BorderRadius.circular(12.0),
                                  border: Border.all(
                                    color: sheet.fieldBorder,
                                    width: 1.0,
                                  ),
                                ),
                                child: Text(
                                  formatTime12h(_endInput),
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: sheet.fieldText,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),

                  // Repeat & Reminder Floating Dropdowns
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Repeat',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.mutedText,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            AppFloatingDropdown<String>(
                              value: _recurrenceInput,
                              items: recurrenceOptions
                                  .map(
                                    (opt) => AppDropdownItem(
                                      value: opt.id,
                                      label: opt.label,
                                    ),
                                  )
                                  .toList(),
                              onChanged: (nextMode) {
                                setState(() {
                                  _recurrenceInput = nextMode;
                                  if (nextMode == 'weekly' &&
                                      _repeatWeekdays.isEmpty) {
                                    _repeatWeekdays = [
                                      jsWeekday(parseDateKey(_dateInput)),
                                    ];
                                  }
                                });
                              },
                              fieldBg: sheet.fieldBg,
                              fieldBorder: sheet.fieldBorder,
                              fieldText: sheet.fieldText,
                              menuBg: sheet.fieldBg,
                              menuBorder: sheet.fieldBorder,
                              activeItemBg: sheet.ctaBg,
                              activeItemText: sheet.ctaText,
                              mutedText: sheet.mutedText,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                                vertical: 8.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reminder',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.mutedText,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            AppFloatingDropdown<String>(
                              value: _reminderInput,
                              items: kReminderOptions
                                  .map(
                                    (opt) => AppDropdownItem(
                                      value: opt.id,
                                      label: opt.label,
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                setState(() {
                                  _reminderInput = val;
                                });
                              },
                              fieldBg: sheet.fieldBg,
                              fieldBorder: sheet.fieldBorder,
                              fieldText: sheet.fieldText,
                              menuBg: sheet.fieldBg,
                              menuBorder: sheet.fieldBorder,
                              activeItemBg: sheet.ctaBg,
                              activeItemText: sheet.ctaText,
                              mutedText: sheet.mutedText,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                                vertical: 8.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Weekly Check / Uncheck Days of Week Panel
                  if (_recurrenceInput == 'weekly') ...[
                    const SizedBox(height: 10.0),
                    Container(
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: sheet.cardBg,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: sheet.cardBorder, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6.0,
                            runSpacing: 6.0,
                            children: [
                              Text(
                                'Check / Uncheck Days of Week',
                                style: TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w700,
                                  color: sheet.panelText,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _presetDayChip(
                                    sheet,
                                    'Mon${AppSymbols.enDash}Fri',
                                    () => setState(
                                      () => _repeatWeekdays = [1, 2, 3, 4, 5],
                                    ),
                                  ),
                                  const SizedBox(width: 4.0),
                                  _presetDayChip(
                                    sheet,
                                    'Weekends',
                                    () => setState(
                                      () => _repeatWeekdays = [0, 6],
                                    ),
                                  ),
                                  const SizedBox(width: 4.0),
                                  _presetDayChip(
                                    sheet,
                                    'All',
                                    () => setState(
                                      () => _repeatWeekdays = [
                                        0,
                                        1,
                                        2,
                                        3,
                                        4,
                                        5,
                                        6,
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8.0),
                          Row(
                            children: List.generate(kWeekdayItems.length, (i) {
                              final dayItem = kWeekdayItems[i];
                              final isChecked =
                                  _repeatWeekdays.contains(dayItem.dow);
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: i < kWeekdayItems.length - 1
                                        ? 4.0
                                        : 0.0,
                                  ),
                                  child: SpringPressable(
                                    onTap: () =>
                                        _toggleRepeatWeekday(dayItem.dow),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6.0,
                                        horizontal: 2.0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isChecked
                                            ? sheet.ctaBg
                                            : sheet.fieldBg,
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                        border: Border.all(
                                          color: isChecked
                                              ? sheet.ctaBg
                                              : sheet.cardBorder,
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 14.0,
                                            height: 14.0,
                                            decoration: BoxDecoration(
                                              color: isChecked
                                                  ? sheet.ctaText
                                                  : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(3.5),
                                              border: Border.all(
                                                color: isChecked
                                                    ? sheet.ctaText
                                                    : sheet.fieldBorder,
                                                width: 1.2,
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            child: isChecked
                                                ? Icon(
                                                    LucideIcons.check,
                                                    size: 10.0,
                                                    color: sheet.ctaBg,
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(height: 3.0),
                                          Text(
                                            dayItem.short,
                                            maxLines: 1,
                                            softWrap: false,
                                            style: TextStyle(
                                              fontSize: 10.0,
                                              fontWeight: FontWeight.w700,
                                              color: isChecked
                                                  ? sheet.ctaText
                                                  : sheet.panelText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 6.0),
                  Text(
                    selectedRecurrenceMeta.detail,
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w500,
                      color: sheet.mutedText,
                    ),
                  ),
                  if (previewDates.isNotEmpty) ...[
                    const SizedBox(height: 2.0),
                    Text(
                      'Next: ${previewDates.join(' ${AppSymbols.midDot} ')}',
                      style: TextStyle(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w500,
                        color: sheet.mutedText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12.0),

                  // Category Selector
                  Text(
                    'Category',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: sheet.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Wrap(
                    spacing: 6.0,
                    runSpacing: 6.0,
                    children: kCategories.keys.map((catKey) {
                      final isSelectedCat = _categoryInput == catKey;
                      return SpringPressable(
                        onTap: () => setState(() => _categoryInput = catKey),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 5.0,
                          ),
                          decoration: BoxDecoration(
                            color: isSelectedCat ? sheet.ctaBg : sheet.cardBg,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: isSelectedCat
                                  ? sheet.ctaBg
                                  : sheet.cardBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            catKey,
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: isSelectedCat
                                  ? sheet.ctaText
                                  : sheet.panelText,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12.0),

                  // Color Tag Swatches
                  Text(
                    'Color Tag',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: sheet.mutedText,
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Row(
                    children: kColorTags.map((tag) {
                      final active = _colorInput == tag.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: SpringPressable(
                          onTap: () => setState(() => _colorInput = tag.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            width: active ? 28.0 : 24.0,
                            height: active ? 28.0 : 24.0,
                            decoration: BoxDecoration(
                              color: tag.bar,
                              shape: BoxShape.circle,
                              border: active
                                  ? Border.all(
                                      color: AppColors.emerald500,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12.0),

                  // Location
                  Text(
                    'Location',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: sheet.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 9.0,
                    ),
                    decoration: BoxDecoration(
                      color: sheet.fieldBg,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: sheet.fieldBorder, width: 1.0),
                    ),
                    child: TextField(
                      controller: _locationController,
                      style: TextStyle(fontSize: 12.0, color: sheet.fieldText),
                      decoration: InputDecoration.collapsed(
                        hintText: 'Optional location',
                        hintStyle: TextStyle(
                          fontSize: 12.0,
                          color: sheet.mutedText.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),

                  // Notes
                  Text(
                    'Notes',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: sheet.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 9.0,
                    ),
                    decoration: BoxDecoration(
                      color: sheet.fieldBg,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: sheet.fieldBorder, width: 1.0),
                    ),
                    child: TextField(
                      controller: _notesController,
                      maxLines: 2,
                      style: TextStyle(fontSize: 12.0, color: sheet.fieldText),
                      decoration: InputDecoration.collapsed(
                        hintText: 'Optional notes',
                        hintStyle: TextStyle(
                          fontSize: 12.0,
                          color: sheet.mutedText.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14.0),

                  // Action Buttons Row (Delete, Duplicate, Save/Create)
                  Row(
                    children: [
                      if (editingId != null) ...[
                        SpringPressable(
                          onTap: () {
                            c.deleteEvent(editingId);
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 9.0,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.red800,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.trash2,
                                  size: 14.0,
                                  color: AppColors.red50,
                                ),
                                SizedBox(width: 4.0),
                                Text(
                                  'Delete',
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.red50,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        SpringPressable(
                          onTap: () {
                            c.duplicateEvent(
                              CalendarEvent(
                                id: editingId,
                                title: _titleController.text.trim().isNotEmpty
                                    ? _titleController.text.trim()
                                    : 'Event',
                                date: _dateInput,
                                startTime: _startInput,
                                endTime: _endInput,
                                category: _categoryInput,
                                colorId: _colorInput,
                                recurrence: _recurrenceInput,
                                repeatWeekdays: _repeatWeekdays,
                                reminder: _reminderInput,
                                location: _locationController.text.trim(),
                                notes: _notesController.text.trim(),
                              ),
                            );
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 9.0,
                            ),
                            decoration: BoxDecoration(
                              color: sheet.cardBg,
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(
                                color: sheet.cardBorder,
                                width: 1.0,
                              ),
                            ),
                            child: Text(
                              'Duplicate',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w600,
                                color: sheet.panelText,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                      ],
                      Expanded(
                        child: SpringPressable(
                          onTap: _handleSave,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9.5),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: sheet.ctaBg,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: Text(
                              editingId != null
                                  ? 'Save Changes'
                                  : 'Create Event',
                              style: TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                                color: sheet.ctaText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _presetDayChip(
    HardSheetPalette sheet,
    String label,
    VoidCallback onTap,
  ) {
    return SpringPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
        decoration: BoxDecoration(
          color: sheet.fieldBg,
          borderRadius: BorderRadius.circular(6.0),
          border: Border.all(color: sheet.cardBorder, width: 1.0),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.0,
            fontWeight: FontWeight.w600,
            color: sheet.panelText,
          ),
        ),
      ),
    );
  }
}

class _AppLockRoot extends StatefulWidget {
  final SecurityController sec;
  final Widget child;
  const _AppLockRoot({required this.sec, required this.child});

  @override
  State<_AppLockRoot> createState() => _AppLockRootState();
}

class _AppLockRootState extends State<_AppLockRoot> {
  late final new_sec.SecurityController _uiCtrl = new_sec.SecurityController()
    ..initialize()
    ..addListener(_onUiCtrlChanged);

  void _onUiCtrlChanged() {
    if (!_uiCtrl.isLocked && widget.sec.isLocked) {
      widget.sec.unlock();
    }
  }

  @override
  void dispose() {
    _uiCtrl.removeListener(_onUiCtrlChanged);
    _uiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.sec,
      builder: (context, _) {
        if (widget.sec.isLocked) {
          return Scaffold(
            backgroundColor: const Color(0xFF0A0D14),
            body: ListenableBuilder(
              listenable: _uiCtrl,
              builder: (ctx, _) => new_lock.LockScreenView(
                controller: _uiCtrl,
                strings: const sec_l10n.AppStrings(sec_models.AppLanguage.en),
              ),
            ),
          );
        }
        return widget.child;
      },
    );
  }
}
