import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quickalert/quickalert.dart';
import '../controllers/todo_controller.dart';
import '../widgets/status_widget.dart';
import '../widgets/title_and_value.dart';
import 'todo_form_sheet.dart';
import 'todo_details_page.dart';

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  final TodoController controller = Get.find<TodoController>();

  @override
  void initState() {
    super.initState();
    controller.searchController.addListener(controller.filterTodos);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScopeNode currentFocus = FocusScope.of(context);

        if (!currentFocus.hasPrimaryFocus) {
          currentFocus.unfocus();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("TODO List", style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.indigo[400],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60.0),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                onTapUpOutside: (event) {
                  FocusScopeNode currentFocus = FocusScope.of(context);

                  if (!currentFocus.hasPrimaryFocus) {
                    currentFocus.unfocus();
                  }
                },
                controller: controller.searchController,
                decoration: InputDecoration(
                  hintText: 'Search todos...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return Center(child: CircularProgressIndicator());
          }
          if (controller.filteredTodos.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment_turned_in,
                    size: 100,
                    color: Colors.grey,
                  ),
                  Text(
                    "No Todos yet!",
                    style: TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemCount: controller.filteredTodos.length,
            itemBuilder: (context, index) {
              final todo = controller.filteredTodos[index];
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Get.to(() => TodoDetailsPage(todo: todo)),
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.3),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TitleAndValue(title: "Title", value: todo.title),
                            TitleAndValue(
                              title: "Description",
                              value: todo.description,
                            ),
                            StatusWidget(updatedTodo: todo),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          QuickAlert.show(
                            context: context,
                            type: QuickAlertType.error,
                            text: "Are you sure you want to delete this todo?",
                            showConfirmBtn: true,
                            confirmBtnText: "Delete",
                            confirmBtnColor: Colors.red,
                            cancelBtnText: "Cancel",
                            showCancelBtn: true,
                            onConfirmBtnTap: () async {
                              await controller.deleteTodo(todo);

                              Get.back();
                            },
                          );
                        },
                        child: const Icon(Icons.delete, color: Colors.red),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
        floatingActionButton: FloatingActionButton.extended(
          label: const Text('Add', style: TextStyle(color: Colors.white)),
          icon: const Icon(Icons.add, color: Colors.white),
          backgroundColor: Colors.indigo[400],
          onPressed: () {
            Get.bottomSheet(TodoFormSheet()).then((value) {
              FocusScopeNode currentFocus = FocusScope.of(context);

              if (!currentFocus.hasPrimaryFocus) {
                currentFocus.unfocus();
              }
            });
          },
        ),
      ),
    );
  }
}
