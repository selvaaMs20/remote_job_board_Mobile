import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/application_entity.dart';
import '../bloc/application_bloc.dart';
import '../bloc/application_event.dart';
import '../bloc/application_state.dart';
import 'application_success_view.dart';

class ApplyBottomSheet extends StatelessWidget {
  final String jobPostId;
  final String jobTitle;
  final String companyName;

  const ApplyBottomSheet({
    super.key,
    required this.jobPostId,
    required this.jobTitle,
    required this.companyName,
  });

  static Future<ApplicationEntity?> show(
    BuildContext context, {
    required String jobPostId,
    required String jobTitle,
    required String companyName,
  }) {
    return showModalBottomSheet<ApplicationEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider(
        create: (_) => sl<ApplicationBloc>(),
        child: ApplyBottomSheet(
          jobPostId: jobPostId,
          jobTitle: jobTitle,
          companyName: companyName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ApplicationBloc, ApplicationState>(
      listener: (context, state) {
        if (state.status == ApplicationStatus.submitFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Failed to apply'),
              backgroundColor: AppTheme.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        // Show success view after submission
        if (state.status == ApplicationStatus.submitSuccess) {
          return ApplicationSuccessView(
            jobTitle: jobTitle,
            companyName: companyName,
            onDone: () => Navigator.pop(context, state.submittedApplication),
          );
        }

        return _ApplyFormSheet(
          jobPostId: jobPostId,
          jobTitle: jobTitle,
          companyName: companyName,
        );
      },
    );
  }
}

class _ApplyFormSheet extends StatefulWidget {
  final String jobPostId;
  final String jobTitle;
  final String companyName;

  const _ApplyFormSheet({
    required this.jobPostId,
    required this.jobTitle,
    required this.companyName,
  });

  @override
  State<_ApplyFormSheet> createState() => _ApplyFormSheetState();
}

class _ApplyFormSheetState extends State<_ApplyFormSheet>
    with SingleTickerProviderStateMixin {
  final _coverLetterController = TextEditingController();
  late AnimationController _controller;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _coverLetterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Job info
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        widget.companyName.isNotEmpty
                            ? widget.companyName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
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
                          widget.jobTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          widget.companyName,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              const Text(
                'Cover letter',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Optional — but recommended',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _coverLetterController,
                maxLines: 5,
                maxLength: 2000,
                decoration: const InputDecoration(
                  hintText:
                      'Tell the recruiter why you are a great fit for this role...',
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 20),

              BlocBuilder<ApplicationBloc, ApplicationState>(
                builder: (context, state) {
                  final isSubmitting =
                      state.status == ApplicationStatus.submitting;

                  return ElevatedButton(
                    onPressed: isSubmitting
                        ? null
                        : () {
                            context.read<ApplicationBloc>().add(
                                  ApplicationSubmitted(
                                    jobPostId: widget.jobPostId,
                                    coverLetter:
                                        _coverLetterController.text.trim(),
                                  ),
                                );
                          },
                    child: isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Submit application'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
