import 'package:uuid/uuid.dart';
import '../core/utils.dart';

import 'entity_model.dart';

class Skill extends Entity {
  @override
  final String id;
  final String name;
  final int level; // 0-100

  Skill({String? id, required this.name, required this.level}) : id = id ?? const Uuid().v4();

  factory Skill.fromMap(Map<String, dynamic> m) =>
      Skill(id: ms(m, 'id'), name: ms(m, 'name'), level: mi(m, 'level', 50));

  @override
  String get label => name;

  @override
  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'level': level};
}