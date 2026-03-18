import 'package:hive_flutter/hive_flutter.dart';
import '../models/checklist.dart';

class StorageService {
  static const _boxName = 'checklists';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
  }

  Box get _box => Hive.box(_boxName);

  List<Checklist> loadAll() {
    return _box.values
        .map((v) => Checklist.fromMap(v as Map<dynamic, dynamic>))
        .toList();
  }

  Future<void> save(Checklist checklist) async {
    await _box.put(checklist.id, checklist.toMap());
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
