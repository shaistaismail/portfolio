import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

class AppField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxLines;
  final String? Function(String?)? validator;
  final TextInputType? keyboard;
  final String? hint;
  final AutovalidateMode? auto;

  const AppField({
    super.key,
    required this.label,
    required this.controller,
    this.maxLines = 1,
    this.validator,
    this.keyboard,
    this.hint,
    this.auto,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.muted(context))),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        keyboardType: keyboard,
        autovalidateMode: auto,
        decoration: InputDecoration(
          hintText: hint,
          errorStyle: TextStyle(color: Colors.red.shade600),
        ),
      ),
    ]),
  );
}

class FileField extends StatelessWidget {
  final String label;
  final String? fileName;
  final VoidCallback onPick;
  final VoidCallback? onClear;
  final String buttonText;

  const FileField({
    super.key,
    required this.label,
    required this.fileName,
    required this.onPick,
    this.onClear,
    this.buttonText = 'Choose file',
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.muted(context))),
      const SizedBox(height: 6),
      Row(children: [
        OutlinedButton(onPressed: onPick, child: Text(buttonText)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            (fileName == null || fileName!.isEmpty) ? 'No file chosen' : fileName!,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (onClear != null && fileName != null && fileName!.isNotEmpty)
          IconButton(onPressed: onClear, icon: const Icon(Icons.close_rounded, size: 18)),
      ]),
    ]),
  );
}