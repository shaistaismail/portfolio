import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/ui_provider.dart';
import '../../services/storage_service.dart';
import '../common/marquee.dart';
import '../common/typing_text.dart';
import '../forms/form_shell.dart';
import '../forms/profile_form.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  Future<void> _changePhoto(BuildContext context) async {
    final pv = context.read<PortfolioProvider>();
    final ui = context.read<UiProvider>();
    try {
      final f = await Pickers.image();
      if (f == null) return;
      ui.showToast('Uploading photo…');
      await pv.changePhoto(f);
      ui.showToast('Photo updated');
    } catch (e) {
      ui.showToast('$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ui = context.watch<UiProvider>();
    final pv = context.watch<PortfolioProvider>();
    final anim = context.watch<ThemeProvider>().animations;
    final p = pv.data.profile;
    final accent = AppTheme.accent(context);
    final big = Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.w800, fontSize: 34);

    Widget stat(String v, String l) => Column(children: [
      Text(v, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: accent)),
      Text(l, style: TextStyle(color: AppTheme.muted(context))),
    ]);

    return KeyedSubtree(
      key: ui.keys['home'],
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ---- photo with ring + camera badge ----
          Center(
            child: Stack(children: [
              Container(
                width: 156,
                height: 156,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppTheme.gradient(context)),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).scaffoldBackgroundColor),
                  child: ClipOval(
                    child: p.photoUrl.isEmpty
                        ? Container(
                      color: accent.withOpacity(0.15),
                      alignment: Alignment.center,
                      child: Text(p.name.isEmpty ? '?' : p.name[0],
                          style: TextStyle(fontSize: 56, fontWeight: FontWeight.w800, color: accent)),
                    )
                        : Image.network(p.photoUrl, fit: BoxFit.cover, width: 140, height: 140,
                        errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 64)),
                  ),
                ),
              ),
              if (ui.editMode)
                Positioned(
                  right: 4,
                  bottom: 8,
                  child: Material(
                    color: accent,
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _changePhoto(context),
                      child: const Padding(
                          padding: EdgeInsets.all(9), child: Icon(Icons.photo_camera_rounded, size: 18, color: Colors.white)),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 18),
          if (p.available)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: accent.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
              child: Text('● Available for work', style: TextStyle(color: accent, fontWeight: FontWeight.w600, fontSize: 12.5)),
            ),
          const SizedBox(height: 12),
          Text.rich(TextSpan(style: big, children: [
            const TextSpan(text: "Hi, I'm "),
            TextSpan(text: p.name, style: TextStyle(color: accent)),
          ])),
          const SizedBox(height: 6),
          Text(p.role, style: TextStyle(fontSize: 18, color: AppTheme.muted(context))),
          const SizedBox(height: 14),
          Row(children: [
            const Text('I build ', style: TextStyle(fontSize: 17)),
            Flexible(
              child: TypingText(
                words: p.typingWords,
                animate: anim,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: accent),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Text(p.tagline, style: const TextStyle(fontSize: 16, height: 1.4)),
          const SizedBox(height: 18),
          Wrap(spacing: 10, runSpacing: 10, children: [
            FilledButton(onPressed: () => ui.scrollTo('projects'), child: const Text('View Projects')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF22B14C)),
              onPressed: () => openUrl('https://wa.me/${p.whatsapp}'),
              child: const Text('💬 WhatsApp'),
            ),
            OutlinedButton(onPressed: () => ui.scrollTo('contact'), child: const Text('Contact')),
            if (ui.editMode)
              TextButton.icon(
                onPressed: () => showForm(context, const ProfileForm()),
                icon: const Icon(Icons.edit_rounded, size: 16),
                label: const Text('Edit profile'),
              ),
          ]),
          const SizedBox(height: 26),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            stat('${p.years}+', 'Years'),
            stat('${pv.data.projects.length}', 'Projects'),
            stat('${pv.data.certificates.length}', 'Certificates'),
            stat('${p.clients}+', 'Clients'),
          ]),
          const SizedBox(height: 22),
          Marquee(items: pv.data.skills.map((e) => e.name).toList(), animate: anim),
        ]),
      ),
    );
  }
}