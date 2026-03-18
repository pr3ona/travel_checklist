import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/checklist.dart';
import '../models/checklist_item.dart';
import '../services/storage_service.dart';

const _defaultItems = [
  'Passport',
  'Flight tickets',
  'Hotel booking',
  'Phone charger',
  'Earphones',
  'Wallet / Cash',
  'Travel insurance',
  'Toiletries',
  'Clothes',
  'Medications',
  'Camera',
  'Power adapter',
];

class ChecklistProvider extends ChangeNotifier {
  final StorageService _storage;
  final _uuid = const Uuid();

  List<Checklist> _checklists = [];

  ChecklistProvider(this._storage);

  List<Checklist> get checklists => List.unmodifiable(_checklists);

  void loadAll() {
    _checklists = _storage.loadAll();
    notifyListeners();
  }

  Future<void> createChecklist(String name) async {
    final checklist = Checklist(
      id: _uuid.v4(),
      name: name,
      items: _defaultItems
          .map((t) => ChecklistItem(id: _uuid.v4(), title: t))
          .toList(),
    );
    _checklists.add(checklist);
    await _storage.save(checklist);
    notifyListeners();
  }

  Future<void> deleteChecklist(String id) async {
    _checklists.removeWhere((c) => c.id == id);
    await _storage.delete(id);
    notifyListeners();
  }

  Future<void> addItem(String checklistId, String title) async {
    final checklist = _find(checklistId);
    checklist.items.add(ChecklistItem(id: _uuid.v4(), title: title));
    await _storage.save(checklist);
    notifyListeners();
  }

  Future<void> removeItem(String checklistId, String itemId) async {
    final checklist = _find(checklistId);
    checklist.items.removeWhere((i) => i.id == itemId);
    await _storage.save(checklist);
    notifyListeners();
  }

  Future<void> updateItemTitle(
      String checklistId, String itemId, String newTitle) async {
    final checklist = _find(checklistId);
    checklist.items.firstWhere((i) => i.id == itemId).title = newTitle;
    await _storage.save(checklist);
    notifyListeners();
  }

  Future<void> toggleItem(String checklistId, String itemId) async {
    final checklist = _find(checklistId);
    final item = checklist.items.firstWhere((i) => i.id == itemId);
    item.isChecked = !item.isChecked;
    await _storage.save(checklist);
    notifyListeners();
  }

  Future<void> resetAll(String checklistId) async {
    final checklist = _find(checklistId);
    for (final item in checklist.items) {
      item.isChecked = false;
      for (final sub in item.subItems) {
        sub.isChecked = false;
      }
    }
    await _storage.save(checklist);
    notifyListeners();
  }

  Future<void> addSubItem(
      String checklistId, String itemId, String title) async {
    final checklist = _find(checklistId);
    final item = checklist.items.firstWhere((i) => i.id == itemId);
    item.subItems.add(ChecklistItem(id: _uuid.v4(), title: title));
    await _storage.save(checklist);
    notifyListeners();
  }

  Future<void> removeSubItem(
      String checklistId, String itemId, String subItemId) async {
    final checklist = _find(checklistId);
    final item = checklist.items.firstWhere((i) => i.id == itemId);
    item.subItems.removeWhere((s) => s.id == subItemId);
    await _storage.save(checklist);
    notifyListeners();
  }

  Future<void> updateSubItemTitle(
      String checklistId, String itemId, String subItemId, String newTitle) async {
    final checklist = _find(checklistId);
    final item = checklist.items.firstWhere((i) => i.id == itemId);
    item.subItems.firstWhere((s) => s.id == subItemId).title = newTitle;
    await _storage.save(checklist);
    notifyListeners();
  }

  Future<void> toggleSubItem(
      String checklistId, String itemId, String subItemId) async {
    final checklist = _find(checklistId);
    final item = checklist.items.firstWhere((i) => i.id == itemId);
    final sub = item.subItems.firstWhere((s) => s.id == subItemId);
    sub.isChecked = !sub.isChecked;
    await _storage.save(checklist);
    notifyListeners();
  }

  Checklist _find(String id) => _checklists.firstWhere((c) => c.id == id);
}
