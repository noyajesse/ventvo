import 'package:flutter/material.dart';

import '../../../core/theme/ventvo_colors.dart';

class CrashOutNoEncounterScreen extends StatelessWidget {
  const CrashOutNoEncounterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VentvoColors.background,
      appBar: AppBar(
        backgroundColor: VentvoColors.background,
        elevation: 0,
        title: const Text(
          'Crash Out',
          style: TextStyle(
            color: VentvoColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: [
              const Spacer(),
              const Icon(
                Icons.cloud_done_outlined,
                color: VentvoColors.textSecondary,
                size: 54,
              ),
              const SizedBox(height: 30),
              const Text(
                'You let it out.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: VentvoColors.textPrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Nothing meaningful on the other side surfaced yet.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: VentvoColors.textMuted,
                  fontSize: 17,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: VentvoColors.textPrimary,
                    side: const BorderSide(color: VentvoColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
