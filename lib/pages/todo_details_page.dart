import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/todo_controller.dart';
import '../models/todo_model.dart';
import '../utils/common_methods.dart';
import '../widgets/status_widget.dart';
import '../widgets/title_and_value.dart';
import 'todo_form_sheet.dart';

class TodoDetailsPage extends StatefulWidget {
  final TodoModel todo;

  TodoDetailsPage({required this.todo});

  @override
  State<TodoDetailsPage> createState() => _TodoDetailsPageState();
}

class _TodoDetailsPageState extends State<TodoDetailsPage> {
  final TodoController controller = Get.find<TodoController>();

  @override
  void dispose() {
    controller.cancelTimer(widget.todo);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.todo.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Get.bottomSheet(TodoFormSheet(todo: widget.todo));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Obx(() {
          final updatedTodo = controller.todos.firstWhere(
            (t) => t.id == widget.todo.id,
            orElse: () => widget.todo,
          );
          final mins = (updatedTodo.remainingSeconds ~/ 60).toString().padLeft(
            2,
            '0',
          );
          final secs = (updatedTodo.remainingSeconds % 60).toString().padLeft(
            2,
            '0',
          );

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TitleAndValue(
                          title: "Description",
                          value: updatedTodo.description,
                        ),
                        const SizedBox(height: 10),
                        TitleAndValue(
                          title: "Time",
                          value: convertSecondsToTimeString(
                            updatedTodo.totalSeconds,
                          ),
                        ),
                        const SizedBox(height: 10),
                        StatusWidget(updatedTodo: updatedTodo),
                        const SizedBox(height: 10),
                        if (updatedTodo.status != TodoStatus.completed) ...[
                          Text(
                            "Remaining time: $mins:$secs",
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(height: 20),
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                if (updatedTodo.status ==
                                    TodoStatus.completed) {
                                  return;
                                }
                                if (updatedTodo.isRunning) {
                                  controller.pauseTimer(updatedTodo, context);
                                } else {
                                  controller.startTimer(updatedTodo, context);
                                }
                              },
                              icon: Icon(
                                updatedTodo.isRunning
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                color: Colors.white,
                              ),
                              label: Text(
                                updatedTodo.isRunning ? "Pause" : "Start",
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
