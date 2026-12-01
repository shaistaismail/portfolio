/// Base for every list item that can be edited from the Manage dialog.
abstract class Entity {
  String get id;
  String get label;
  Map<String, dynamic> toMap();
}