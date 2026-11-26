import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/platform/voice_notes.dart';
import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/rating_picker.dart';
import '../../../l10n/l10n.dart';
import '../domain/diary.dart';
import '../domain/diary_templates.dart';
import 'diary_providers.dart';
import 'pin_pad.dart';
import 'voice_notes_section.dart';

/// Formats an entry for sharing as plain text.
String diaryShareText(AppLocalizations l10n, DiaryEntry entry) {
  final date = DateFormat.yMMMMEEEEd(l10n.localeName).format(entry.day);
  return [
    if (entry.title.isNotEmpty) entry.title,
    date,
    '',
    entry.body,
  ].join('\n');
}

/// The diary: private notes, locked with a PIN if the user sets one, and
/// shareable one entry at a time.
class DiaryScreen extends ConsumerStatefulWidget {
  const DiaryScreen({super.key});

  @override
  ConsumerState<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends ConsumerState<DiaryScreen> {
  late final AppLifecycleListener _lifecycle;
  String _query = '';

  @override
  void initState() {
    super.initState();
    // Leaving the app locks the diary again.
    _lifecycle = AppLifecycleListener(
      onHide: () => ref.read(diaryLockProvider.notifier).lock(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _setPin() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    String? first;
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (context, setState) => Scaffold(
            appBar: AppBar(),
            body: PinPad(
              key: ValueKey(first == null),
              title: first == null ? l10n.diaryNewPin : l10n.diaryConfirmPin,
              subtitle: l10n.diaryPinHint,
              onSubmit: (pin) async {
                if (first == null) {
                  setState(() => first = pin);
                  return true;
                }
                if (pin != first) {
                  setState(() => first = null);
                  return false;
                }
                await ref.read(diaryLockProvider.notifier).setPin(pin);
                if (context.mounted) Navigator.of(context).pop(true);
                return true;
              },
            ),
          ),
        ),
      ),
    );
    if (done ?? false) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.diaryPinSet)));
    }
  }

  void _open(DiaryEntry? entry) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DiaryEditorScreen(entry: entry)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lock = ref.watch(diaryLockProvider);

    if (!lock.isOpen) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.diaryTitle)),
        body: PinPad(
          title: l10n.diaryLocked,
          onSubmit: (pin) async =>
              ref.read(diaryLockProvider.notifier).unlock(pin),
        ),
      );
    }

    final all = ref.watch(diaryEntriesProvider).value ?? const <DiaryEntry>[];
    final q = _query.trim().toLowerCase();
    final entries = [
      for (final e in all)
        if (q.isEmpty ||
            e.title.toLowerCase().contains(q) ||
            e.body.toLowerCase().contains(q))
          e,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.diaryTitle),
        actions: [
          if (lock.hasPin)
            IconButton(
              tooltip: l10n.diaryLockNow,
              icon: const Icon(Icons.lock_outline_rounded),
              onPressed: () => ref.read(diaryLockProvider.notifier).lock(),
            ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              switch (value) {
                case 'pin':
                  await _setPin();
                case 'remove':
                  await ref.read(diaryLockProvider.notifier).removePin();
                case 'share':
                  await SharePlus.instance.share(
                    ShareParams(
                      text: [
                        for (final e in all) diaryShareText(l10n, e),
                      ].join('\n\n———\n\n'),
                      subject: l10n.diaryTitle,
                    ),
                  );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'pin',
                child: Text(lock.hasPin ? l10n.diaryChangePin : l10n.diarySetPin),
              ),
              if (lock.hasPin)
                PopupMenuItem(value: 'remove', child: Text(l10n.diaryRemovePin)),
              if (all.isNotEmpty)
                PopupMenuItem(value: 'share', child: Text(l10n.diaryShareAll)),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(null),
        icon: const Icon(Icons.edit_rounded),
        label: Text(l10n.diaryWrite),
      ),
      body: all.isEmpty
          ? EmptyState(
              icon: Icons.auto_stories_rounded,
              title: l10n.diaryEmptyTitle,
              message: l10n.diaryEmptyMessage,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [
                if (!lock.hasPin)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      onTap: _setPin,
                      child: Row(
                        children: [
                          Icon(Icons.lock_open_rounded, color: scheme.primary),
                          const SizedBox(width: 12),
                          Expanded(child: Text(l10n.diaryLockSuggestion)),
                        ],
                      ),
                    ),
                  ),
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: l10n.diarySearch,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 12),
                for (final (i, e) in entries.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FadeSlideIn(
                      index: i.clamp(0, 8),
                      child: AppCard(
                        onTap: () => _open(e),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (e.pinned)
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      end: 6,
                                    ),
                                    child: Icon(
                                      Icons.push_pin_rounded,
                                      size: 16,
                                      color: scheme.primary,
                                    ),
                                  ),
                                Expanded(
                                  child: Text(
                                    DateFormat.yMMMEd(
                                      l10n.localeName,
                                    ).format(e.day),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (e.mood != null)
                                  Icon(
                                    RatingPicker.faces[e.mood! - 1],
                                    size: 20,
                                    color: scheme.onSurfaceVariant,
                                  ),
                              ],
                            ),
                            if (e.title.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                e.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              e.body,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Writes a new entry or edits [entry]. Saves when leaving the screen.
class DiaryEditorScreen extends ConsumerStatefulWidget {
  const DiaryEditorScreen({super.key, this.entry});

  final DiaryEntry? entry;

  @override
  ConsumerState<DiaryEditorScreen> createState() => _DiaryEditorScreenState();
}

class _DiaryEditorScreenState extends ConsumerState<DiaryEditorScreen> {
  late final TextEditingController _title = TextEditingController(
    text: widget.entry?.title ?? '',
  );
  late final TextEditingController _body = TextEditingController(
    text: widget.entry?.body ?? '',
  );
  late int? _mood = widget.entry?.mood;
  late bool _pinned = widget.entry?.pinned ?? false;
  late DateTime _day =
      widget.entry?.day ?? dateOnly(ref.read(clockProvider)());
  late final String _id = widget.entry?.id ?? newId();
  bool _deleted = false;
  int _voiceCount = 0;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  DiaryEntry get _entry {
    final now = ref.read(clockProvider)();
    return DiaryEntry(
      id: _id,
      day: _day,
      title: _title.text.trim(),
      body: _body.text.trim(),
      mood: _mood,
      pinned: _pinned,
      createdAt: widget.entry?.createdAt ?? now,
      updatedAt: now,
    );
  }

  Future<void> _save() async {
    if (_deleted) return;
    if (_body.text.trim().isEmpty &&
        _title.text.trim().isEmpty &&
        _voiceCount == 0) {
      return;
    }
    await ref.read(diaryRepositoryProvider).save(_entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _save();
      },
      child: Scaffold(
        appBar: AppBar(
          title: TextButton.icon(
            icon: const Icon(Icons.calendar_today_rounded, size: 18),
            label: Text(DateFormat.yMMMEd(l10n.localeName).format(_day)),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _day,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) setState(() => _day = picked);
            },
          ),
          actions: [
            IconButton(
              tooltip: l10n.diaryPin,
              isSelected: _pinned,
              icon: const Icon(Icons.push_pin_outlined),
              selectedIcon: const Icon(Icons.push_pin_rounded),
              onPressed: () => setState(() => _pinned = !_pinned),
            ),
            IconButton(
              tooltip: l10n.diaryShare,
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: () => SharePlus.instance.share(
                ShareParams(text: diaryShareText(l10n, _entry)),
              ),
            ),
            if (widget.entry != null)
              IconButton(
                tooltip: l10n.delete,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  _deleted = true;
                  await VoiceNotes.deleteAllFor(_id);
                  await ref.read(diaryRepositoryProvider).delete(_id);
                  navigator.pop();
                },
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextField(
              controller: _title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              decoration: InputDecoration(
                hintText: l10n.diaryTitleHint,
                filled: false,
                border: InputBorder.none,
              ),
            ),
            RatingPicker(
              value: _mood,
              onChanged: (v) => setState(() => _mood = v),
            ),
            if (_body.text.trim().isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final template in [
                      DiaryTemplate(
                        title: l10n.diaryTemplateQuickTitle,
                        prompts: [
                          l10n.diaryQuickQ1,
                          l10n.diaryQuickQ2,
                          l10n.diaryQuickQ3,
                        ],
                      ),
                      DiaryTemplate(
                        title: l10n.diaryTemplateGratitudeTitle,
                        prompts: [
                          l10n.diaryGratitude1,
                          l10n.diaryGratitude2,
                          l10n.diaryGratitude3,
                        ],
                      ),
                    ])
                      ActionChip(
                        key: Key('diary-template-${template.title}'),
                        avatar: const Icon(Icons.edit_note_rounded, size: 18),
                        label: Text(template.title),
                        onPressed: () => setState(() {
                          if (_title.text.trim().isEmpty) {
                            _title.text = template.title;
                          }
                          _body.text = '${template.body}\n';
                          _body.selection = TextSelection.collapsed(
                            offset: _body.text.length,
                          );
                        }),
                      ),
                  ],
                ),
              ),
            TextField(
              controller: _body,
              autofocus: widget.entry == null,
              minLines: 12,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
              decoration: InputDecoration(
                hintText: l10n.diaryBodyHint,
                filled: false,
                border: InputBorder.none,
              ),
              onChanged: (_) => setState(() {}),
            ),
            VoiceNotesSection(
              entryId: _id,
              onChanged: (n) => _voiceCount = n,
            ),
            Text(
              l10n.wordCount(_entry.wordCount),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
