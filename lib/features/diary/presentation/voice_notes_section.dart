import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../core/platform/voice_notes.dart';
import '../../../l10n/l10n.dart';

/// Record, play and delete the voice notes of one diary entry.
class VoiceNotesSection extends StatefulWidget {
  const VoiceNotesSection({
    super.key,
    required this.entryId,
    required this.onChanged,
  });

  final String entryId;

  /// Called with the number of notes after every change.
  final ValueChanged<int> onChanged;

  @override
  State<VoiceNotesSection> createState() => _VoiceNotesSectionState();
}

class _VoiceNotesSectionState extends State<VoiceNotesSection> {
  List<File> _files = const [];
  String? _recording;
  String? _playing;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    VoiceNotes.stopPlay();
    final rec = _recording;
    if (rec != null) VoiceNotes.stop(rec);
    super.dispose();
  }

  Future<void> _reload() async {
    final files = await VoiceNotes.listFor(widget.entryId);
    if (!mounted) return;
    setState(() => _files = files);
    widget.onChanged(files.length);
  }

  Future<void> _toggleRecord() async {
    final rec = _recording;
    if (rec != null) {
      await VoiceNotes.stop(rec);
      if (!mounted) return;
      setState(() => _recording = null);
      await _reload();
      return;
    }
    final path = await VoiceNotes.start(widget.entryId);
    if (!mounted) return;
    if (path == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.voiceNoteFailed)));
      return;
    }
    setState(() => _recording = path);
  }

  Future<void> _togglePlay(File file) async {
    if (_playing == file.path) {
      await VoiceNotes.stopPlay();
      if (mounted) setState(() => _playing = null);
      return;
    }
    final ok = await VoiceNotes.play(file.path);
    if (mounted) setState(() => _playing = ok ? file.path : null);
  }

  Future<void> _remove(File file) async {
    if (_playing == file.path) await VoiceNotes.stopPlay();
    await VoiceNotes.delete(file.path);
    if (mounted) setState(() => _playing = null);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final recording = _recording != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            FilledButton.tonalIcon(
              key: const Key('voice-record'),
              onPressed: _toggleRecord,
              icon: Icon(
                recording ? Icons.stop_rounded : Icons.mic_rounded,
                color: recording ? theme.colorScheme.error : null,
              ),
              label: Text(
                recording ? l10n.voiceNoteStop : l10n.voiceNoteRecord,
              ),
            ),
            if (_files.isNotEmpty) Text(l10n.voiceNotesCount(_files.length)),
          ],
        ),
        for (var i = 0; i < _files.length; i++)
          ListTile(
            key: Key('voice-note-$i'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: IconButton(
              icon: Icon(
                _playing == _files[i].path
                    ? Icons.pause_circle_outline_rounded
                    : Icons.play_circle_outline_rounded,
              ),
              onPressed: () => _togglePlay(_files[i]),
            ),
            title: Text(l10n.voiceNoteLabel(i + 1)),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _remove(_files[i]),
            ),
          ),
      ],
    );
  }
}
