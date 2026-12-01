import 'package:uuid/uuid.dart';
import '../core/utils.dart';
import 'entity_model.dart';

class LinkItem extends Entity {
  @override
  final String id;
  final String title, url;

  LinkItem({String? id, required this.title, required this.url}) : id = id ?? const Uuid().v4();

  factory LinkItem.fromMap(Map<String, dynamic> m) =>
      LinkItem(id: ms(m, 'id'), title: ms(m, 'title'), url: ms(m, 'url'));

  @override
  String get label => title;

  @override
  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'url': url};
}