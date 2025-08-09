import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minimal Task List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TaskListScreen(),
    );
  }
}

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late List<Map<String, dynamic>> _tasks;

  @override
  void initState() {
    super.initState();
    _tasks = _getInitialTasks();
  }

  void _startTask(String taskId) {
    setState(() {
      final task = _tasks.firstWhere((t) => t['id'] == taskId);
      task['status'] = 'started';
      task['startDate'] = DateTime.now();
    });
  }

  void _markAsComplete(String taskId) {
    setState(() {
      final task = _tasks.firstWhere((t) => t['id'] == taskId);
      task['status'] = 'completed';
    });
  }

  Future<void> _editDate(String taskId) async {
    final task = _tasks.firstWhere((t) => t['id'] == taskId);
    final newDate = await showDatePicker(
      context: context,
      initialDate: task['dueDate'],
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (newDate != null) {
      setState(() {
        task['dueDate'] = newDate;
        if (task['status'] == 'notStarted') {
          task['startDate'] = newDate; // keep start and due in sync if not started
        }
      });
    }
  }

  String _getRelativeDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final difference = dueDate.difference(now);
    if (difference.isNegative) {
      return 'Overdue';
    } else {
      if (difference.inDays == 0) return 'Due Today';
      if (difference.inDays == 1) return 'Due Tomorrow';
      return 'Due in ${difference.inDays} days';
    }
  }

  String _formatDate(DateTime date) {
    const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return "${months[date.month - 1]} ${date.day}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minimal Task List'),
        elevation: 1,
      ),
      backgroundColor: Colors.grey[100],
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          final status = task['status'];

          final Color timelineColor;
          final bool isDashed;
          if (status == 'completed') {
            timelineColor = Colors.green;
            isDashed = false;
          } else if (status == 'started') {
            timelineColor = Colors.deepPurple;
            isDashed = false;
          } else {
            timelineColor = Colors.grey;
            isDashed = true;
          }

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            color: Colors.white,
            elevation: 0.5,
            child: IntrinsicHeight(
              child: Row(
                children: [
                  CustomPaint(
                    painter: TimelinePainter(color: timelineColor, isDashed: isDashed),
                    size: const Size(20, double.infinity),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(task['id'], style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(task['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 8),
                          Text(task['assignedTo'], style: const TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (status != 'completed')
                          GestureDetector(
                            onTap: () => _editDate(task['id']),
                            child: Row(
                              children: [
                                Text(
                                  _getRelativeDueDate(task['dueDate']),
                                  style: TextStyle(
                                    color: status == 'started' ? Colors.red : Colors.orange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.edit, size: 16, color: Colors.black54),
                              ],
                            ),
                          ),
                        if (status == 'completed')
                          Text(
                            "Completed: ${_formatDate(task['dueDate'])}",
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                          ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              status == 'notStarted' 
                                ? "Start: ${_formatDate(task['startDate'])}"
                                : "Started: ${_formatDate(task['startDate'])}",
                              style: const TextStyle(color: Colors.black54),
                            ),
                            if (status == 'notStarted') ...[
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => _editDate(task['id']),
                                child: const Icon(Icons.edit, size: 16, color: Colors.black54),
                              ),
                            ]
                          ],
                        ),
                        const Spacer(),
                        if (status == 'notStarted')
                          TextButton(
                            onPressed: () => _startTask(task['id']),
                            child: const Text('Start Task'),
                          ),
                        if (status == 'started')
                          TextButton(
                            onPressed: () => _markAsComplete(task['id']),
                            child: const Text('Mark as Complete', style: TextStyle(color: Colors.green)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // just some sample data for now
  List<Map<String, dynamic>> _getInitialTasks() {
    final now = DateTime.now();
    return [
      {
        'id': 'Order-1043', 'title': 'Arrange Pickup', 'assignedTo': 'Sandhya',
        'status': 'started',
        'startDate': now.subtract(const Duration(hours: 10)),
        'dueDate': now.subtract(const Duration(hours: 10)),
      },
      {
        'id': 'Enquiry-3563', 'title': 'Convert Enquiry', 'assignedTo': 'Prashant',
        'status': 'notStarted',
        'startDate': now.add(const Duration(days: 2)),
        'dueDate': now.add(const Duration(days: 2)),
      },
      {
        'id': 'Order-194', 'title': 'Arrange Delivery', 'assignedTo': 'Prashant',
        'status': 'completed',
        'startDate': now.subtract(const Duration(days: 4)),
        'dueDate': now.subtract(const Duration(days: 3)),
      },
    ];
  }
}

class TimelinePainter extends CustomPainter {
  final Color color;
  final bool isDashed;

  TimelinePainter({required this.color, this.isDashed = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0;
    if (isDashed) {
      double startY = 0;
      while (startY < size.height) {
        canvas.drawLine(Offset(size.width / 2, startY), Offset(size.width / 2, startY + 4.0), paint);
        startY += 8.0;
      }
    } else {
      canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), paint);
    }
    canvas.drawCircle(Offset(size.width / 2, 12), 5, paint); // timeline dot
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
