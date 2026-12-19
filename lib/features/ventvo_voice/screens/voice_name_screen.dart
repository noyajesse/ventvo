import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/ventvo_colors.dart';
import '../providers/voice_provider.dart';
import 'voice_birth_screen.dart';

class VoiceNameScreen extends ConsumerStatefulWidget {
  const VoiceNameScreen({super.key});

  @override
  ConsumerState<VoiceNameScreen> createState() => _VoiceNameScreenState();
}

class _VoiceNameScreenState extends ConsumerState<VoiceNameScreen> {
  String? selectedName;

  final names = const [
    {
      'name': 'VAELOR',
      'meaning': 'A Voice shaped by reflection.',
    },
    {
      'name': 'NYVEN',
      'meaning': 'A Voice shaped by discovery.',
    },
    {
      'name': 'AUREN',
      'meaning': 'A Voice shaped by connection.',
    },
  ];

  Future<void> _continue() async {
    final name = selectedName;
    if (name == null) return;

    await ref.read(ventvoVoiceProvider.notifier).updateName(name);
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const VoiceBirthScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VentvoColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Your Voice has found its name.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: VentvoColors.textPrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Choose the name that feels connected to your Voice.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: VentvoColors.textSecondary,
                  fontSize: 17,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),
              ...names.map((item) {
                final selected = selectedName == item['name'];

                return GestureDetector(
                  onTap: () => setState(() => selectedName = item['name']),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 18),
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: selected
                          ? VentvoColors.primary.withValues(alpha: 0.16)
                          : VentvoColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? VentvoColors.primary
                            : VentvoColors.border,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          item['name']!,
                          style: const TextStyle(
                            color: VentvoColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['meaning']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: VentvoColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: selectedName == null ? null : _continue,
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 17),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
