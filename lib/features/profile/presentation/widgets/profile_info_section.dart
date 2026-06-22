import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/profile_entity.dart';

class ProfileInfoSection extends StatelessWidget {
  final ProfileEntity profile;

  const ProfileInfoSection({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (profile.bio != null && profile.bio!.isNotEmpty)
            Text(
              profile.bio!,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                height: 1.6,
              ),
            )
          else
            const Text(
              'No bio added yet',
              style: TextStyle(
                  color: AppTheme.textSecondary, fontStyle: FontStyle.italic),
            ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          _InfoRow(
            icon: Icons.work_history_outlined,
            label: 'Experience',
            value:
                '${profile.yearsOfExperience} year${profile.yearsOfExperience == 1 ? '' : 's'}',
          ),
          if (profile.linkedInUrl != null) ...[
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.link_outlined,
              label: 'LinkedIn',
              value: profile.linkedInUrl!,
              isLink: true,
            ),
          ],
          if (profile.gitHubUrl != null) ...[
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.code_outlined,
              label: 'GitHub',
              value: profile.gitHubUrl!,
              isLink: true,
            ),
          ],
          if (profile.resumeUrl != null) ...[
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.description_outlined,
              label: 'Resume',
              value: 'View resume',
              isLink: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLink;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLink = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.textSecondary),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isLink ? AppTheme.primary : AppTheme.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
