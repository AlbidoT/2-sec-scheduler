import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;
  String _searchQuery = '';
  TaskStatus? _statusFilter;

  List<Task> get tasks {
    return _tasks.where((task) {
      final matchesSearch = task.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesFilter =
          _statusFilter == null || task.status == _statusFilter;
      return matchesSearch && matchesFilter;
    }).toList();
  }

  List<Task> get allTasks => _tasks;
  bool get isLoading => _isLoading;
  TaskStatus? get statusFilter => _statusFilter;

  TaskProvider() {
    _loadTasks();
  }

  void updateSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void updateStatusFilter(TaskStatus? s) {
    _statusFilter = s;
    notifyListeners();
  }

  bool isTaskBlocked(Task task) {
    if (task.blockedById == null || task.blockedById!.isEmpty) return false;
    final blockerIndex = _tasks.indexWhere((t) => t.id == task.blockedById);
    if (blockerIndex != -1) {
      final blocker = _tasks[blockerIndex];
      return blocker.status != TaskStatus.done;
    }
    return false;
  }

  Future<void> addTask(Task task) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 2));
    _tasks.add(task);
    await _saveTasks();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 2));

    int index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      final oldTask = _tasks[index];
      _tasks[index] = task;

      // Recurring Logic
      if (oldTask.status != TaskStatus.done &&
          task.status == TaskStatus.done &&
          task.isRecurring) {
        DateTime nextDate = task.dueDate.add(
          task.recurrenceType == 'Daily'
              ? const Duration(days: 1)
              : const Duration(days: 7),
        );
        _tasks.add(
          task.copyWith(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            status: TaskStatus.todo,
            dueDate: nextDate,
          ),
        );
      }
    }
    await _saveTasks();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 2));
    _tasks.removeWhere((t) => t.id == id);
    await _saveTasks();
    _isLoading = false;
    notifyListeners();
  }

  // Draft Logic
  Future<void> saveDraft(String title, String desc) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('draft_title', title);
    await prefs.setString('draft_desc', desc);
  }

  Future<Map<String, String>> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'title': prefs.getString('draft_title') ?? '',
      'description': prefs.getString('draft_desc') ?? '',
    };
  }

  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('draft_title');
    await prefs.remove('draft_desc');
  }

  // Persistence
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
      'tasks_data',
      json.encode(_tasks.map((t) => t.toMap()).toList()),
    );
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('tasks_data');
    if (data != null) {
      _tasks = (json.decode(data) as List).map((i) => Task.fromMap(i)).toList();
      notifyListeners();
    }
  }
}
