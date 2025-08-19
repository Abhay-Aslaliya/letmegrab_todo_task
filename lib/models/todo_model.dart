enum TodoStatus { todo, inProgress, completed }

class TodoModel {
  int? id;
  String title;
  String description;
  int totalSeconds;
  int remainingSeconds;
  TodoStatus status;
  bool isRunning;

  TodoModel({
    this.id,
    required this.title,
    required this.description,
    required this.totalSeconds,
    required this.remainingSeconds,
    this.status = TodoStatus.todo,
    this.isRunning = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'totalSeconds': totalSeconds,
      'remainingSeconds': remainingSeconds,
      'status': status.name,
      'isRunning': isRunning ? 1 : 0,
    };
  }

  factory TodoModel.fromMap(Map<String, dynamic> map) {
    return TodoModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      totalSeconds: map['totalSeconds'],
      remainingSeconds: map['remainingSeconds'],
      status: TodoStatus.values.byName(map['status']),
      isRunning: map['isRunning'] == 1,
    );
  }
}
