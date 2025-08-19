import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quickalert/quickalert.dart';
import '../models/todo_model.dart';
import '../services/db_service.dart';
import '../services/local_notification_service.dart';

class TodoController extends GetxController {
  RxList<TodoModel> todos = <TodoModel>[].obs;
  RxList<TodoModel> filteredTodos = <TodoModel>[].obs;
  RxBool isLoading = false.obs;
  Timer? _timer;
  final TextEditingController searchController = TextEditingController();
  void filterTodos() {
    String query = searchController.text.toLowerCase();
    filteredTodos.value = todos
        .where(
          (todo) =>
              todo.title.toLowerCase().contains(query) ||
              (todo.description.toLowerCase().contains(query)),
        )
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadTodos(showLoading: true);
  }

  Future<void> loadTodos({bool showLoading = false}) async {
    if (showLoading) isLoading.value = true;
    todos.value = await DBService.getTodos();
    filterTodos();
    isLoading.value = false;
  }

  Future<void> addTodo(TodoModel todo) async {
    await DBService.insert(todo);
    loadTodos();
    NotificationService().showNotification(
      title: "Todo",
      body: 'The task ${todo.title} has been added.',
    );
  }

  Future<void> updateTodo(TodoModel todo) async {
    await DBService.update(todo);
    final index = todos.indexWhere((element) => element.id == todo.id);
    if (index != -1) {
      todos[index] = todo;
    }
  }

  Future<void> deleteTodo(TodoModel todo) async {
    await DBService.delete(todo.id ?? 0);
    todos.removeWhere((element) => element.id == (todo.id ?? 0));
    filterTodos();
    NotificationService().showNotification(
      title: "Todo",
      body: 'The task ${todo.title} has been deleted.',
    );
  }

  void startTimer(TodoModel todo, BuildContext context) {
    _timer?.cancel();

    todo.isRunning = true;
    todo.status = TodoStatus.inProgress;
    updateTodo(todo);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (todo.remainingSeconds > 0 && todo.isRunning) {
        todo.remainingSeconds--;
        await updateTodo(todo);
      } else {
        stopTimer(todo, context, completed: true);
      }
    });
  }

  void pauseTimer(TodoModel todo, BuildContext context) {
    todo.isRunning = false;
    _timer?.cancel();
    updateTodo(todo);
  }

  void stopTimer(
    TodoModel todo,
    BuildContext context, {
    bool completed = false,
  }) {
    todo.isRunning = false;
    _timer?.cancel();

    if (completed) {
      todo.status = TodoStatus.completed;
      NotificationService().showNotification(
        title: "Todo",
        body: 'The task ${todo.title} has been completed.',
      );
      QuickAlert.show(
        context: context,
        type: QuickAlertType.success,
        text: 'The task ${todo.title} has been completed.',
        autoCloseDuration: const Duration(seconds: 3),
        showConfirmBtn: false,
      );
      todo.remainingSeconds = 0;
    }

    updateTodo(todo);
  }

  void cancelTimer(TodoModel todo) {
    todo.isRunning = false;
    _timer?.cancel();
    updateTodo(todo);
  }

  void completeTodo(TodoModel todo) {
    todo.isRunning = false;

    todo.status = TodoStatus.completed;

    todo.remainingSeconds = 0;

    updateTodo(todo);
  }
}
