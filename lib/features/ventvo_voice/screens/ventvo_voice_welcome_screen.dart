import 'package:flutter/material.dart';

import '../../../core/theme/ventvo_colors.dart';
import 'voice_discovery_screen.dart';

class VentvoVoiceWelcomeScreen extends StatelessWidget {
  const VentvoVoiceWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              VentvoColors.background,
              VentvoColors.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: VentvoColors.primary.withValues(alpha: 0.12),
                    border: Border.all(
                      color: VentvoColors.primary.withValues(alpha: 0.45),
                      width: 2,
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      '\u25CC',
                      style: TextStyle(
                        color: VentvoColors.textPrimary,
                        fontSize: 50,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                const Text(
                  'Welcome to Ventvo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: VentvoColors.textPrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Everyone has a voice.\n'
                  'Discover the one that will carry your thoughts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: VentvoColors.textSecondary,
                    fontSize: 18,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Your identity stays private.\n'
                  'Your Voice is what people know.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: VentvoColors.textMuted,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 50),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const VoiceDiscoveryScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Discover Your Voice',
                      style: TextStyle(
                        fontSize: 17,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
