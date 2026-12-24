import 'package:flutter/material.dart';
import 'screens/membership_page.dart';
import 'state/membership_controller.dart';
import 'theme/sutradhaar_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = MembershipController();
  await controller.loadFromStorage();
  runApp(SutradhaarMembershipApp(controller: controller));
}

class SutradhaarMembershipApp extends StatelessWidget {
  const SutradhaarMembershipApp({
    super.key,
    required this.controller,
  });

  final MembershipController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sutradhaar Membership',
      debugShowCheckedModeBanner: false,
      theme: SutradhaarTheme.buildDarkTheme(),
      home: SutradhaarMembershipPage(controller: controller),
    );
  }
}
