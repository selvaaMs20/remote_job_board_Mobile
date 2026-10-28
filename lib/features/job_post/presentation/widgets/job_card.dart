import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:remote_job_board/core/utils/role_helper.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/job_post_entity.dart';

class JobCard extends StatefulWidget {
  final JobPostEntity job;

  const JobCard({super.key, required this.job});

  @override
  State<JobCard> createState() => _JobCardState();
}

class _JobCardState extends State<JobCard> with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnim;
  bool _isJobSeeker = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.97,
      upperBound: 1.0,
      value: 1.0,
    );
    _scaleAnim = _scaleController;
    _checkRole();
  }

  Future<void> _checkRole() async {
    final isSeeker = await RoleHelper.isJobSeeker();
    if (mounted) setState(() => _isJobSeeker = isSeeker);
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _scaleController.reverse(),
      onTapUp: (_) {
        _scaleController.forward();
        context.push('/jobs/${widget.job.id}', extra: widget.job);

        // Navigate to detail — Hero tag is job.id
        // context.push('/jobs/${widget.job.id}');
      },
      onTapCancel: () => _scaleController.forward(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Material(
          color: Colors.transparent,
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Company logo with Hero animation
                      Hero(
                        tag: 'company-logo-${widget.job.id}',
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              widget.job.companyName.isNotEmpty
                                  ? widget.job.companyName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.job.companyName,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            if (widget.job.companyLocation != null)
                              Text(
                                widget.job.companyLocation!,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      _WorkModeBadge(workMode: widget.job.workMode),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Hero(
                    tag: 'job-title-${widget.job.id}',
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        widget.job.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.work_outline,
                        label: widget.job.jobType,
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.trending_up_outlined,
                        label: widget.job.experienceLevel,
                      ),
                    ],
                  ),
                  if (widget.job.salaryMin != null ||
                      widget.job.salaryMax != null) ...[
                    const SizedBox(height: 8),
                    _SalaryRow(job: widget.job),
                  ],
                  if (widget.job.requiredSkills.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: widget.job.requiredSkills
                          .take(4)
                          .map((skill) => _SkillTag(skill: skill))
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_outlined,
                        size: 14,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _timeAgo(widget.job.createdAt),
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      // Only show Apply button for job seekers
                      if (_isJobSeeker)
                        _AnimatedApplyButton(jobId: widget.job.id)
                      else
                        _ViewDetailsButton(jobId: widget.job.id),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    return '${diff.inMinutes}m ago';
  }
}

class _ViewDetailsButton extends StatelessWidget {
  final String jobId;

  const _ViewDetailsButton({required this.jobId});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          context.push('/jobs/$jobId', extra: null), // pass job via parent
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: const Text(
          'View',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

// Animated apply button with ripple
class _AnimatedApplyButton extends StatefulWidget {
  final String jobId;
  const _AnimatedApplyButton({required this.jobId});

  @override
  State<_AnimatedApplyButton> createState() => _AnimatedApplyButtonState();
}

class _AnimatedApplyButtonState extends State<_AnimatedApplyButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      lowerBound: 0.92,
      upperBound: 1.0,
      value: 1.0,
    );
    _scale = _controller;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTap: () => context.push('/jobs/${widget.jobId}'),
        onTapDown: (_) => _controller.reverse(),
        onTapUp: (_) => _controller.forward(),
        onTapCancel: () => _controller.forward(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'Apply',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkModeBadge extends StatelessWidget {
  final String workMode;

  const _WorkModeBadge({required this.workMode});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (workMode.toLowerCase()) {
      case 'remote':
        color = AppTheme.success;
        break;
      case 'hybrid':
        color = AppTheme.warning;
        break;
      default:
        color = AppTheme.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        workMode,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _SalaryRow extends StatelessWidget {
  final JobPostEntity job;

  const _SalaryRow({required this.job});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.compact();
    String salaryText = '';

    if (job.salaryMin != null && job.salaryMax != null) {
      salaryText =
          '${job.currency} ${formatter.format(job.salaryMin)} - ${formatter.format(job.salaryMax)}';
    } else if (job.salaryMin != null) {
      salaryText = 'From ${job.currency} ${formatter.format(job.salaryMin)}';
    } else if (job.salaryMax != null) {
      salaryText = 'Up to ${job.currency} ${formatter.format(job.salaryMax)}';
    }

    return Row(
      children: [
        const Icon(Icons.payments_outlined, size: 14, color: AppTheme.success),
        const SizedBox(width: 4),
        Text(
          salaryText,
          style: const TextStyle(
            color: AppTheme.success,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SkillTag extends StatelessWidget {
  final String skill;

  const _SkillTag({required this.skill});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(
        skill,
        style: const TextStyle(
          fontSize: 11,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}
