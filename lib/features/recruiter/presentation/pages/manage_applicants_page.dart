import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ManageApplicantsPage extends StatelessWidget {
  const ManageApplicantsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Applicants',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppTheme.surface,
      ),
      body: const Center(
        child: Text('Manage applicants coming soon'),
      ),
    );
  }
}
