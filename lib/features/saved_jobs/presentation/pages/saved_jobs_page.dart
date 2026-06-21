import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class SavedJobsPage extends StatelessWidget {
  const SavedJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Saved Jobs',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppTheme.surface,
      ),
      body: const Center(
        child: Text('Saved jobs coming soon'),
      ),
    );
  }
}
