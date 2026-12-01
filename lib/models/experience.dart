import 'package:uuid/uuid.dart';
import '../core/utils.dart';
import 'entity_model.dart';


class Experience extends Entity {
  @override
  final String id;
  final String title, company, period, description;

  Experience({
    String? id,
    required this.title,
    this.company = '',
    this.period = '',
    this.description = '',
  }) : id = id ?? const Uuid().v4();

  factory Experience.fromMap(Map<String, dynamic> m) => Experience(
    id: ms(m, 'id'),
    title: ms(m, 'title'),
    company: ms(m, 'company'),
    period: ms(m, 'period'),
    description: ms(m, 'description'),
  );

  @override
  String get label => company.isEmpty ? title : '$title — $company';

  @override
  Map<String, dynamic> toMap() =>
      {'id': id, 'title': title, 'company': company, 'period': period, 'description': description};
}