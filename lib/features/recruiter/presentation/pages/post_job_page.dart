import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class PostJobPage extends StatelessWidget {
  const PostJobPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Post a Job',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppTheme.surface,
      ),
      body: const Center(
        child: Text('Post job form coming soon'),
      ),
    );
  }
}
