import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/shared/widgets/gradient_button.dart';

class SessionRateScreen extends ConsumerWidget {
  final String groupId;

  const SessionRateScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Session Rate')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.cardGradient,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.monetization_on_outlined,
                      size: 40,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '\$0.00',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      'per session',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Set Rate',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const TextField(
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: '0.00',
                  prefixIcon: Icon(Icons.attach_money_rounded),
                  labelText: 'Session Rate',
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Rate Type',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Per Session', 'Per Month', 'Per Term'].map((t) {
                  return ChoiceChip(
                    label: Text(t),
                    selected: t == 'Per Session',
                    onSelected: (_) {},
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: t == 'Per Session'
                          ? AppColors.primary
                          : AppColors.onSurfaceVariant,
                    ),
                    side: BorderSide(
                      color: t == 'Per Session'
                          ? AppColors.primary
                          : AppColors.outlineVariant,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              Text(
                'Group ID: $groupId',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              GradientButton(
                label: 'Save Rate',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
