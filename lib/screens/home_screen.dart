import 'package:flutter/material.dart';
import 'package:my_portfolio_app/widgets/section/clint_section.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/portfolio_provider.dart';
import '../providers/ui_provider.dart';
import '../widgets/panels/app_header.dart';

import '../widgets/panels/speed_dail_fab.dart';
import '../widgets/panels/theme_manager.dart';
import '../widgets/section/about_section.dart';
import '../widgets/section/certificate_section.dart';
import '../widgets/section/contact_section.dart';
import '../widgets/section/cv_section.dart';
import '../widgets/section/experinece_section.dart';
import '../widgets/section/hero_section.dart';
import '../widgets/section/link_section.dart';
import '../widgets/section/project_section.dart';
import '../widgets/section/skill_sectioon.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.watch<UiProvider>();
    final loading = context.select<PortfolioProvider, bool>((p) => p.loading);
    final error = context.select<PortfolioProvider, String?>((p) => p.error);
    final accent = AppTheme.accent(context);
    final dark = AppTheme.isDark(context);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [accent.withOpacity(dark ? 0.12 : 0.14), Theme.of(context).scaffoldBackgroundColor],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            const ScrollProgressBar(),
            if (ui.editMode) const EditBanner(),
            const AppHeader(),
            Expanded(
              child: Stack(children: [
                if (loading)
                  const Center(child: CircularProgressIndicator())
                else
                  SingleChildScrollView(
                    controller: ui.scroll,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: Column(children: [
                          if (error != null)
                            Container(
                              margin: const EdgeInsets.all(12),
                              padding: const EdgeInsets.all(10),
                              color: Colors.red.withOpacity(0.1),
                              child: Text('Firebase: $error', style: const TextStyle(color: Colors.red, fontSize: 12)),
                            ),
                          const HeroSection(),
                          const AboutSection(),
                          const SkillsSection(),
                          const ProjectsSection(),
                          const ExperienceSection(),

                          const CertificatesSection(),
                          const CvSection(),
                          const LinksSection(),
                          const ClientsSection(),
                          const ContactSection(),
                        ]),
                      ),
                    ),
                  ),

                // scrim behind menu / theme panel
                if (ui.menuOpen || ui.themeOpen)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: ui.closePanels,
                      child: Container(color: Colors.black26),
                    ),
                  ),
                if (ui.menuOpen) const Positioned(top: 0, left: 0, right: 0, child: NavMenu()),
                if (ui.themeOpen) const Positioned(top: 8, right: 12, child: ThemeManagerPanel()),

                // speed-dial "+" (edit mode only)
                if (ui.editMode) const SpeedDialFab(),

                // back to top
                if (ui.showTop)
                  Positioned(
                    left: 16,
                    bottom: 16,
                    child: Material(
                      color: AppTheme.card(context),
                      elevation: 3,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: ui.scrollToTop,
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Icon(Icons.arrow_upward_rounded, size: 18),
                        ),
                      ),
                    ),
                  ),

                // toast ("Edit mode OFF" etc.)
                if (ui.toast != null)
                  Positioned(
                    bottom: 28,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16181F),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(ui.toast!,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}