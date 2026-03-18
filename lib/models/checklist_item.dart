class ChecklistItem {
  final String id;
  String title;
  bool isChecked;
  List<ChecklistItem> subItems;

  ChecklistItem({
    required this.id,
    required this.title,
    this.isChecked = false,
    List<ChecklistItem>? subItems,
  }) : subItems = subItems ?? [];

  bool get hasSubItems => subItems.isNotEmpty;

  int get checkedSubCount => subItems.where((s) => s.isChecked).length;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'isChecked': isChecked,
        'subItems': subItems.map((s) => s.toMap()).toList(),
      };

  factory ChecklistItem.fromMap(Map<dynamic, dynamic> map) => ChecklistItem(
        id: map['id'] as String,
        title: map['title'] as String,
        isChecked: map['isChecked'] as bool? ?? false,
        subItems: (map['subItems'] as List<dynamic>? ?? [])
            .map((s) => ChecklistItem.fromMap(s as Map<dynamic, dynamic>))
            .toList(),
      );
}
