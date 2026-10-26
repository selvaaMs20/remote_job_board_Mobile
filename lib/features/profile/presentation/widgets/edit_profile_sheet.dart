import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/skill_model.dart';
import '../../domain/entities/profile_entity.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class EditProfileSheet extends StatefulWidget {
  final ProfileEntity profile;
  final List<SkillModel> availableSkills;

  const EditProfileSheet({
    super.key,
    required this.profile,
    required this.availableSkills,
  });

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late TextEditingController _titleController;
  late TextEditingController _bioController;
  late TextEditingController _locationController;
  late TextEditingController _linkedInController;
  late TextEditingController _gitHubController;
  late int _yearsOfExperience;
  late bool _openToWork;
  late List<String> _selectedSkillIds;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.profile.title);
    _bioController = TextEditingController(text: widget.profile.bio);
    _locationController = TextEditingController(text: widget.profile.location);
    _linkedInController =
        TextEditingController(text: widget.profile.linkedInUrl);
    _gitHubController = TextEditingController(text: widget.profile.gitHubUrl);
    _yearsOfExperience = widget.profile.yearsOfExperience;
    _openToWork = widget.profile.openToWork;

    // Pre-select skills that match profile skills by name
    _selectedSkillIds = widget.availableSkills
        .where((s) => widget.profile.skills.contains(s.name))
        .map((s) => s.id)
        .toList();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _linkedInController.dispose();
    _gitHubController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state.status == ProfileStatus.updateSuccess) {
          Navigator.pop(context);
        }
      },
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  const Text(
                    'Edit profile',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  BlocBuilder<ProfileBloc, ProfileState>(
                    builder: (context, state) {
                      return TextButton(
                        onPressed: state.status == ProfileStatus.updating
                            ? null
                            : _submit,
                        child: state.status == ProfileStatus.updating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Save'),
                      );
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FormField(
                      label: 'Job title',
                      controller: _titleController,
                      hint: 'e.g. Flutter Developer',
                    ),
                    const SizedBox(height: 16),
                    _FormField(
                      label: 'Bio',
                      controller: _bioController,
                      hint: 'Tell recruiters about yourself...',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    _FormField(
                      label: 'Location',
                      controller: _locationController,
                      hint: 'e.g. Coimbatore, Tamil Nadu',
                    ),
                    const SizedBox(height: 16),

                    // Years of experience
                    const Text(
                      'Years of experience',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '$_yearsOfExperience yr${_yearsOfExperience == 1 ? '' : 's'}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: AppTheme.primary,
                          ),
                        ),
                        Expanded(
                          child: Slider(
                            value: _yearsOfExperience.toDouble(),
                            min: 0,
                            max: 20,
                            divisions: 20,
                            activeColor: AppTheme.primary,
                            onChanged: (v) =>
                                setState(() => _yearsOfExperience = v.round()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _FormField(
                      label: 'LinkedIn URL',
                      controller: _linkedInController,
                      hint: 'https://linkedin.com/in/...',
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 16),
                    _FormField(
                      label: 'GitHub URL',
                      controller: _gitHubController,
                      hint: 'https://github.com/...',
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 16),

                    // Open to work toggle
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.work_outline,
                              color: AppTheme.textSecondary),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Open to work',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Let recruiters know you are available',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _openToWork,
                            activeThumbColor: AppTheme.primary,
                            onChanged: (v) => setState(() => _openToWork = v),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Skills picker
                    const Text(
                      'Skills',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _SkillsPicker(
                      availableSkills: widget.availableSkills,
                      selectedIds: _selectedSkillIds,
                      onChanged: (ids) =>
                          setState(() => _selectedSkillIds = ids),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    context.read<ProfileBloc>().add(
          ProfileUpdateRequested(
            title: _titleController.text.trim().isEmpty
                ? null
                : _titleController.text.trim(),
            bio: _bioController.text.trim().isEmpty
                ? null
                : _bioController.text.trim(),
            location: _locationController.text.trim().isEmpty
                ? null
                : _locationController.text.trim(),
            yearsOfExperience: _yearsOfExperience,
            linkedInUrl: _linkedInController.text.trim().isEmpty
                ? null
                : _linkedInController.text.trim(),
            gitHubUrl: _gitHubController.text.trim().isEmpty
                ? null
                : _gitHubController.text.trim(),
            openToWork: _openToWork,
            skillIds: _selectedSkillIds,
          ),
        );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;

  const _FormField({
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

class _SkillsPicker extends StatelessWidget {
  final List<SkillModel> availableSkills;
  final List<String> selectedIds;
  final ValueChanged<List<String>> onChanged;

  const _SkillsPicker({
    required this.availableSkills,
    required this.selectedIds,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: availableSkills.map((skill) {
        final isSelected = selectedIds.contains(skill.id);
        return GestureDetector(
          onTap: () {
            final updated = List<String>.from(selectedIds);
            if (isSelected) {
              updated.remove(skill.id);
            } else {
              updated.add(skill.id);
            }
            onChanged(updated);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primary : AppTheme.background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? AppTheme.primary : AppTheme.border,
              ),
            ),
            child: Text(
              skill.name,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
