import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
// ✅ constants
import '../../core/contsatnt.dart';
import '../../core/utils.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/ui_provider.dart';
import '../common/dialog.dart';
// ✅ dialogs (s ke saath)
import '../forms/form_router.dart';

class ManageDialog extends StatefulWidget {
  const ManageDialog({super.key});

  @override
  State<ManageDialog> createState() => _ManageDialogState();
}

class _ManageDialogState extends State<ManageDialog> {
  ManageTab _tab = ManageTab.profile;

  @override
  Widget build(BuildContext context) {
    final accent = AppTheme.accent(context);
    return Dialog(
      backgroundColor: AppTheme.card(context),
      insetPadding: const EdgeInsets.all(14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(
                child: Text('🛠 Manage portfolio', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
            ]),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final t in ManageTab.values)
                ChoiceChip(
                  label: Text('${t.emoji} ${t.label}'.trim()),
                  selected: _tab == t,
                  showCheckmark: false,
                  selectedColor: accent,
                  labelStyle: TextStyle(color: _tab == t ? Colors.white : null, fontWeight: FontWeight.w600),
                  onSelected: (_) => setState(() => _tab = t),
                ),
            ]),
            const SizedBox(height: 14),
            Expanded(child: _body()),
          ]),
        ),
      ),
    );
  }

  Widget _body() {
    switch (_tab) {
      case ManageTab.profile:
        return const _ProfileTab();
      case ManageTab.uploads:
        return const _UploadsTab();
      case ManageTab.backup:
        return const _BackupTab();
      default:
        return _ListTab(tab: _tab);
    }
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Name, photo, about, years, contact, WhatsApp, typing words…',
        style: TextStyle(color: AppTheme.muted(context), fontSize: 15)),
    const SizedBox(height: 14),
    FilledButton(
      onPressed: () => openAddForm(context, ManageTab.profile),
      child: const Text('✏️ Edit profile'),
    ),
  ]);
}

class _ListTab extends StatelessWidget {
  final ManageTab tab;
  const _ListTab({required this.tab});

  @override
  Widget build(BuildContext context) {
    final pv = context.watch<PortfolioProvider>();
    final items = pv.entities(tab);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      FilledButton(onPressed: () => openAddForm(context, tab), child: const Text('+ Add new')),
      const SizedBox(height: 12),
      Expanded(
        child: items.isEmpty
            ? Center(child: Text('Nothing here yet', style: TextStyle(color: AppTheme.muted(context))))
            : ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final e = items[i];
            return Container(
              padding: const EdgeInsets.only(left: 14, right: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.25)),
              ),
              child: Row(children: [
                Expanded(
                  child: Text(
                    e.label.isEmpty ? '—' : e.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                _Ico(Icons.arrow_upward_rounded, i == 0 ? null : () => pv.move(e, -1)),
                _Ico(Icons.arrow_downward_rounded, i == items.length - 1 ? null : () => pv.move(e, 1)),
                _Ico(Icons.edit_rounded, () => openEditForm(context, e), color: Colors.deepOrange),
                _Ico(Icons.delete_outline_rounded, () async {
                  if (await confirmDialog(context, 'Delete "${e.label}"?')) await pv.remove(e);
                }, color: Colors.redAccent),
              ]),
            );
          },
        ),
      ),
    ]);
  }
}

class _Ico extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  const _Ico(this.icon, this.onTap, {this.color});

  @override
  Widget build(BuildContext context) => IconButton(
    visualDensity: VisualDensity.compact,
    iconSize: 19,
    onPressed: onTap,
    icon: Icon(icon, color: onTap == null ? Colors.grey.withValues(alpha: 0.4) : color),
  );
}

class _UploadsTab extends StatelessWidget {
  const _UploadsTab();

  @override
  Widget build(BuildContext context) {
    final up = context.watch<PortfolioProvider>().uploads;
    if (up.isEmpty) {
      return Center(child: Text('No uploaded files yet', style: TextStyle(color: AppTheme.muted(context))));
    }
    return ListView.separated(
      itemCount: up.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) => ListTile(
        dense: true,
        leading: Icon(up[i].value.toLowerCase().contains('.pdf') ? Icons.picture_as_pdf_rounded : Icons.image_rounded),
        title: Text(up[i].key, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: IconButton(
          icon: const Icon(Icons.open_in_new_rounded, size: 18),
          onPressed: () => openUrl(up[i].value),
        ),
      ),
    );
  }
}

class _BackupTab extends StatelessWidget {
  const _BackupTab();

  @override
  Widget build(BuildContext context) {
    final pv = context.read<PortfolioProvider>();
    final ui = context.read<UiProvider>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Export your whole portfolio as JSON, or restore it from a file.',
          style: TextStyle(color: AppTheme.muted(context))),
      const SizedBox(height: 14),
      FilledButton.icon(
        icon: const Icon(Icons.copy_rounded, size: 18),
        label: const Text('Copy backup JSON'),
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: pv.exportJson()));
          ui.showToast('Backup copied to clipboard');
        },
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        icon: const Icon(Icons.upload_file_rounded, size: 18),
        label: const Text('Import backup (.json)'),
        onPressed: () async {
          try {
            final f = await FilePicker.pickFile(
              type: FileType.custom,
              allowedExtensions: ['json'],
            );
            if (f == null) return;
            final bytes = await f.readAsBytes();
            if (!context.mounted) return;
            if (!await confirmDialog(context, 'Replace ALL current data with this backup?')) return;
            await pv.importJson(utf8.decode(bytes));
            ui.showToast('Backup imported');
          } catch (e) {
            ui.showToast('Invalid backup file');
          }
        },
      ),
    ]);
  }
}