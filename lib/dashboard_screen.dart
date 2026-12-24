import 'package:flutter/material.dart';
import 'calendar_core.dart';
import 'dashboard/screens/dashboard_home_screen.dart';

class DashboardScreen extends StatelessWidget {
  final CalendarController controller;
  final Widget Function(CalendarController controller) calendarBuilder;

  const DashboardScreen({
    super.key,
    required this.controller,
    required this.calendarBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardHomeScreen(
      controller: controller,
      calendarBuilder: calendarBuilder,
    );
  }
}
