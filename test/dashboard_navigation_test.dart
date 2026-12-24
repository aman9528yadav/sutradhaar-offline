import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_calendar_panchang/dashboard/sutradhaar_part1.dart';
import 'package:flutter_calendar_panchang/dashboard/sutradhaar_part2.dart';
import 'package:flutter_calendar_panchang/date_calc/date_calc_screen.dart';
import 'package:flutter_calendar_panchang/membership/screens/membership_page.dart';
import 'package:flutter_calendar_panchang/membership/state/membership_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('QuickAppsSection shows 12 Quick Apps by default',
      (WidgetTester tester) async {
    expect(kDefaultPinnedToolIds.length, 12);

    final ctrl = SutradhaarController();
    expect(ctrl.pinnedTools.length, 12);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: QuickAppsSection(controller: ctrl),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('(12/12)'), findsOneWidget);
    for (final tool in ctrl.pinnedTools) {
      expect(find.text(tool.name), findsOneWidget);
    }

    ctrl.dispose();
  });

  testWidgets(
      'DateCalcScreen system back gesture returns to dashboard instead of closing app',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DateCalcScreen(darkMode: false),
                    ),
                  );
                },
                child: const Text('Open DateCalc'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open DateCalc'));
    await tester.pumpAndSettle();

    expect(find.byType(DateCalcScreen), findsOneWidget);
    expect(find.text('Open DateCalc'), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(DateCalcScreen), findsNothing);
    expect(find.text('Open DateCalc'), findsOneWidget);
  });

  testWidgets(
      'Membership tab back gesture invokes onBack to return to dashboard instead of closing app',
      (WidgetTester tester) async {
    final mCtrl = MembershipController();
    var navIndex = 2;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            if (navIndex == 0) {
              return const Scaffold(
                body: Center(child: Text('Dashboard Home')),
              );
            }
            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (bool didPop, Object? _) {
                if (didPop) return;
                setState(() => navIndex = 0);
              },
              child: SutradhaarMembershipPage(
                controller: mCtrl,
                onBack: () => setState(() => navIndex = 0),
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(SutradhaarMembershipPage), findsOneWidget);
    expect(find.text('Dashboard Home'), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(navIndex, 0);
    expect(find.text('Dashboard Home'), findsOneWidget);

    mCtrl.dispose();
  });
}
