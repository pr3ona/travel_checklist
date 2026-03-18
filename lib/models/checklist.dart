import 'checklist_item.dart';

class Checklist {
  final String id;
  String name;
  List<ChecklistItem> items;

  Checklist({
    required this.id,
    required this.name,
    List<ChecklistItem>? items,
  }) : items = items ?? [];

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'items': items.map((i) => i.toMap()).toList(),
      };

  factory Checklist.fromMap(Map<dynamic, dynamic> map) => Checklist(
        id: map['id'] as String,
        name: map['name'] as String,
        items: (map['items'] as List<dynamic>? ?? [])
            .map((i) => ChecklistItem.fromMap(i as Map<dynamic, dynamic>))
            .toList(),
      );

  int get checkedCount => items.where((i) => i.isChecked).length;
}
