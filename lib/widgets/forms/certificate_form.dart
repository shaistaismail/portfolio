import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../../core/contsatnt.dart';
import '../../core/utils.dart';
import '../../models/certificate.dart';
import '../../providers/portfolio_provider.dart';
import '../../services/storage_service.dart';
import 'app_field.dart';
import 'form_shell.dart';

class CertificateForm extends StatefulWidget {
  final Certificate? item;
  const CertificateForm({super.key, this.item});

  @override
  State<CertificateForm> createState() => _CertificateFormState();
}

class _CertificateFormState extends State<CertificateForm> {
  final _key = GlobalKey<FormState>();
  late final c = Ctrls({
    'title': widget.item?.title ?? '',
    'issuer': widget.item?.issuer ?? '',
    'year': widget.item?.year ?? '',
    'verify': widget.item?.verifyLink ?? '',
  });
  PickedFile? _image, _file;
  late String _imageUrl = widget.item?.imageUrl ?? '';
  late String _fileUrl = widget.item?.fileUrl ?? '';
  late String _fileName = widget.item?.fileName ?? '';

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _pick(bool image) async {
    try {
      final f = image ? await Pickers.image() : await Pickers.pdf(maxBytes: kMaxCvBytes * 4);
      if (f == null) return;
      setState(() => image ? _image = f : _file = f);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pv = context.read<PortfolioProvider>();
    return FormShell(
      title: widget.item == null ? 'Add new' : 'Edit certificate',
      formKey: _key,
      onSave: () async {
        var img = _imageUrl, file = _fileUrl, name = _fileName;
        if (_image != null) img = await pv.upload(_image!, 'certificates');
        if (_file != null) {
          file = await pv.upload(_file!, 'certificates');
          name = _file!.name;
        }
        await pv.upsert(Certificate(
          id: widget.item?.id,
          title: c.text('title'),
          issuer: c.text('issuer'),
          year: c.text('year'),
          imageUrl: img,
          fileUrl: file,
          fileName: name,
          verifyLink: c.text('verify'),
        ));
      },
      children: [
        AppField(label: 'Certificate title', controller: c['title'], validator: Validators.required),
        AppField(label: 'Issuer', controller: c['issuer']),
        AppField(label: 'Year', controller: c['year'], keyboard: TextInputType.number),
        FileField(
          label: 'Certificate image',
          fileName: _image?.name ?? (_imageUrl.isNotEmpty ? 'Current image' : null),
          onPick: () => _pick(true),
        ),
        FileField(
          label: 'Certificate PDF / file (optional)',
          fileName: _file?.name ?? (_fileName.isNotEmpty ? _fileName : null),
          onPick: () => _pick(false),
        ),
        AppField(label: 'Verify link', controller: c['verify'], keyboard: TextInputType.url),
      ],
    );
  }
}