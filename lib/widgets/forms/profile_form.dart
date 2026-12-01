import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../../core/contsatnt.dart';
import '../../core/utils.dart';
import '../../providers/portfolio_provider.dart';
import '../../services/storage_service.dart';
import 'app_field.dart';
import 'form_shell.dart';

class ProfileForm extends StatefulWidget {
  const ProfileForm({super.key});

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _key = GlobalKey<FormState>();
  late final _p = context.read<PortfolioProvider>().data.profile.copy();
  late final c = Ctrls({
    'brand': _p.brand,
    'name': _p.name,
    'role': _p.role,
    'tagline': _p.tagline,
    'words': _p.typingWords.join(', '),
    'about': _p.about,
    'years': '${_p.years}',
    'clients': '${_p.clients}',
    'email': _p.email,
    'phone': _p.phone,
    'wa': _p.whatsapp,
    'loc': _p.location,
    'cv': _p.cvLink,
  });
  PickedFile? _cv;
  late bool _available = _p.available;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pv = context.read<PortfolioProvider>();
    return FormShell(
      title: 'Edit profile',
      formKey: _key,
      onSave: () async {
        if (_cv != null) {
          _p.cvFileUrl = await pv.upload(_cv!, 'cv');
          _p.cvFileName = _cv!.name;
        }
        _p
          ..brand = c.text('brand')
          ..name = c.text('name')
          ..role = c.text('role')
          ..tagline = c.text('tagline')
          ..typingWords = splitCsv(c.text('words'))
          ..about = c.text('about')
          ..years = int.tryParse(c.text('years')) ?? 0
          ..clients = int.tryParse(c.text('clients')) ?? 0
          ..email = c.text('email')
          ..phone = c.text('phone')
          ..whatsapp = c.text('wa').replaceAll(RegExp(r'[^0-9]'), '')
          ..location = c.text('loc')
          ..cvLink = c.text('cv')
          ..available = _available;
        await pv.updateProfile(_p);
      },
      children: [
        AppField(label: 'Brand (logo text)', controller: c['brand']),
        AppField(label: 'Full name', controller: c['name'], validator: Validators.required),
        AppField(label: 'Role / title', controller: c['role']),
        AppField(label: 'Tagline', controller: c['tagline'], maxLines: 2),
        AppField(label: 'Typing words (comma separated)', controller: c['words']),
        AppField(label: 'About me', controller: c['about'], maxLines: 5),
        Row(children: [
          Expanded(child: AppField(label: 'Years of experience', controller: c['years'], keyboard: TextInputType.number)),
          const SizedBox(width: 10),
          Expanded(child: AppField(label: 'Clients', controller: c['clients'], keyboard: TextInputType.number)),
        ]),
        AppField(label: 'Email', controller: c['email'], keyboard: TextInputType.emailAddress),
        AppField(label: 'Phone', controller: c['phone'], keyboard: TextInputType.phone),
        AppField(label: 'WhatsApp number (country code, no +)', controller: c['wa'], keyboard: TextInputType.phone),
        AppField(label: 'Location', controller: c['loc']),
        AppField(label: 'CV link (Google Drive / URL)', controller: c['cv'], keyboard: TextInputType.url),
        FileField(
          label: 'Upload CV file (PDF, max 1.5 MB)',
          fileName: _cv?.name ?? (_p.cvFileName.isNotEmpty ? _p.cvFileName : null),
          onPick: () async {
            try {
              final f = await Pickers.pdf(maxBytes: kMaxCvBytes);
              if (f != null) setState(() => _cv = f);
            } catch (e) {
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
            }
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Available for work'),
          value: _available,
          onChanged: (v) => setState(() => _available = v),
        ),
      ],
    );
  }
}