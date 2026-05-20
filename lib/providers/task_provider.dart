// Estado global de la app con ChangeNotifier (Provider).
// Gestiona la lista de tareas, filtros (búsqueda, estado, prioridad), vista (grid/lista)
// y el sistema de toasts con auto-dismiss a los 3.5 s.
import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/task_service.dart';

enum ToastType { success, error }

class ToastMessage {
  final String id;
  final String message;
  final ToastType type;
  ToastMessage(this.id, this.message, this.type);
}

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _loading = false;
  String? _error;

  String _search = '';
  String _statusFilter = '';
  String _priorityFilter = '';
  String _view = 'grid';

  final List<ToastMessage> _toasts = [];

  List<Task> get tasks => _tasks;
  bool get loading => _loading;
  String? get error => _error;
  String get search => _search;
  String get statusFilter => _statusFilter;
  String get priorityFilter => _priorityFilter;
  String get view => _view;
  List<ToastMessage> get toasts => List.unmodifiable(_toasts);

  int get totalCount => _tasks.length;
  int get todoCount => _tasks.where((t) => t.status == 'todo').length;
  int get inProgressCount => _tasks.where((t) => t.status == 'in-progress').length;
  int get doneCount => _tasks.where((t) => t.status == 'done').length;

  bool get hasFilters =>
      _search.isNotEmpty || _statusFilter.isNotEmpty || _priorityFilter.isNotEmpty;

  Future<void> loadTasks() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _tasks = await TaskService.getAll(
        status: _statusFilter.isEmpty ? null : _statusFilter,
        priority: _priorityFilter.isEmpty ? null : _priorityFilter,
        search: _search.isEmpty ? null : _search,
      );
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setSearch(String v) {
    _search = v;
    notifyListeners();
    loadTasks();
  }

  void setStatusFilter(String v) {
    _statusFilter = v;
    notifyListeners();
    loadTasks();
  }

  void setPriorityFilter(String v) {
    _priorityFilter = v;
    notifyListeners();
    loadTasks();
  }

  void clearFilters() {
    _search = '';
    _statusFilter = '';
    _priorityFilter = '';
    notifyListeners();
    loadTasks();
  }

  void toggleView() {
    _view = _view == 'grid' ? 'list' : 'grid';
    notifyListeners();
  }

  Future<bool> createTask(TaskFormData data) async {
    try {
      await TaskService.create(data);
      await loadTasks();
      _addToast('Tarea creada correctamente', ToastType.success);
      return true;
    } catch (e) {
      _addToast(e.toString().replaceFirst('Exception: ', ''), ToastType.error);
      return false;
    }
  }

  Future<bool> updateTask(int id, TaskFormData data) async {
    try {
      await TaskService.update(id, data);
      await loadTasks();
      _addToast('Tarea actualizada correctamente', ToastType.success);
      return true;
    } catch (e) {
      _addToast(e.toString().replaceFirst('Exception: ', ''), ToastType.error);
      return false;
    }
  }

  Future<bool> deleteTask(int id) async {
    try {
      await TaskService.delete(id);
      await loadTasks();
      _addToast('Tarea eliminada correctamente', ToastType.success);
      return true;
    } catch (e) {
      _addToast(e.toString().replaceFirst('Exception: ', ''), ToastType.error);
      return false;
    }
  }

  void _addToast(String message, ToastType type) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _toasts.add(ToastMessage(id, message, type));
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 3500), () => removeToast(id));
  }

  void removeToast(String id) {
    _toasts.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
