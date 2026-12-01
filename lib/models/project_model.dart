import 'package:uuid/uuid.dart';
import '../core/utils.dart';
import 'entity_model.dart';

class Project extends Entity {
  @override
  final String id;
  final String title, category, coverUrl, description, link, githubUrl, fileUrl, fileName;
  final List<String> gallery, videos, tags;

  Project({
    String? id,
    required this.title,
    this.category = '',
    this.coverUrl = '',
    this.gallery = const [],
    this.videos = const [],
    this.description = '',
    this.tags = const [],
    this.link = '',
    this.githubUrl = '',
    this.fileUrl = '',
    this.fileName = '',
  }) : id = id ?? const Uuid().v4();

  factory Project.fromMap(Map<String, dynamic> m) => Project(
    id: ms(m, 'id'),
    title: ms(m, 'title'),
    category: ms(m, 'category'),
    coverUrl: ms(m, 'coverUrl'),
    gallery: ml(m, 'gallery'),
    videos: ml(m, 'videos'),
    description: ms(m, 'description'),
    tags: ml(m, 'tags'),
    link: ms(m, 'link'),
    githubUrl: ms(m, 'githubUrl'),
    fileUrl: ms(m, 'fileUrl'),
    fileName: ms(m, 'fileName'),
  );

  @override
  String get label => title;

  @override
  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'coverUrl': coverUrl,
    'gallery': gallery,
    'videos': videos,
    'description': description,
    'tags': tags,
    'link': link,
    'githubUrl': githubUrl,
    'fileUrl': fileUrl,
    'fileName': fileName,
  };
}