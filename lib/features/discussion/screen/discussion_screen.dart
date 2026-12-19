import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/ventvo_colors.dart';
import '../../spaces/models/space.dart';
import '../../spaces/providers/space_provider.dart';
import '../../ventvo_voice/models/vent.dart';

class DiscussionScreen extends ConsumerStatefulWidget {
  final Vent vent;

  const DiscussionScreen({
    super.key,
    required this.vent,
  });

  @override
  ConsumerState<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends ConsumerState<DiscussionScreen> {
  final TextEditingController controller = TextEditingController();

  final List<String> responses = [
    'I understand what you mean.',
    "You don't have to figure everything out at once.",
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void addResponse() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      responses.add(text);
      controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final spacesAsync = ref.watch(spaceProvider);
    final spaces = spacesAsync.asData?.value ?? const <Space>[];

    final space = spaces
        .where((item) => item.id == widget.vent.spaceId)
        .firstOrNull;

    final isOpenDiscussion = space?.isOpenDiscussion ?? false;

    return Scaffold(
      backgroundColor: VentvoColors.background,
      appBar: AppBar(
        backgroundColor: VentvoColors.background,
        elevation: 0,
        title: const Text(
          'Open Discussion',
          style: TextStyle(
            color: VentvoColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: VentvoColors.textPrimary,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '\u25C7 ${widget.vent.voiceMark}',
                  style: const TextStyle(
                    color: VentvoColors.textSecondary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.vent.content,
                  style: const TextStyle(
                    color: VentvoColors.textPrimary,
                    fontSize: 19,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: VentvoColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: VentvoColors.border),
                  ),
                  child: const Text(
                    'Open Discussion',
                    style: TextStyle(
                      color: VentvoColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Divider(
                  color: VentvoColors.border,
                ),
                const SizedBox(height: 20),
                Text(
                  isOpenDiscussion
                      ? 'Voices in the discussion'
                      : 'This Space is not open for discussion.',
                  style: const TextStyle(
                    color: VentvoColors.textSecondary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isOpenDiscussion) ...[
                  const SizedBox(height: 15),
                  ...responses.map(
                    (response) => Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: VentvoColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: VentvoColors.border),
                      ),
                      child: Text(
                        response,
                        style: const TextStyle(
                          color: VentvoColors.textPrimary,
                          fontSize: 16,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isOpenDiscussion)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: const BoxDecoration(
                color: VentvoColors.background,
                border: Border(
                  top: BorderSide(color: VentvoColors.border),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: const TextStyle(
                        color: VentvoColors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Add your perspective...',
                        hintStyle: TextStyle(
                          color: VentvoColors.textMuted,
                        ),
                        filled: true,
                        fillColor: VentvoColors.surfaceElevated,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(22),
                          ),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: addResponse,
                    icon: const Icon(
                      Icons.arrow_upward,
                      color: VentvoColors.primary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
