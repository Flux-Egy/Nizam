import 'package:material_ui/material_ui.dart';

import '../../../core/backup/backup_crypto.dart';
import '../../../l10n/l10n.dart';

/// Asks for the password to put on a new backup.
///
/// Returns null when the user backs out, so the caller simply does nothing.
Future<String?> askNewBackupPassword(BuildContext context) =>
    showDialog<String>(
      context: context,
      builder: (context) => const _BackupPasswordDialog(creating: true),
    );

/// Asks for the password of an existing backup.
///
/// [error] is shown under the field, so a wrong password is answered in the
/// same dialog instead of an error that closes it.
Future<String?> askBackupPassword(BuildContext context, {String? error}) =>
    showDialog<String>(
      context: context,
      builder: (context) => _BackupPasswordDialog(creating: false, error: error),
    );

class _BackupPasswordDialog extends StatefulWidget {
  const _BackupPasswordDialog({required this.creating, this.error});

  /// A new password (asked twice) rather than an existing one.
  final bool creating;
  final String? error;

  @override
  State<_BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<_BackupPasswordDialog> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final password = _password.text;
    if (widget.creating) {
      if (password.length < BackupCrypto.minPasswordLength) {
        setState(() => _error = l10n.backupPasswordTooShort);
        return;
      }
      if (password != _confirm.text) {
        setState(() => _error = l10n.backupPasswordMismatch);
        return;
      }
    } else if (password.isEmpty) {
      return;
    }
    Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = _error ?? widget.error;
    return AlertDialog(
      icon: Icon(
        widget.creating ? Icons.lock_outline_rounded : Icons.lock_open_rounded,
      ),
      title: Text(
        widget.creating ? l10n.backupPasswordTitle : l10n.restorePasswordTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.creating
                ? l10n.backupPasswordMessage
                : l10n.restorePasswordMessage,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('backup-password'),
            controller: _password,
            autofocus: true,
            obscureText: true,
            textInputAction: widget.creating
                ? TextInputAction.next
                : TextInputAction.done,
            onSubmitted: widget.creating ? null : (_) => _submit(),
            decoration: InputDecoration(labelText: l10n.backupPasswordLabel),
          ),
          if (widget.creating) ...[
            const SizedBox(height: 8),
            TextField(
              key: const Key('backup-password-confirm'),
              controller: _confirm,
              obscureText: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l10n.backupPasswordConfirmLabel,
              ),
            ),
          ],
          if (shown != null) ...[
            const SizedBox(height: 10),
            Text(
              shown,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.creating ? l10n.backupShare : l10n.backupRestore),
        ),
      ],
    );
  }
}
