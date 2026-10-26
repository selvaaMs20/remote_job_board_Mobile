import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:remote_job_board/core/utils/role_helper.dart';
import 'package:remote_job_board/features/application/presentation/widgets/apply_bottom_sheet.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/job_post_entity.dart';

class JobDetailPage extends StatefulWidget {
  final JobPostEntity job;

  const JobDetailPage({super.key, required this.job});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  bool _isJobSeeker = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    ));

    _controller.forward();
    _checkRole();
  }

  Future<void> _checkRole() async {
    final isSeeker = await RoleHelper.isJobSeeker();
    if (mounted) setState(() => _isJobSeeker = isSeeker);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // Animated SliverAppBar with Hero
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppTheme.surface,
            foregroundColor: AppTheme.textPrimary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppTheme.surface,
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Hero — same tag as JobCard
                        Hero(
                          tag: 'company-logo-${widget.job.id}',
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text(
                                widget.job.companyName.isNotEmpty
                                    ? widget.job.companyName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Hero — same tag as JobCard
                              Hero(
                                tag: 'job-title-${widget.job.id}',
                                child: Material(
                                  color: Colors.transparent,
                                  child: Text(
                                    widget.job.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.job.companyName,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content fades in after Hero completes
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick info chips
                      _QuickInfoRow(job: widget.job),
                      const SizedBox(height: 20),

                      // Salary
                      if (widget.job.salaryMin != null ||
                          widget.job.salaryMax != null) ...[
                        _SalaryCard(job: widget.job),
                        const SizedBox(height: 20),
                      ],

                      // Skills
                      if (widget.job.requiredSkills.isNotEmpty) ...[
                        _SectionTitle(title: 'Required skills'),
                        const SizedBox(height: 10),
                        _AnimatedSkillsList(
                            skills: widget.job.requiredSkills,
                            controller: _controller),
                        const SizedBox(height: 20),
                      ],

                      // Description
                      _SectionTitle(title: 'Job description'),
                      const SizedBox(height: 10),
                      Text(
                        widget.job.description,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                          height: 1.7,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Location + expiry
                      if (widget.job.companyLocation != null)
                        _InfoRow(
                          icon: Icons.location_on_outlined,
                          text: widget.job.companyLocation!,
                        ),
                      if (widget.job.expiresAt != null)
                        _InfoRow(
                          icon: Icons.event_outlined,
                          text:
                              'Expires ${DateFormat.yMMMd().format(widget.job.expiresAt!)}',
                        ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // In build() — update bottomNavigationBar:
      bottomNavigationBar: _isJobSeeker
          ? FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(_fadeAnim),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: Border(
                      top: BorderSide(color: AppTheme.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.job.salaryMin != null)
                              Text(
                                '${widget.job.currency} ${NumberFormat.compact().format(widget.job.salaryMin)}+',
                                style: const TextStyle(
                                  color: AppTheme.success,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            Text(
                              widget.job.workMode,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _PulseApplyButton(
                          jobId: widget.job.id,
                          jobTitle: widget.job.title,
                          companyName: widget.job.companyName,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

// Pulsing apply button on detail page
class _PulseApplyButton extends StatefulWidget {
  final String jobId;
  final String jobTitle;
  final String companyName;

  const _PulseApplyButton({
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
  });

  @override
  State<_PulseApplyButton> createState() => _PulseApplyButtonState();
}

class _PulseApplyButtonState extends State<_PulseApplyButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  late Animation<double> _pulseAnim;
  bool _hasApplied = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasApplied) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.success.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.success),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, color: AppTheme.success, size: 18),
            SizedBox(width: 8),
            Text(
              'Applied',
              style: TextStyle(
                color: AppTheme.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return ScaleTransition(
      scale: _pulseAnim,
      child: ElevatedButton(
        onPressed: () async {
          _pulse.stop();
          final result = await ApplyBottomSheet.show(
            context,
            jobPostId: widget.jobId,
            jobTitle: widget.jobTitle,
            companyName: widget.companyName,
          );
          if (result != null && mounted) {
            setState(() => _hasApplied = true);
          } else {
            _pulse.repeat(reverse: true);
          }
        },
        child: const Text('Apply now'),
      ),
    );
  }
}

class _QuickInfoRow extends StatelessWidget {
  final JobPostEntity job;
  const _QuickInfoRow({required this.job});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _QuickChip(icon: Icons.business_center_outlined, label: job.jobType),
        _QuickChip(icon: Icons.laptop_outlined, label: job.workMode),
        _QuickChip(
            icon: Icons.trending_up_outlined, label: job.experienceLevel),
      ],
    );
  }
}

class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _QuickChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.primary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SalaryCard extends StatelessWidget {
  final JobPostEntity job;
  const _SalaryCard({required this.job});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.compact();
    String salary = '';
    if (job.salaryMin != null && job.salaryMax != null) {
      salary =
          '${job.currency} ${formatter.format(job.salaryMin)} — ${formatter.format(job.salaryMax)}';
    } else if (job.salaryMin != null) {
      salary = 'From ${job.currency} ${formatter.format(job.salaryMin)}';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.success.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.payments_outlined, color: AppTheme.success),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Salary range',
                style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              ),
              Text(
                salary,
                style: const TextStyle(
                  color: AppTheme.success,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Skills animate in one by one
class _AnimatedSkillsList extends StatelessWidget {
  final List<String> skills;
  final AnimationController controller;

  const _AnimatedSkillsList({required this.skills, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: skills.asMap().entries.map((entry) {
        final index = entry.key;
        final skill = entry.value;
        final delay = 0.4 + (index * 0.05);

        final anim = CurvedAnimation(
          parent: controller,
          curve: Interval(
            delay.clamp(0.0, 0.9),
            (delay + 0.2).clamp(0.0, 1.0),
            curve: Curves.easeOutBack,
          ),
        );

        return ScaleTransition(
          scale: anim,
          child: FadeTransition(
            opacity: anim,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.border),
              ),
              child: Text(
                skill,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppTheme.textPrimary,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
