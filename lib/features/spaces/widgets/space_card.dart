import 'package:flutter/material.dart';

import '../../../core/theme/ventvo_colors.dart';
import '../models/space.dart';

class SpaceCard extends StatelessWidget {
  final Space space;
  final VoidCallback? onTap;

  const SpaceCard({
    super.key,
    required this.space,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: VentvoColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: VentvoColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Text(
                space.isJustListen ? '\u{1F30A}' : '\u{1F4AC}',
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  space.modeLabel,
                  style: const TextStyle(
                    color: VentvoColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: VentvoColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
