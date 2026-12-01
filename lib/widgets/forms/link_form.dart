import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/link_item.dart';
import '../../providers/portfolio_provider.dart';
import 'app_field.dart';
import 'form_shell.dart';

class LinkForm extends StatefulWidget {
  final LinkItem? item;
  const LinkForm({super.key, this.item});

  @override
  State<LinkForm> createState() => _LinkFormState();
}

class _LinkFormState extends State<LinkForm> {
  final _key = GlobalKey<FormState>();
  late final c = Ctrls({'title': widget.item?.title ?? '', 'url': widget.item?.url ?? ''});

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pv = context.read<PortfolioProvider>();
    return FormShell(
      title: widget.item == null ? 'Add new' : 'Edit link',
      formKey: _key,
      onSave: () => pv.upsert(LinkItem(id: widget.item?.id, title: c.text('title'), url: c.text('url'))),
      children: [
        AppField(label: 'Title (e.g. GitHub)', controller: c['title'], validator: Validators.required),
        AppField(
          label: 'Full profile URL',
          controller: c['url'],
          keyboard: TextInputType.url,
          validator: Validators.required,
          hint: 'https://www.linkedin.com/in/your-name',
        ),
      ],
    );
  }
}