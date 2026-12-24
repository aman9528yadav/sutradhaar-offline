import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_calendar_panchang/core/remote/sutradhaar_maintenance_gate.dart';
import 'package:flutter_calendar_panchang/core/remote/sutradhaar_remote_control.dart';
import 'package:flutter_calendar_panchang/notifications/notification_center_sheet.dart';

void main() {
  test('RemoteMaintenanceConfig parses admin JSON payload accurately', () {
    final cfg = RemoteMaintenanceConfig.fromJson({
      'isEnabled': true,
      'scope': 'partial',
      'status': 'active',
      'blockedModules': ['mandi', 'copilot'],
      'headingEn': 'Database Upgrade',
      'subtitleEn': 'Cloud tools paused briefly',
      'bodyEn': 'Offline tools continue working.',
      'showTimer': true,
      'timerStyle': 'compactPill',
      'accentTheme': 'amber',
      'showProgress': true,
      'progressPercent': 65,
      'buttons': {
        'retry': true,
        'support': true,
        'statusPage': true,
        'statusUrl': 'https://status.sutradhaar.app',
        'notifyMe': true,
      },
    });

    expect(cfg.isEnabled, isTrue);
    expect(cfg.scope, RemoteMaintenanceScope.partial);
    expect(cfg.blockedModules, containsAll(['mandi', 'copilot']));
    expect(cfg.timerStyle, RemoteTimerStyle.compactPill);
    expect(cfg.accentTheme, RemoteAccentTheme.amber);
    expect(cfg.progressPercent, 65);
    expect(cfg.buttons.statusPage, isTrue);
  });

  testWidgets('SutradhaarMaintenanceScreen renders cleanly without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: SutradhaarMaintenanceScreen(
          isDark: false,
          allowBack: false,
          blockedToolName: 'Mandi Rates',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Mandi Rates Temporarily Paused'), findsOneWidget);
    expect(find.text('Scheduled Maintenance'), findsOneWidget);
    expect(find.text('Retry Connection'), findsOneWidget);
    expect(find.text('Contact Support'), findsOneWidget);
    expect(find.text('Notify Me'), findsOneWidget);
  });

  test('QA bypass PIN 9427 activates bypass session', () {
    final remote = SutradhaarRemoteControl.instance;
    expect(remote.verifyQaBypassPin('0000'), isFalse);
    expect(remote.verifyQaBypassPin('9427'), isTrue);
    expect(remote.qaBypassActive, isTrue);
  });

  test('Canonical tool ID aliases resolve Admin flags & partial maintenance onto User App IDs', () {
    final remote = SutradhaarRemoteControl.instance;
    remote.applyMaintenancePayloadForTest({
      'isEnabled': true,
      'scope': 'partial',
      'status': 'active',
      'blockedModules': ['panchang', 'ai_copilot'],
      'headingEn': 'Partial Maintenance',
    });

    expect(remote.isToolBlockedByMaintenance('calendar'), isTrue);
    expect(remote.isToolBlockedByMaintenance('panchang'), isTrue);
    expect(remote.isToolBlockedByMaintenance('copilot'), isTrue);
    expect(remote.isToolBlockedByMaintenance('calculator'), isFalse);

    remote.applyFlagsPayloadForTest({
      'copilotKillSwitch': false,
      'flags': [
        {
          'toolId': 'mandi_bhav',
          'enabled': false,
          'minTier': 'pro',
          'rolloutPercent': 100,
          'badgeLabel': 'LIVE',
        },
        {
          'toolId': 'ai_copilot',
          'enabled': true,
          'minTier': 'parivaar',
          'rolloutPercent': 100,
          'badgeLabel': 'AI',
        },
      ],
    });

    expect(remote.isToolFlagEnabled('mandi'), isFalse);
    expect(remote.badgeForTool('mandi'), 'LIVE');
    expect(remote.requiredTierForTool('mandi'), 'pro');
    expect(remote.isToolFlagEnabled('copilot'), isTrue);
    expect(remote.requiredTierForTool('copilot'), 'parivaar');
  });

  test('Guest allows Calculator only; Signed-in Starter auto-syncs tool tiers',
      () {
    final remote = SutradhaarRemoteControl.instance;
    addTearDown(() {
      remote.applyMaintenancePayloadForTest({'isEnabled': false});
      remote.applyFlagsPayloadForTest({'copilotKillSwitch': false, 'flags': []});
      remote.setUserStateForTest(loggedIn: false, tier: 'starter');
    });

    remote.applyMaintenancePayloadForTest({'isEnabled': false});
    remote.applyFlagsPayloadForTest({
      'copilotKillSwitch': false,
      'flags': [
        {'toolId': 'calculator', 'enabled': true, 'minTier': 'starter'},
        {'toolId': 'panchang', 'enabled': true, 'minTier': 'starter'},
        {'toolId': 'khata', 'enabled': true, 'minTier': 'pro'},
        {'toolId': 'habit_tracker', 'enabled': true, 'minTier': 'parivaar'},
      ],
    });

    // 1. Guest user
    remote.setUserStateForTest(loggedIn: false, tier: 'starter');
    expect(
      remote.evaluateToolAccess('calculator').status,
      ToolAccessStatus.allowed,
    );
    expect(
      remote.evaluateToolAccess('calendar').status,
      ToolAccessStatus.loginRequired,
    );
    expect(
      remote.evaluateToolAccess('khata').status,
      ToolAccessStatus.loginRequired,
    );

    // 2. Signed-in Starter user
    remote.setUserStateForTest(loggedIn: true, tier: 'starter');
    expect(
      remote.evaluateToolAccess('calendar').status,
      ToolAccessStatus.allowed,
    );
    final khataDecision = remote.evaluateToolAccess('khata');
    expect(khataDecision.status, ToolAccessStatus.tierUpgradeRequired);
    expect(khataDecision.requiredTier, 'pro');

    // 3. Admin changes Khata from pro -> starter -> Starter user unlocked immediately
    remote.applyFlagsPayloadForTest({
      'copilotKillSwitch': false,
      'flags': [
        {'toolId': 'calculator', 'enabled': true, 'minTier': 'starter'},
        {'toolId': 'panchang', 'enabled': true, 'minTier': 'starter'},
        {'toolId': 'khata', 'enabled': true, 'minTier': 'starter'},
      ],
    });
    expect(remote.evaluateToolAccess('khata').status, ToolAccessStatus.allowed);
  });

  testWidgets('Suspended user sees blocking screen and Announcement Banner renders & dismisses',
      (WidgetTester tester) async {
    final remote = SutradhaarRemoteControl.instance;
    addTearDown(() {
      remote.setUserStateForTest(loggedIn: false, tier: 'starter', status: 'active');
      remote.applyAnnouncementsPayloadForTest({'items': []});
    });

    // Suspended screen check
    remote.setUserStateForTest(
      loggedIn: true,
      tier: 'pro',
      status: 'suspended',
      banReason: 'Suspicious device sharing detected',
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: RemoteMaintenanceRootGate(
          isDark: false,
          child: Scaffold(body: Text('Main Dashboard')),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Account Suspended'), findsOneWidget);
    expect(find.text('Suspicious device sharing detected'), findsOneWidget);
    expect(find.text('Contact Support'), findsOneWidget);
    expect(find.text('Sign Out'), findsNothing);
    expect(find.text('Main Dashboard'), findsNothing);

    // Active user + Announcement Banner check
    remote.setUserStateForTest(loggedIn: true, tier: 'starter', status: 'active');
    remote.applyAnnouncementsPayloadForTest({
      'items': [
        {
          'id': 'ann_test_1',
          'title': 'Diwali Bonus Active',
          'message': 'Use code SUTRA-PRO-2026 for Pro access.',
          'channel': 'inAppBanner',
          'audience': 'allUsers',
          'active': true,
        },
      ],
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RemoteAnnouncementBanner(isDark: false),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Diwali Bonus Active'), findsOneWidget);

    await tester.tap(find.byTooltip('Dismiss announcement'));
    await tester.pump();
    expect(find.text('Diwali Bonus Active'), findsNothing);
  });

  testWidgets('NotificationCenterSheet surfaces Admin direct push and announcements',
      (WidgetTester tester) async {
    final remote = SutradhaarRemoteControl.instance;
    addTearDown(() {
      remote.setDirectNotificationsForTest(const []);
      remote.applyAnnouncementsPayloadForTest({'items': []});
    });

    remote.setDirectNotificationsForTest([
      RemoteDirectNotification(
        id: 'dn_test_1',
        title: 'Bonus Unlocked',
        message: 'Admin added +30 bonus days to your Pro plan.',
        read: false,
        createdAt: DateTime(2026, 12, 9, 10, 30),
      ),
    ]);
    remote.applyAnnouncementsPayloadForTest({
      'items': [
        {
          'id': 'ann_notif_1',
          'title': 'System Upgrade Tonight',
          'message': 'Fast sync rolled out across all 26 tools.',
          'channel': 'inAppBanner',
          'audience': 'allUsers',
          'active': true,
        },
      ],
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: NotificationCenterSheet(darkMode: false),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('ADMIN MESSAGE'), findsOneWidget);
    expect(find.text('Bonus Unlocked'), findsOneWidget);
    expect(find.text('ANNOUNCEMENT'), findsOneWidget);
    expect(find.text('System Upgrade Tonight'), findsOneWidget);
  });

  testWidgets(
      'RemoteMaintenanceRootGate inside MaterialApp.builder applies global maintenance immediately over active Navigator routes and restores exact state',
      (WidgetTester tester) async {
    final remote = SutradhaarRemoteControl.instance;
    addTearDown(() {
      remote.applyMaintenancePayloadForTest({'isEnabled': false});
    });

    remote.applyMaintenancePayloadForTest({'isEnabled': false});
    var tapCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => RemoteMaintenanceRootGate(
          isDark: false,
          child: child ?? const SizedBox.shrink(),
        ),
        home: StatefulBuilder(
          builder: (context, setInnerState) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => setInnerState(() => tapCount++),
                child: Text('Live Counter: $tapCount'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Live Counter: 0'));
    await tester.pump();
    expect(find.text('Live Counter: 1'), findsOneWidget);

    // Admin enables Global Maintenance with live timer + scheduled window
    final start = DateTime.now().subtract(const Duration(minutes: 5));
    final end = DateTime.now().add(const Duration(minutes: 45));
    remote.applyMaintenancePayloadForTest({
      'isEnabled': true,
      'scope': 'global',
      'status': 'active',
      'startAt': start.toIso8601String(),
      'endAt': end.toIso8601String(),
      'showTimer': true,
      'showEndTime': true,
      'headingEn': 'Scheduled Maintenance',
    });
    await tester.pump();

    expect(find.text('Scheduled Maintenance'), findsOneWidget);
    expect(find.text('HRS'), findsOneWidget);
    expect(find.text('MIN'), findsOneWidget);
    expect(find.text('SEC'), findsOneWidget);
    expect(find.text('SCHEDULED WINDOW'), findsOneWidget);
    expect(find.text('Live Counter: 1'), findsNothing);

    // Admin turns Global Maintenance OFF -> returns immediately to preserved screen state
    remote.applyMaintenancePayloadForTest({'isEnabled': false});
    await tester.pump();

    expect(find.text('Scheduled Maintenance'), findsNothing);
    expect(find.text('Live Counter: 1'), findsOneWidget);
  });

  testWidgets(
      'SutradhaarMaintenanceScreen resolves per-tool customWindow timer & schedule',
      (WidgetTester tester) async {
    final remote = SutradhaarRemoteControl.instance;
    addTearDown(() {
      remote.applyMaintenancePayloadForTest({'isEnabled': false});
      remote.applyFlagsPayloadForTest({'flags': []});
    });

    final customStart = DateTime.now().subtract(const Duration(minutes: 2));
    final customEnd = DateTime.now().add(const Duration(hours: 1, minutes: 10));

    remote.applyMaintenancePayloadForTest({
      'isEnabled': true,
      'scope': 'partial',
      'status': 'active',
      'blockedModules': ['khata'],
      'showTimer': true,
      'showEndTime': true,
    });
    remote.applyFlagsPayloadForTest({
      'flags': [
        {
          'toolId': 'khata',
          'enabled': true,
          'useGlobalSchedule': false,
          'customWindow': {
            'startDateTime': customStart.toIso8601String(),
            'endDateTime': customEnd.toIso8601String(),
            'autoActivate': true,
            'autoDisable': true,
            'reason': 'Khata ledger re-index window',
          },
        },
      ],
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: SutradhaarMaintenanceScreen(
          isDark: false,
          allowBack: true,
          blockedToolName: 'Apna Khata',
          blockedToolId: 'khata',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Apna Khata Temporarily Paused'), findsOneWidget);
    expect(find.text('HRS'), findsOneWidget);
    expect(find.text('SCHEDULED WINDOW'), findsOneWidget);
    expect(find.text('Khata ledger re-index window'), findsOneWidget);
  });

  testWidgets(
      'SutradhaarMaintenanceScreen renders statusChecklist and auto-unlocks per-tool maintenance with snackbar',
      (WidgetTester tester) async {
    final remote = SutradhaarRemoteControl.instance;
    addTearDown(() {
      remote.applyMaintenancePayloadForTest({'isEnabled': false});
    });

    remote.applyMaintenancePayloadForTest({
      'isEnabled': true,
      'scope': 'partial',
      'status': 'active',
      'blockedModules': ['khata'],
      'headingEn': 'Khata Upgrade',
      'statusChecklist': [
        '✓ Database backup complete',
        '⏳ Upgrading Khata index',
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SutradhaarMaintenanceScreen(
                        isDark: false,
                        allowBack: true,
                        blockedToolName: 'Apna Khata',
                        blockedToolId: 'khata',
                      ),
                    ),
                  );
                },
                child: const Text('Open Khata'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Open Khata'));
    await tester.pumpAndSettle();

    expect(find.text('Apna Khata Temporarily Paused'), findsOneWidget);
    expect(find.text('✓ Database backup complete'), findsOneWidget);
    expect(find.text('⏳ Upgrading Khata index'), findsOneWidget);

    // Admin restores tool -> Maintenance screen auto-pops and shows back-online snackbar
    remote.applyMaintenancePayloadForTest({'isEnabled': false});
    await tester.pumpAndSettle();

    expect(find.text('Apna Khata Temporarily Paused'), findsNothing);
    expect(find.text('Open Khata'), findsOneWidget);
    expect(find.text('Apna Khata is back online!'), findsOneWidget);
  });

  test(
      'Notify Me persists in SharedPreferences, fires onBackOnlineNotify on true->false, and schedules pre-warning',
      () async {
    SharedPreferences.setMockInitialValues({});
    final remote = SutradhaarRemoteControl.instance;
    String? backOnlineTitle;
    DateTime? preWarnFireAt;
    String? preWarnTitle;
    var cancelled = false;

    remote.onBackOnlineNotify = (title, body) async {
      backOnlineTitle = title;
    };
    remote.onSchedulePreWarning = (fireAt, title, body) async {
      preWarnFireAt = fireAt;
      preWarnTitle = title;
    };
    remote.onCancelPreWarning = () async {
      cancelled = true;
    };

    addTearDown(() {
      remote.onBackOnlineNotify = null;
      remote.onSchedulePreWarning = null;
      remote.onCancelPreWarning = null;
      if (remote.notifyMeSubscribed) {
        remote.toggleNotifyMe();
      }
      remote.applyMaintenancePayloadForTest({'isEnabled': false});
    });

    // 1. Pre-warning scheduled reminder
    final futureStart = DateTime.now().add(const Duration(minutes: 45));
    remote.applyMaintenancePayloadForTest({
      'isEnabled': false,
      'status': 'scheduled',
      'startAt': futureStart.toIso8601String(),
      'endAt': futureStart.add(const Duration(hours: 1)).toIso8601String(),
      'preWarningMinutes': 15,
    });
    expect(preWarnFireAt, isNotNull);
    expect(preWarnTitle, 'Maintenance starting in 15 mins');

    // 2. Global maintenance active + Notify Me toggled ON -> persists
    remote.applyMaintenancePayloadForTest({
      'isEnabled': true,
      'scope': 'global',
      'status': 'active',
    });
    expect(cancelled, isTrue);
    if (!remote.notifyMeSubscribed) {
      remote.toggleNotifyMe();
    }
    expect(remote.notifyMeSubscribed, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('remote_notify_me_v1'), isTrue);

    // 3. Global maintenance turns OFF -> fires onBackOnlineNotify and resets subscription
    remote.applyMaintenancePayloadForTest({'isEnabled': false});
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(backOnlineTitle, 'Sutradhaar is back online!');
    expect(remote.notifyMeSubscribed, isFalse);
  });
}
