import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../task_editor_sheet.dart';
import '../task_providers.dart';

/// The always-visible "type and hit enter" field at the bottom of the tasks
/// screen. The tune button opens the full editor for more detail.
class QuickAddBar extends ConsumerStatefulWidget {
  const QuickAddBar({super.key, this.dueDay});

  /// New tasks are due on this day (`null` = no date).
  final DateTime? dueDay;

  @override
  ConsumerState<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends ConsumerState<QuickAddBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
    _controller.clear();
    setState(() {});
    await ref
        .read(taskControllerProvider)
        .quickAdd(title, dueDay: widget.dueDay);
    // Keep the keyboard up so several tasks can be added in a row.
    _focus.requestFocus();
  }

  void _openEditor() {
    final title = _controller.text.trim();
    _controller.clear();
    _focus.unfocus();
    setState(() {});
    showTaskEditor(context, initialTitle: title, initialDueDay: widget.dueDay);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final hasText = _controller.text.trim().isNotEmpty;

    return Material(
      color: scheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.quickAddHint,
                  prefixIcon: const Icon(Icons.add_task_rounded),
                  isDense: true,
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: hasText
                  ? IconButton.filled(
                      key: const ValueKey('send'),
                      tooltip: l10n.add,
                      onPressed: _submit,
                      icon: const Icon(Icons.arrow_upward_rounded),
                    )
                  : IconButton.filledTonal(
                      key: const ValueKey('details'),
                      tooltip: l10n.newTask,
                      onPressed: _openEditor,
                      icon: const Icon(Icons.tune_rounded),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
