import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/ventvo_colors.dart';
import '../providers/space_provider.dart';
import '../widgets/space_card.dart';
import 'space_screen.dart';

class SpacesScreen extends ConsumerWidget {
  const SpacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacesAsync = ref.watch(spaceProvider);

    return Scaffold(
      backgroundColor: VentvoColors.background,
      appBar: AppBar(
        backgroundColor: VentvoColors.background,
        elevation: 0,
        title: const Text(
          'Spaces',
          style: TextStyle(
            color: VentvoColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: VentvoColors.textPrimary),
      ),
      body: spacesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: VentvoColors.primary),
        ),
        error: (_, _) => const Center(
          child: Text(
            'Unable to load Spaces.',
            style: TextStyle(color: VentvoColors.textSecondary),
          ),
        ),
        data: (spaces) {
          if (spaces.isEmpty) {
            return const Center(
              child: Text(
                'No Spaces yet.',
                style: TextStyle(color: VentvoColors.textMuted, fontSize: 17),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: spaces.length,
            itemBuilder: (context, index) {
              final space = spaces[index];
              return SpaceCard(
                space: space,
                onTap: () => SpaceScreen.open(context, space),
              );
            },
          );
        },
      ),
    );
  }
}
