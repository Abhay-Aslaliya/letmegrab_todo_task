import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/todo_model.dart';

class StatusWidget extends StatelessWidget {
  const StatusWidget({super.key, required this.updatedTodo});

  final TodoModel updatedTodo;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        Text(
          "Status:",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: updatedTodo.status == TodoStatus.completed
                ? Colors.green
                : Colors.indigo,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            updatedTodo.status.name.capitalize ?? "",
            style: const TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
