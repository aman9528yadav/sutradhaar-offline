import 'package:flutter/material.dart';
import 'package:flutter_calendar_panchang/membership/models/membership_models.dart';
import 'package:flutter_calendar_panchang/membership/screens/membership_page.dart';
import 'package:flutter_calendar_panchang/membership/state/membership_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
      'MembershipController starts clean, parses Admin discount & activation keys, and tracks seats cleanly',
      () {
    final ctrl = MembershipController();
    expect(ctrl.activeTier, PlanTierId.starter);
    expect(ctrl.familySeats, isEmpty);
    expect(ctrl.invoices, isEmpty);
    expect(ctrl.referralCount, 0);

    // Apply Admin-issued percent discount code
    final discountOutcome = ctrl.redeemActivationCode('SUTRA-DSC-8K4X-50OFF');
    expect(discountOutcome.success, isTrue);
    expect(discountOutcome.isDiscount, isTrue);
    expect(ctrl.appliedDiscountLabel, '50% OFF');

    final proPlan = SutradhaarCatalog.plans
        .firstWhere((p) => p.id == PlanTierId.pro);
    ctrl.setFreeTrialEnabled(false);
    expect(ctrl.computePayableAmount(proPlan), 400); // 50% of 799 -> 400

    // Redeem Admin-issued Parivaar activation key
    final actOutcome = ctrl.redeemActivationCode('SUTRA-PRV-4X9Q-11KP');
    expect(actOutcome.success, isTrue);
    expect(actOutcome.isDiscount, isFalse);
    expect(ctrl.activeTier, PlanTierId.parivaar);
    expect(ctrl.familySeats.length, 1); // Only primary owner added cleanly
    expect(ctrl.invoices.length, 1);

    // Duplicate redemption blocked
    final dupOutcome = ctrl.redeemActivationCode('SUTRA-PRV-4X9Q-11KP');
    expect(dupOutcome.success, isFalse);

    ctrl.dispose();
  });

  testWidgets(
      'SutradhaarMembershipPage renders Guest Banner, 4 aligned plans, Light/Dark modes, and discount prices at 360dp @ 1.3x without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final ctrl = MembershipController();
    var loginTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: SutradhaarMembershipPage(
          controller: ctrl,
          isDark: false,
          isGuestOverride: true,
          onBack: () {},
          onOpenLogin: () => loginTapped = true,
          onOpenSupport: () {},
        ),
      ),
    );
    await tester.pump();

    // Guest Banner & Sign In callback
    expect(find.text('Guest Mode • Calculator Only'), findsOneWidget);
    await tester.tap(find.text('Sign In / Join'));
    await tester.pump();
    expect(loginTapped, isTrue);

    // Verify utility copy & no Reset demo button in header
    expect(find.text('Reset'), findsNothing);
    expect(
      find.text('Unlock Khata, Vaults, Panchang & AI Copilot'),
      findsOneWidget,
    );

    final verticalScrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );

    // Scroll to verify all 4 aligned plan cards + comparison table expand cleanly
    await tester.scrollUntilVisible(
      find.textContaining('Sutradhaar Pro •'),
      250,
      scrollable: verticalScrollable,
    );
    expect(find.text('₹799'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('Sutradhaar Parivaar •'),
      250,
      scrollable: verticalScrollable,
    );
    expect(find.text('₹1499'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('Founder Circle •'),
      250,
      scrollable: verticalScrollable,
    );
    expect(find.text('₹3999'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Compare all 4 plans (12 features)'),
      250,
      scrollable: verticalScrollable,
    );
    await tester.tap(find.text('Compare all 4 plans (12 features)'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Calculator Only'), findsWidgets);

    // Apply discount code and check crossed-out + discounted price renders
    ctrl.applyPromoCode('SUTRA-DSC-8K4X-50OFF');
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('₹400'),
      -250,
      scrollable: verticalScrollable,
    );
    expect(find.text('₹400'), findsOneWidget);

    // Also verify Dark Mode renders cleanly at 360dp @ 1.3x without overflow
    await tester.pumpWidget(
      MaterialApp(
        home: SutradhaarMembershipPage(
          controller: ctrl,
          isDark: true,
          isGuestOverride: false,
          onBack: () {},
          onOpenLogin: () {},
          onOpenSupport: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Guest Mode • Calculator Only'), findsNothing);

    ctrl.dispose();
  });
}
