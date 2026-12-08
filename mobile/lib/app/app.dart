import 'package:flutter/material.dart';

import 'theme.dart';
import '../features/dashboard/dashboard_screen.dart';

class RdrpsApp extends StatelessWidget {
  const RdrpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RDRPS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DashboardScreen(),
    );
  }
}
