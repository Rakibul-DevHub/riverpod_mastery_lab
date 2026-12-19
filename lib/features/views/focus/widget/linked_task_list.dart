import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:riverpod_mastery_lab/features/views/focus/dummy_data.dart';

class LinkedTaskList extends StatelessWidget {
  final String? selectedTask;
  final List<String> tasks;
  final ValueChanged<String?> onChanged;

  const LinkedTaskList({
    super.key,
    this.selectedTask,
    required this.tasks,
    required this.onChanged,
  });


  @override
  Widget build(BuildContext context) {
    final displayDummyTasks = tasks.isEmpty? kDefaultTask: tasks;
    final String? dropDownTaskValue = tasks.contains(selectedTask)
        ? selectedTask
        : displayDummyTasks.first;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF161E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF263042), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Linked Task",
            style: TextStyle(
              color: Color(0xFF8A99AD),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          Gap(8),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              items: tasks.map((task) {
                return DropdownMenuItem<String>(
                  value: task,
                  child: Text(
                    task,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
              value: dropDownTaskValue,
              hint: const Text(
                'No Task Linked',
                style: TextStyle(color: Colors.white54, fontSize: 16),
              ),
              onChanged: onChanged,
              isExpanded: true,
              icon: const Padding(
                padding: EdgeInsets.only(left: 8.0),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white70,
                  size: 22,
                ),
              ),
              dropdownColor: const Color(0xFF161E2E),
              borderRadius: BorderRadius.circular(12),
              selectedItemBuilder: (context) {
                return tasks.map((item) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      item,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ],
      ),
    );
  }
}
