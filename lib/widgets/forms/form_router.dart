import 'package:flutter/material.dart';
import 'package:my_portfolio_app/widgets/forms/skill_form.dart';


import '../../core/contsatnt.dart';
import '../../models/certificate.dart';

import '../../models/entity_model.dart';
import '../../models/experience.dart';
import '../../models/link_item.dart';

import '../../models/project_model.dart';
import '../../models/skill_model.dart';
import 'certificate_form.dart';

import 'experience_form.drt.dart';
import 'form_shell.dart';
import 'link_form.dart';
import 'profile_form.dart';
import 'project_form.dart';


Future<void> openAddForm(BuildContext context, ManageTab tab) async {
  final Widget? form = switch (tab) {
    ManageTab.profile => const ProfileForm(),
    ManageTab.skills => const SkillForm(),
    ManageTab.projects => const ProjectForm(),
    ManageTab.experience => const ExperienceForm(),
    ManageTab.certificates => const CertificateForm(),
    ManageTab.links => const LinkForm(),
    _ => null,
  };
  if (form != null) await showForm(context, form);
}

Future<void> openEditForm(BuildContext context, Entity e) async {
  final Widget form = switch (e) {
    Skill s => SkillForm(skill: s),
    Project p => ProjectForm(project: p),
    Experience x => ExperienceForm(item: x),
    Certificate c => CertificateForm(item: c),
    LinkItem l => LinkForm(item: l),
    _ => const SizedBox.shrink(),
  };
  await showForm(context, form);
}