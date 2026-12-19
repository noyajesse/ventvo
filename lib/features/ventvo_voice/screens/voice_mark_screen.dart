import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/ventvo_colors.dart';
import '../providers/voice_provider.dart';
import 'voice_name_screen.dart';

class VoiceMarkScreen extends ConsumerStatefulWidget {
  const VoiceMarkScreen({super.key});

  @override
  ConsumerState<VoiceMarkScreen> createState() => _VoiceMarkScreenState();
}

class _VoiceMarkScreenState extends ConsumerState<VoiceMarkScreen> {
  String? selectedMark;

  final List<String> marks = [
    '\u25C7',
    '\u25C8',
    '\u25B3',
    '\u25CB',
    '\u223F',
    '\u2726',
  ];

  Future<void> _continue() async {
    final mark = selectedMark;
    if (mark == null) return;

    await ref.read(ventvoVoiceProvider.notifier).updateMark(mark);
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const VoiceNameScreen(),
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
                'Choose your mark.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: VentvoColors.textPrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Every Voice carries a symbol.\n'
                'Choose the mark that represents yours.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: VentvoColors.textSecondary,
                  fontSize: 17,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 50),
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: marks.map(_mark).toList(),
              ),
              const SizedBox(height: 50),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: selectedMark == null ? null : _continue,
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mark(String symbol) {
    final selected = selectedMark == symbol;

    return GestureDetector(
      onTap: () => setState(() => selectedMark = symbol),
      child: Container(
        height: 70,
        width: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected
              ? VentvoColors.primary.withValues(alpha: 0.18)
              : VentvoColors.surface,
          border: Border.all(
            color: selected ? VentvoColors.primary : VentvoColors.border,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            symbol,
            style: TextStyle(
              color: selected
                  ? VentvoColors.textPrimary
                  : VentvoColors.textSecondary,
              fontSize: 30,
            ),
          ),
        ),
      ),
    );
  }
}
