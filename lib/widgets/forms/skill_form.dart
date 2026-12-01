import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';

import '../../models/skill_model.dart';
import '../../providers/portfolio_provider.dart';
import 'app_field.dart';
import 'form_shell.dart';

class SkillForm extends StatefulWidget {
  final Skill? skill;
  const SkillForm({super.key, this.skill});

  @override
  State<SkillForm> createState() => _SkillFormState();
}

class _SkillFormState extends State<SkillForm> {
  final _key = GlobalKey<FormState>();
  late final c = Ctrls({'name': widget.skill?.name ?? ''});
  late double _level = (widget.skill?.level ?? 80).toDouble();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pv = context.read<PortfolioProvider>();
    return FormShell(
      title: widget.skill == null ? 'Add new' : 'Edit skill',
      formKey: _key,
      onSave: () => pv.upsert(Skill(id: widget.skill?.id, name: c.text('name'), level: _level.round())),
      children: [
        AppField(label: 'Skill name', controller: c['name'], validator: Validators.required),
        Text('Level: ${_level.round()}%', style: const TextStyle(fontWeight: FontWeight.w600)),
        Slider(value: _level, min: 0, max: 100, divisions: 100, onChanged: (v) => setState(() => _level = v)),
      ],
    );
  }
}