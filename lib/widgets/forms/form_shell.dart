import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

Future<T?> showForm<T>(BuildContext context, Widget form) =>
    showDialog<T>(context: context, barrierDismissible: false, builder: (_) => form);

/// White rounded dialog with Save / Cancel. Validates, shows spinner & errors.
class FormShell extends StatefulWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final Future<void> Function() onSave;

  const FormShell({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    required this.onSave,
  });

  @override
  State<FormShell> createState() => _FormShellState();
}

class _FormShellState extends State<FormShell> {
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (!widget.formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: AppTheme.card(context),
    insetPadding: const EdgeInsets.all(16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Flexible(
            child: SingleChildScrollView(
              child: Form(
                key: widget.formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: widget.children),
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
            ),
          const SizedBox(height: 14),
          Row(children: [
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Save'),
            ),
            const SizedBox(width: 10),
            OutlinedButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
          ]),
        ]),
      ),
    ),
  );
}