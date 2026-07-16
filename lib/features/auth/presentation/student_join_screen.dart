import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/core/supabase/supabase_client.dart';
import 'package:edu_link/shared/widgets/gradient_button.dart';
import 'auth_provider.dart';

class StudentJoinScreen extends ConsumerStatefulWidget {
  const StudentJoinScreen({super.key});

  @override
  ConsumerState<StudentJoinScreen> createState() => _StudentJoinScreenState();
}

class _StudentJoinScreenState extends ConsumerState<StudentJoinScreen> {
  final _codeCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _joinGroup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final result = await supabase.functions.invoke(
        'verify-invite-code',
        body: {'code': _codeCtrl.text.trim()},
      );
      if (mounted) {
        final data = result.data;
        if (data['error'] != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['error'].toString().replaceAll('_', ' '))),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Joined "${data['group_name']}" by ${data['teacher_name']}!'),
              backgroundColor: AppColors.success,
            ),
          );
          context.go('/register?role=student');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.go('/role-selection'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Join a Class', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 8),
                Text(
                  'Enter the invite code from your teacher',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),
                const Spacer(flex: 2),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.vpn_key_rounded,
                            color: AppColors.primary, size: 36),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _codeCtrl,
                        textAlign: TextAlign.center,
                        textCapitalization: TextCapitalization.characters,
                        style: const TextStyle(
                          fontFamily: 'NunitoSans',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 8,
                          color: AppColors.onSurface,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'CODE',
                          hintStyle: TextStyle(letterSpacing: 8),
                          prefixIcon: null,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Enter invite code';
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      GradientButton(
                        label: 'Join Group',
                        isLoading: _isLoading,
                        onPressed: _joinGroup,
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 2),
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: AppColors.surfaceLight,
                          title: const Text('How do I get a code?'),
                          content: const Text(
                            'Ask your teacher to share their class invite code with you. '
                            'You can find it in the class settings or ask them directly.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Got it',
                                  style: TextStyle(color: AppColors.primary)),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.help_outline, size: 18),
                    label: const Text('How do I get a code?'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
