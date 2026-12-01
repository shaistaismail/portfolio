import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';

import '../../models/clint_feddback.dart';
import '../../providers/feedbackr_provider.dart';
import '../../providers/ui_provider.dart';
import '../common/app_card.dart';

import '../common/dialog.dart';
import '../common/section_shell.dart';
import '../forms/app_field.dart';

class ClientsSection extends StatefulWidget {
  const ClientsSection({super.key});

  @override
  State<ClientsSection> createState() => _ClientsSectionState();
}

class _ClientsSectionState extends State<ClientsSection> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _role = TextEditingController();
  final _msg = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    _msg.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    final fp = context.read<FeedbackProvider>();
    final ui = context.read<UiProvider>();
    final err = await fp.submit(
      name: _name.text.trim(),
      role: _role.text.trim(),
      message: _msg.text.trim(),
      rating: _rating,
    );
    if (err != null) {
      ui.showToast(err);
      return;
    }
    _name.clear();
    _role.clear();
    _msg.clear();
    setState(() => _rating = 5);
    _key.currentState?.reset();
    ui.showToast('Shukriya! Aapka feedback add ho gaya ✓');
  }

  String _date(DateTime? d) =>
      d == null ? '' : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final fp = context.watch<FeedbackProvider>();
    final ui = context.watch<UiProvider>();
    final accent = AppTheme.accent(context);
    final muted = AppTheme.muted(context);

    Widget stars(int n, {double size = 18}) => Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 1; i <= 5; i++)
        Icon(i <= n ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size, color: const Color(0xFFF5B50A)),
    ]);

    Widget card(ClientFeedback f) => AppCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: accent.withOpacity(0.15),
              child: Text(f.name.isEmpty ? '?' : f.name[0].toUpperCase(),
                  style: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 18)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(f.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                if (f.role.isNotEmpty) Text(f.role, style: TextStyle(color: muted, fontSize: 12.5)),
              ]),
            ),
            if (ui.editMode)
              IconButton(
                tooltip: 'Delete feedback',
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                onPressed: () async {
                  final p = context.read<FeedbackProvider>();
                  if (await confirmDialog(context, 'Ye feedback delete karna hai?')) {
                    try {
                      await p.remove(f.id);
                    } catch (e) {
                      ui.showToast('Delete nahi hua: $e');
                    }
                  }
                },
              ),
          ]),
          const SizedBox(height: 10),
          stars(f.rating),
          const SizedBox(height: 8),
          Text('"${f.message}"', style: const TextStyle(height: 1.5, fontSize: 15)),
          if (f.createdAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_date(f.createdAt), style: TextStyle(color: muted, fontSize: 12)),
            ),
        ]),
      ),
    );

    return SectionShell(
      id: 'clients',
      title: 'Clients',
      subtitle: fp.items.isEmpty
          ? 'What my clients say'
          : '★ ${fp.average.toStringAsFixed(1)}  ·  ${fp.items.length} feedback',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ---------- asli feedback ----------
        if (fp.loading)
          const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
        else if (fp.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text('Feedback load nahi hua: ${fp.error}',
                style: const TextStyle(color: Colors.red, fontSize: 12.5)),
          )
        else if (fp.items.isEmpty)
            AppCard(
              child: SizedBox(
                width: double.infinity,
                child: Column(children: [
                  const Text('💬', style: TextStyle(fontSize: 34)),
                  const SizedBox(height: 8),
                  Text('Abhi tak koi feedback nahi aaya.\nPehla feedback aap dein!',
                      textAlign: TextAlign.center, style: TextStyle(color: muted)),
                ]),
              ),
            )
          else
            for (final f in fp.items) card(f),

        // ---------- feedback form ----------
        const SizedBox(height: 8),
        AppCard(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _key,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('✍️ Apna feedback dein', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              const SizedBox(height: 14),
              AppField(
                label: 'Aapka naam',
                controller: _name,
                validator: (v) => (v == null || v.trim().length < 2) ? 'Naam likhein' : null,
              ),
              AppField(label: 'Role / Company (optional)', controller: _role, hint: 'e.g. CEO, ABC Company'),
              Text('Rating', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: muted)),
              const SizedBox(height: 4),
              Row(children: [
                for (var i = 1; i <= 5; i++)
                  GestureDetector(
                    onTap: () => setState(() => _rating = i),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 34, color: const Color(0xFFF5B50A)),
                    ),
                  ),
              ]),
              const SizedBox(height: 12),
              AppField(
                label: 'Feedback',
                controller: _msg,
                maxLines: 4,
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.length < 10) return 'Kam az kam 10 characters likhein';
                  if (t.length > 600) return 'Bohat lamba hai (max 600)';
                  return null;
                },
              ),
              FilledButton(
                onPressed: fp.sending ? null : _submit,
                child: fp.sending
                    ? const SizedBox(
                    width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Feedback'),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}