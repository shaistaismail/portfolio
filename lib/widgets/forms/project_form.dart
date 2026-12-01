import 'package:file_picker/file_picker.dart' show FileType;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/project_model.dart';
import '../../providers/portfolio_provider.dart';
import '../../services/storage_service.dart';
import 'app_field.dart';
import 'form_shell.dart';

class ProjectForm extends StatefulWidget {
  final Project? project;
  const ProjectForm({super.key, this.project});

  @override
  State<ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<ProjectForm> {
  final _key = GlobalKey<FormState>();
  late final c = Ctrls({
    'title': widget.project?.title ?? '',
    'category': widget.project?.category ?? '',
    'desc': widget.project?.description ?? '',
    'tags': widget.project?.tags.join(', ') ?? '',
    'link': widget.project?.link ?? '',
    'github': widget.project?.githubUrl ?? '',
  });

  PickedFile? _cover, _file;
  final List<PickedFile> _newGallery = [];
  final List<PickedFile> _newVideos = [];

  late String _coverUrl = widget.project?.coverUrl ?? '';
  late List<String> _gallery = [...?widget.project?.gallery];
  late List<String> _videos = [...?widget.project?.videos];
  late final String _fileUrl = widget.project?.fileUrl ?? '';
  late final String _fileName = widget.project?.fileName ?? '';

  String _status = '';

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  void _err(Object e) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
  }

  void _setStatus(String s) {
    if (mounted) setState(() => _status = s);
  }

  /// "github.com/x" -> "https://github.com/x"
  String _fixUrl(String u) {
    final t = u.trim();
    if (t.isEmpty) return '';
    return RegExp(r'^https?://', caseSensitive: false).hasMatch(t) ? t : 'https://$t';
  }

  @override
  Widget build(BuildContext context) {
    final pv = context.read<PortfolioProvider>();
    final galleryCount = _gallery.length + _newGallery.length;
    final videoCount = _videos.length + _newVideos.length;

    // Upload karo; fail ho to file ka naam error mein aaye
    Future<String> up(PickedFile f, String folder) async {
      try {
        return await pv.upload(f, folder);
      } catch (e) {
        throw '${f.name}: $e';
      }
    }

    return FormShell(
      title: widget.project == null ? 'Add new' : 'Edit project',
      formKey: _key,
      onSave: () async {
        try {
          var cover = _coverUrl;
          if (_cover != null) {
            _setStatus('Uploading cover image…');
            cover = await up(_cover!, 'projects');
          }

          final gallery = [..._gallery];
          for (var i = 0; i < _newGallery.length; i++) {
            _setStatus('Uploading gallery image ${i + 1}/${_newGallery.length}…');
            gallery.add(await up(_newGallery[i], 'projects'));
          }

          final videos = [..._videos];
          for (var i = 0; i < _newVideos.length; i++) {
            _setStatus('Uploading video ${i + 1}/${_newVideos.length} (thoda time lagega)…');
            videos.add(await up(_newVideos[i], 'projects/videos'));
          }

          var file = _fileUrl, fileName = _fileName;
          if (_file != null) {
            _setStatus('Uploading PDF…');
            file = await up(_file!, 'projects');
            fileName = _file!.name;
          }

          _setStatus('Saving project…');
          await pv.upsert(Project(
            id: widget.project?.id,
            title: c.text('title'),
            category: c.text('category'),
            coverUrl: cover,
            gallery: gallery,
            videos: videos,
            description: c.text('desc'),
            tags: splitCsv(c.text('tags')),
            link: _fixUrl(c.text('link')),
            githubUrl: _fixUrl(c.text('github')),
            fileUrl: file,
            fileName: fileName,
          ));
        } catch (e) {
          _setStatus('');
          // pehle se wazeh error (file ke naam ke saath) FormShell dikhata hai
          rethrow;
        }
      },
      children: [
        AppField(label: 'Title', controller: c['title'], validator: Validators.required),
        AppField(label: 'Category (Web / Mobile / Design)', controller: c['category']),

        // ---------- cover ----------
        FileField(
          label: 'Project image (cover)',
          fileName: _cover?.name ?? (_coverUrl.isNotEmpty ? 'Current cover' : null),
          onClear: () => setState(() {
            _cover = null;
            _coverUrl = '';
          }),
          onPick: () async {
            try {
              final f = await Pickers.image();
              if (f != null) setState(() => _cover = f);
            } catch (e) {
              _err(e);
            }
          },
        ),

        // ---------- gallery ----------
        FileField(
          label: 'Gallery images (select multiple)',
          buttonText: 'Choose files',
          fileName: galleryCount == 0 ? null : '$galleryCount image(s)',
          onPick: () async {
            try {
              final l = await Pickers.pick(type: FileType.image, multi: true, maxBytes: 8 * 1024 * 1024);
              setState(() => _newGallery.addAll(l));
            } catch (e) {
              _err(e);
            }
          },
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: () => setState(() {
              _gallery = [];
              _newGallery.clear();
            }),
            child: const Text('Clear gallery'),
          ),
        ),
        const SizedBox(height: 14),

        // ---------- videos ----------
        FileField(
          label: 'Project videos (mp4, max 40 MB each)',
          buttonText: 'Choose videos',
          fileName: videoCount == 0 ? null : '$videoCount video(s)',
          onPick: () async {
            try {
              final l = await Pickers.videos();
              setState(() => _newVideos.addAll(l));
            } catch (e) {
              _err(e);
            }
          },
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: () => setState(() {
              _videos = [];
              _newVideos.clear();
            }),
            child: const Text('Clear videos'),
          ),
        ),
        const SizedBox(height: 14),

        // ---------- text fields ----------
        AppField(label: 'Description', controller: c['desc'], maxLines: 4),
        AppField(label: 'Tech tags (comma separated)', controller: c['tags']),
        AppField(
          label: 'GitHub repository link',
          controller: c['github'],
          keyboard: TextInputType.url,
          hint: 'https://github.com/username/repo',
        ),
        AppField(
          label: 'Live project link (optional)',
          controller: c['link'],
          keyboard: TextInputType.url,
        ),

        // ---------- pdf ----------
        FileField(
          label: 'Attach file (PDF, optional)',
          fileName: _file?.name ?? (_fileName.isNotEmpty ? _fileName : null),
          onPick: () async {
            try {
              final f = await Pickers.pdf(maxBytes: 6 * 1024 * 1024);
              if (f != null) setState(() => _file = f);
            } catch (e) {
              _err(e);
            }
          },
        ),

        // ---------- status ----------
        if (_status.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(children: [
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: 10),
              Expanded(child: Text(_status, style: const TextStyle(fontWeight: FontWeight.w600))),
            ]),
          )
        else
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Videos upload hone mein thoda time lag sakta hai, Save ke baad wait karo.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
      ],
    );
  }
}