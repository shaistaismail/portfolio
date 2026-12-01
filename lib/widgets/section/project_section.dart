import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/project_model.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/ui_provider.dart';
import '../common/app_card.dart';
import '../common/edit_actions.dart';
import '../common/net_image.dart';
import '../common/section_shell.dart';

import '../common/video_tile.dart';
import '../forms/form_shell.dart';
import '../forms/project_form.dart';

Future<void> _open(BuildContext context, String url) async {
  final ui = context.read<UiProvider>();
  final ok = await openUrl(url);
  if (!ok) ui.showToast('Link nahi khula: $url');
}

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  String _query = '';
  String _cat = 'All';

  @override
  Widget build(BuildContext context) {
    final pv = context.watch<PortfolioProvider>();
    final cats = pv.categories;
    if (!cats.contains(_cat)) _cat = 'All';

    final list = pv.data.projects.where((p) {
      final q = _query.toLowerCase();
      final matchQ = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q)) ||
          p.description.toLowerCase().contains(q);
      return matchQ && (_cat == 'All' || p.category == _cat);
    }).toList();

    return SectionShell(
      id: 'projects',
      title: 'Projects',
      subtitle: 'Things I have built',
      onAdd: () => showForm(context, const ProjectForm()),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(hintText: 'Search projects...', prefixIcon: Icon(Icons.search_rounded)),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in cats)
            ChoiceChip(
              label: Text(c),
              selected: c == _cat,
              showCheckmark: false,
              selectedColor: AppTheme.accent(context),
              labelStyle: TextStyle(color: c == _cat ? Colors.white : null, fontWeight: FontWeight.w600),
              onSelected: (_) => setState(() => _cat = c),
            ),
        ]),
        const SizedBox(height: 16),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text('No projects found', style: TextStyle(color: AppTheme.muted(context)))),
          ),
        for (final p in list) _ProjectCard(p),
      ]),
    );
  }
}

class _MiniLinkBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MiniLinkBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon, size: 16),
    label: Text(label),
    style: OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      visualDensity: VisualDensity.compact,
    ),
  );
}

class _ProjectCard extends StatelessWidget {
  final Project p;
  const _ProjectCard(this.p);

  @override
  Widget build(BuildContext context) {
    final accent = AppTheme.accent(context);
    final imgCount = (p.coverUrl.isNotEmpty ? 1 : 0) + p.gallery.length;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => showProjectDetail(context, p),
      child: Stack(children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ---- picture ----
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 16 / 8,
                child: Stack(fit: StackFit.expand, children: [
                  NetImage(url: p.coverUrl, emoji: emojiForCategory(p.category)),
                  if (p.videos.isNotEmpty || imgCount > 1)
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                        child: Text(
                          [
                            if (imgCount > 1) '🖼 $imgCount',
                            if (p.videos.isNotEmpty) '🎬 ${p.videos.length}',
                          ].join('   '),
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                ]),
              ),
            ),

            // ---- GitHub / live link, picture ke neeche ----
            if (p.githubUrl.isNotEmpty || p.link.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 6, children: [
                if (p.githubUrl.isNotEmpty)
                  _MiniLinkBtn(icon: Icons.code_rounded, label: 'GitHub', onTap: () => _open(context, p.githubUrl)),
                if (p.link.isNotEmpty)
                  _MiniLinkBtn(icon: Icons.open_in_new_rounded, label: 'Live', onTap: () => _open(context, p.link)),
              ]),
            ],

            const SizedBox(height: 10),
            Text(p.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            Text(p.category, style: TextStyle(color: AppTheme.muted(context))),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final t in p.tags)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: accent.withOpacity(0.10), borderRadius: BorderRadius.circular(20)),
                  child: Text(t, style: TextStyle(fontSize: 12, color: accent, fontWeight: FontWeight.w600)),
                ),
            ]),
          ]),
        ),
        Positioned(top: 22, right: 22, child: EditActions(entity: p)),
      ]),
    );
  }
}

// ---------------- detail sheet ----------------

class _Media {
  final String url;
  final bool video;
  const _Media(this.url, this.video);
}

void showProjectDetail(BuildContext context, Project p) {
  final media = <_Media>[
    if (p.coverUrl.isNotEmpty) _Media(p.coverUrl, false),
    for (final g in p.gallery) _Media(g, false),
    for (final v in p.videos) _Media(v, true),
  ];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.card(context),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => ListView(controller: scroll, padding: const EdgeInsets.all(20), children: [
        Text(p.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        Text(p.category, style: TextStyle(color: AppTheme.muted(ctx))),
        const SizedBox(height: 14),
        _MediaPager(items: media, emoji: emojiForCategory(p.category)),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (p.githubUrl.isNotEmpty)
            FilledButton.icon(
              onPressed: () => _open(ctx, p.githubUrl),
              icon: const Icon(Icons.code_rounded, size: 18),
              label: const Text('GitHub repository'),
            ),
          if (p.link.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => _open(ctx, p.link),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Live project'),
            ),
          if (p.fileUrl.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => _open(ctx, p.fileUrl),
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
              label: Text(p.fileName.isEmpty ? 'Attachment' : p.fileName),
            ),
        ]),
        const SizedBox(height: 14),
        Text(p.description, style: const TextStyle(fontSize: 15.5, height: 1.5)),
      ]),
    ),
  );
}

class _MediaPager extends StatefulWidget {
  final List<_Media> items;
  final String emoji;
  const _MediaPager({required this.items, required this.emoji});

  @override
  State<_MediaPager> createState() => _MediaPagerState();
}

class _MediaPagerState extends State<_MediaPager> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: NetImage(url: '', emoji: widget.emoji),
        ),
      );
    }
    return Column(children: [
      AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: PageView.builder(
            itemCount: widget.items.length,
            onPageChanged: (v) => setState(() => _i = v),
            itemBuilder: (_, i) {
              final m = widget.items[i];
              return m.video ? VideoTile(url: m.url) : NetImage(url: m.url);
            },
          ),
        ),
      ),
      if (widget.items.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '${_i + 1} / ${widget.items.length}  ${widget.items[_i].video ? '🎬 video' : '🖼 image'}  ·  swipe karo',
            style: TextStyle(fontSize: 12.5, color: AppTheme.muted(context)),
          ),
        ),
    ]);
  }
}