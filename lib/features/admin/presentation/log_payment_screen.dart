import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/shared/widgets/gradient_button.dart';

class LogPaymentScreen extends ConsumerWidget {
  const LogPaymentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log Payment')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Amount',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const TextField(
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: '0.00',
                  prefixIcon: Icon(Icons.attach_money_rounded),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Payment Method',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Cash', 'Card', 'Transfer', 'Online'].map((m) {
                  return ChoiceChip(
                    label: Text(m),
                    selected: m == 'Cash',
                    onSelected: (_) {},
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: m == 'Cash'
                          ? AppColors.primary
                          : AppColors.onSurfaceVariant,
                    ),
                    side: BorderSide(
                      color: m == 'Cash'
                          ? AppColors.primary
                          : AppColors.outlineVariant,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text(
                'Date',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const TextField(
                readOnly: true,
                decoration: InputDecoration(
                  hintText: 'Select date',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Note',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Add a note (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),
              GradientButton(
                label: 'Log Payment',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
