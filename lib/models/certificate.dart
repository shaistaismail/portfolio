import 'package:uuid/uuid.dart';
import '../core/utils.dart';
import 'entity_model.dart';


class Certificate extends Entity {
  @override
  final String id;
  final String title, issuer, year, imageUrl, fileUrl, fileName, verifyLink;

  Certificate({
    String? id,
    required this.title,
    this.issuer = '',
    this.year = '',
    this.imageUrl = '',
    this.fileUrl = '',
    this.fileName = '',
    this.verifyLink = '',
  }) : id = id ?? const Uuid().v4();

  factory Certificate.fromMap(Map<String, dynamic> m) => Certificate(
    id: ms(m, 'id'),
    title: ms(m, 'title'),
    issuer: ms(m, 'issuer'),
    year: ms(m, 'year'),
    imageUrl: ms(m, 'imageUrl'),
    fileUrl: ms(m, 'fileUrl'),
    fileName: ms(m, 'fileName'),
    verifyLink: ms(m, 'verifyLink'),
  );

  @override
  String get label => title;

  @override
  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'issuer': issuer,
    'year': year,
    'imageUrl': imageUrl,
    'fileUrl': fileUrl,
    'fileName': fileName,
    'verifyLink': verifyLink,
  };
}