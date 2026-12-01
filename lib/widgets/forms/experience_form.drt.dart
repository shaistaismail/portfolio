import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/experience.dart';
import '../../providers/portfolio_provider.dart';
import 'app_field.dart';
import 'form_shell.dart';

class ExperienceForm extends StatefulWidget {
  final Experience? item;
  const ExperienceForm({super.key, this.item});

  @override
  State<ExperienceForm> createState() => _ExperienceFormState();
}

class _ExperienceFormState extends State<ExperienceForm> {
  final _key = GlobalKey<FormState>();
  late final c = Ctrls({
    'title': widget.item?.title ?? '',
    'company': widget.item?.company ?? '',
    'period': widget.item?.period ?? '',
    'desc': widget.item?.description ?? '',
  });

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pv = context.read<PortfolioProvider>();
    return FormShell(
      title: widget.item == null ? 'Add new' : 'Edit experience',
      formKey: _key,
      onSave: () => pv.upsert(Experience(
        id: widget.item?.id,
        title: c.text('title'),
        company: c.text('company'),
        period: c.text('period'),
        description: c.text('desc'),
      )),
      children: [
        AppField(label: 'Title / Role', controller: c['title'], validator: Validators.required),
        AppField(label: 'Company / School', controller: c['company']),
        AppField(label: 'Period (e.g. 2021 – 2023)', controller: c['period']),
        AppField(label: 'Description', controller: c['desc'], maxLines: 4),
      ],
    );
  }
}