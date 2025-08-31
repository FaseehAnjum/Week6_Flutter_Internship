import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';

class Task {
  String title;
  bool isDone;

  Task({required this.title, this.isDone = false});

  Map<String, dynamic> toMap() {
    return {'title': title, 'isDone': isDone};
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      title: map['title'],
      isDone: map['isDone'],
    );
  }
}

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  Timer? _saveTimer;

  List<Task> get tasks => _tasks;

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('tasks');
    if (data != null) {
      final List decoded = jsonDecode(data);
      _tasks = decoded.map((e) => Task.fromMap(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> mapped =
        _tasks.map((e) => e.toMap()).toList();
    prefs.setString('tasks', jsonEncode(mapped));
  }

  void _debouncedSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(Duration(milliseconds: 500), () {
      _saveTasks();
    });
  }

  void addTask(String title) {
    _tasks.add(Task(title: title));
    _debouncedSave();
    notifyListeners();
  }

  void deleteTask(int index) {
    if (index >= 0 && index < _tasks.length) {
      _tasks.removeAt(index);
      _debouncedSave();
      notifyListeners();
    }
  }

  void toggleTask(int index) {
    if (index >= 0 && index < _tasks.length) {
      _tasks[index].isDone = !_tasks[index].isDone;
      _debouncedSave();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }
}