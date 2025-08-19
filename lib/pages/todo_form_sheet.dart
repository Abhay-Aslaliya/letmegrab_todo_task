import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/todo_controller.dart';
import '../models/todo_model.dart';
import '../services/local_notification_service.dart';

class TodoFormSheet extends StatefulWidget {
  final TodoModel? todo;

  TodoFormSheet({this.todo});

  @override
  State<TodoFormSheet> createState() => _TodoFormSheetState();
}

class _TodoFormSheetState extends State<TodoFormSheet> {
  final TodoController controller = Get.find<TodoController>();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleCtrl;
  late TextEditingController descCtrl;
  late TextEditingController timeCtrl;

  @override
  void initState() {
    super.initState();
    titleCtrl = TextEditingController(text: widget.todo?.title ?? "");
    descCtrl = TextEditingController(text: widget.todo?.description ?? "");
    timeCtrl = TextEditingController(
      text: widget.todo?.totalSeconds.toString() ?? "",
    );
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    timeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Form(
          key: _formKey,
          child: Wrap(
            runSpacing: 12,
            children: [
              Text(
                widget.todo == null ? "Add New Todo" : "Update Todo",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextFormField(
                controller: titleCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (v) => v!.isEmpty ? "Enter title" : null,
              ),
              TextFormField(
                controller: descCtrl,
                textInputAction: TextInputAction.next,

                decoration: InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (v) => v!.isEmpty ? "Enter description" : null,
              ),
              TextFormField(
                controller: timeCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Time in seconds (max 300)",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (v) {
                  final sec = int.tryParse(v ?? "0") ?? 0;
                  if (sec <= 0 || sec > 300) {
                    return "Enter time between 1-300 sec";
                  }
                  return null;
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      Get.back();
                    },
                    style: TextButton.styleFrom(foregroundColor: Colors.grey),
                    child: const Text("Cancel"),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        if (widget.todo == null) {
                          final newTodo = TodoModel(
                            title: titleCtrl.text,
                            description: descCtrl.text,
                            totalSeconds: int.parse(timeCtrl.text),
                            remainingSeconds: int.parse(timeCtrl.text),
                          );
                          await controller.addTodo(newTodo);
                        } else {
                          widget.todo!.title = titleCtrl.text;
                          widget.todo!.description = descCtrl.text;
                          int newTotalSeconds = int.parse(timeCtrl.text);

                          if (widget.todo!.totalSeconds < newTotalSeconds) {
                            widget.todo!.remainingSeconds =
                                ((widget.todo!.remainingSeconds +
                                (newTotalSeconds - widget.todo!.totalSeconds)));
                            widget.todo!.status = TodoStatus.inProgress;
                          } else {
                            widget.todo!.status = TodoStatus.completed;
                          }
                          widget.todo!.totalSeconds = newTotalSeconds;
                          await controller.updateTodo(widget.todo!);
                          NotificationService().showNotification(
                            title: "Todo",
                            body:
                                'The task ${widget.todo!.title} has been updated.',
                          );
                        }
                        Get.back();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo[400],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(widget.todo == null ? "Save" : "Update"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
