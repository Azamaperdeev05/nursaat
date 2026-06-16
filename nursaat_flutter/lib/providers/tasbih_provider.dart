import 'package:flutter/material.dart';
import '../models/dhikr.dart';
import '../database/database_helper.dart';
import '../data/dhikr.dart';

class TasbihProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Dhikr> _dhikrList = [];
  String _currentDhikrId = 'subhanallah-33';
  Map<String, int> _counts = {};

  List<Dhikr> get dhikrList => _dhikrList;
  String get currentDhikrId => _currentDhikrId;
  Map<String, int> get counts => _counts;

  Dhikr get currentDhikr =>
      _dhikrList.firstWhere((d) => d.id == _currentDhikrId,
          orElse: () => _dhikrList.first);

  int get currentCount => _counts[_currentDhikrId] ?? 0;
  int get targetCount => currentDhikr.target;

  int get totalDhikrCount =>
      _counts.values.fold(0, (sum, count) => sum + count);

  double get progress =>
      targetCount > 0 ? (currentCount / targetCount).clamp(0.0, 1.0) : 0.0;

  Future<void> init() async {
    final customDhikrs = await _db.getCustomDhikrs();
    _dhikrList = [...defaultDhikrList, ...customDhikrs];

    final state = await _db.getTasbihState();
    _currentDhikrId = state['currentDhikrId'] as String? ?? 'subhanallah-33';
    final countsMap = state['counts'] as Map<String, dynamic>?;
    _counts = countsMap?.map((k, v) => MapEntry(k, v as int)) ?? {};

    for (final dhikr in _dhikrList) {
      _counts.putIfAbsent(dhikr.id, () => 0);
    }

    notifyListeners();
  }

  void selectDhikr(String id) {
    _currentDhikrId = id;
    _saveState();
    notifyListeners();
  }

  void incrementCount() {
    _counts[_currentDhikrId] = currentCount + 1;
    _saveState();
    notifyListeners();
  }

  void resetCount() {
    _counts[_currentDhikrId] = 0;
    _saveState();
    notifyListeners();
  }

  Future<void> addCustomDhikr(String text, int target) async {
    final newDhikr = Dhikr(
      id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      target: target,
      isCustom: true,
    );
    _dhikrList.add(newDhikr);
    _counts[newDhikr.id] = 0;

    final customDhikrs = _dhikrList.where((d) => d.isCustom).toList();
    await _db.saveCustomDhikrs(customDhikrs);

    _currentDhikrId = newDhikr.id;
    _saveState();
    notifyListeners();
  }

  Future<void> deleteCustomDhikr(String id) async {
    _dhikrList.removeWhere((d) => d.id == id);
    _counts.remove(id);
    if (_currentDhikrId == id) {
      _currentDhikrId = defaultDhikrList.first.id;
    }

    final customDhikrs = _dhikrList.where((d) => d.isCustom).toList();
    await _db.saveCustomDhikrs(customDhikrs);

    _saveState();
    notifyListeners();
  }

  void _saveState() {
    _db.saveTasbihState(_currentDhikrId, _counts);
  }
}
