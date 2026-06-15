import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/job_feed_bloc.dart';
import '../bloc/job_feed_event.dart';
import '../bloc/job_feed_state.dart';

class JobFilterSheet extends StatefulWidget {
  const JobFilterSheet({super.key});

  @override
  State<JobFilterSheet> createState() => _JobFilterSheetState();
}

class _JobFilterSheetState extends State<JobFilterSheet> {
  String? _workMode;
  String? _jobType;
  String? _experienceLevel;

  final _workModes = ['Remote', 'Hybrid', 'OnSite'];
  final _jobTypes = ['FullTime', 'PartTime', 'Contract', 'Freelance'];
  final _experienceLevels = ['Entry', 'Junior', 'Mid', 'Senior', 'Lead'];

  @override
  void initState() {
    super.initState();
    final state = context.read<JobFeedBloc>().state;
    _workMode = state.workModeFilter;
    _jobType = state.jobTypeFilter;
    _experienceLevel = state.experienceLevelFilter;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filter jobs',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _workMode = null;
                      _jobType = null;
                      _experienceLevel = null;
                    });
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _FilterSection(
              title: 'Work mode',
              options: _workModes,
              selected: _workMode,
              onSelected: (v) => setState(() => _workMode = v),
            ),
            const SizedBox(height: 16),
            _FilterSection(
              title: 'Job type',
              options: _jobTypes,
              selected: _jobType,
              onSelected: (v) => setState(() => _jobType = v),
            ),
            const SizedBox(height: 16),
            _FilterSection(
              title: 'Experience level',
              options: _experienceLevels,
              selected: _experienceLevel,
              onSelected: (v) => setState(() => _experienceLevel = v),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                context.read<JobFeedBloc>().add(JobFeedFilterChanged(
                      workMode: _workMode,
                      jobType: _jobType,
                      experienceLevel: _experienceLevel,
                    ));
                Navigator.pop(context);
              },
              child: const Text('Apply filters'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final List<String> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const _FilterSection({
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selected == option;
            return GestureDetector(
              onTap: () => onSelected(isSelected ? null : option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primary : AppTheme.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppTheme.primary : AppTheme.border,
                  ),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
