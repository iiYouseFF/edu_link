import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/shared/widgets/gradient_button.dart';
import 'auth_provider.dart';

class TeacherProfileSetupScreen extends ConsumerStatefulWidget {
  const TeacherProfileSetupScreen({super.key});

  @override
  ConsumerState<TeacherProfileSetupScreen> createState() =>
      _TeacherProfileSetupScreenState();
}

class _TeacherProfileSetupScreenState
    extends ConsumerState<TeacherProfileSetupScreen> {
  final _bioCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  bool _isLoading = false;
  String? _avatarUrl;

  static const _subjects = [
    'Mathematics', 'Physics', 'Chemistry', 'Biology',
    'English', 'Arabic', 'French', 'Computer Science',
    'History', 'Geography', 'Economics', 'Other',
  ];

  @override
  void dispose() {
    _bioCtrl.dispose();
    _subjectCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      final userId = ref.read(currentUserIdProvider);
      if (userId == null) return;
      await ref.read(authRepositoryProvider).updateTeacherProfile(userId, {
        'bio': _bioCtrl.text.trim(),
        'subject': _subjectCtrl.text.trim(),
      });
      if (mounted) {
        ref.invalidate(currentUserProfileProvider);
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Setup')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Complete Your Profile',
                  style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 8),
              Text(
                'Help students find you',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 32),
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.outlineVariant, width: 2),
                      ),
                      child: _avatarUrl != null
                          ? const Icon(Icons.person, size: 48, color: AppColors.onSurfaceVariant)
                          : const Icon(Icons.person_add_rounded,
                              size: 48, color: AppColors.onSurfaceVariant),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt_rounded,
                            size: 16, color: AppColors.surface),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text('Subject', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _subjects.map((s) {
                  final selected = _subjectCtrl.text == s;
                  return ChoiceChip(
                    label: Text(s),
                    selected: selected,
                    onSelected: (_) => setState(() => _subjectCtrl.text = s),
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.outlineVariant,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text('Bio', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              TextFormField(
                controller: _bioCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Tell students about your teaching experience...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),
              GradientButton(
                label: 'Complete Setup',
                isLoading: _isLoading,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
