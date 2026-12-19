import 'package:flutter/material.dart';
import 'package:riverpod_mastery_lab/features/views/focus/dummy_data.dart';
import 'package:riverpod_mastery_lab/features/views/focus/widget/linked_task_list.dart';

class FocusTask extends StatefulWidget {
  const FocusTask({super.key});

  @override
  State<FocusTask> createState() => _FocusTaskState();
}

class _FocusTaskState extends State<FocusTask> {
  bool isLoading = false;
  List<String> tasks = kDefaultTask ;
  String? selectedTask;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Focus",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              "Linked sessions update your Overview.",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsetsGeometry.all(12),
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : tasks.isEmpty
                ? const Text("Data Not Available")
                : LinkedTaskList(
                    tasks: tasks,
                    onChanged: (value) {
                      setState(() {
                        selectedTask = value;
                      });
                    },
                  ),
          ),
          SizedBox(height: 60,)
        ],
      ),
    );
  }
}
