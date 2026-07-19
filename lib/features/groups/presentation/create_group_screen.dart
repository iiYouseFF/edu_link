import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/shared/widgets/gradient_button.dart';

class CreateGroupScreen extends ConsumerWidget {
  const CreateGroupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Group')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Group Name',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const TextField(
                decoration: InputDecoration(
                  hintText: 'Enter group name',
                  prefixIcon: Icon(Icons.group_add_outlined),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Subjects',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'Math', 'Physics', 'Chemistry', 'Biology',
                  'English', 'History', 'Geography', 'CS',
                ].map((s) {
                  final selected = s == 'Math';
                  return ChoiceChip(
                    label: Text(s),
                    selected: selected,
                    onSelected: (_) {},
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: selected ? AppColors.primary : AppColors.onSurfaceVariant,
                    ),
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.outlineVariant,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text(
                'Schedule',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
                ].map((d) {
                  return FilterChip(
                    label: Text(d),
                    selected: false,
                    onSelected: (_) {},
                    backgroundColor: AppColors.surfaceLight,
                    checkmarkColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.outlineVariant),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const TextField(
                decoration: InputDecoration(
                  hintText: 'Session time (e.g. 10:00 - 12:00)',
                  prefixIcon: Icon(Icons.schedule_outlined),
                ),
              ),
              const SizedBox(height: 32),
              GradientButton(
                label: 'Create Group',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}

