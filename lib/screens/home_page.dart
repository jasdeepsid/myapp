import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:myapp/models/task.dart';
import 'package:myapp/providers/task_provider.dart';

// This is the main screen of the app 
class Home_Page extends StatefulWidget {
  const Home_Page({super.key});

  @override
  State<Home_Page> createState() => _Home_PageState();
}

class _Home_PageState extends State<Home_Page> {
  // this is text controller that readthe user types for a new task
  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load all tasks from the database when the screen first opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).loadTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The blue top bar of the app
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // it Shows the logo
            Expanded(child: Image.asset('assets/rdplogo.png', height: 80)),

            // this is title of the app
            const Text(
              'Daily Planner',
              style: TextStyle(
                fontFamily: 'Caveat',
                fontSize: 32,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),

      // Main content of the screen
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // calendar at the top
                  TableCalendar(
                    calendarFormat: CalendarFormat.month,
                    focusedDay: DateTime.now(),
                    firstDay: DateTime(2025),
                    lastDay: DateTime(2026),
                  ),

                  // Shows the list of tasks
                  Consumer<TaskProvider>(
                    builder: (context, taskProvider, child) {
                      return buildTaskItem(
                        taskProvider.tasks,
                        taskProvider.removeTask,
                        taskProvider.updateTask,
                      );
                    },
                  ),

                  //  this the Section in the bottom for adding new tasks
                  Consumer<TaskProvider>(
                    builder: (context, taskProvider, child) {
                      return buildAddTaskSection(nameController, () async {
                        await taskProvider.addTask(nameController.text);
                        nameController.clear(); // Clear the text box after adding
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      //side drawer
      drawer: Drawer(),
    );
  }
}

// Section at the bottom: lets the user type and add a new task
Widget buildAddTaskSection(nameController, addTask) {
  return Container(
    decoration: const BoxDecoration(color: Colors.white),
    child: Row(
      children: [
        // Text box for type task name
        Expanded(
          child: TextField(
            maxLength: 32,
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Add Task',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        // Button that adds the task
        ElevatedButton(onPressed: addTask, child: const Text('Add Task')),
      ],
    ),
  );
}

//It Builds the list of all tasks on screen
Widget buildTaskItem(
  List<Task> tasks,
  Function(int) removeTasks,
  Function(int, bool) updateTask,
) {
  return ListView.builder(
    shrinkWrap: true, 
    physics: const NeverScrollableScrollPhysics(),
    itemCount: tasks.length, // Number of tasks
    itemBuilder: (context, index) {
      final task = tasks[index];
      final isEven = index % 2 == 0; //It for coloring rows differently

      return Padding(
        padding: const EdgeInsets.all(1.0),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          // Alternate colors for task rows
          tileColor: isEven ? Colors.blue : Colors.green,

          //circle icon depending on task status
          leading: Icon(
            task.completed ? Icons.check_circle : Icons.circle_outlined,
          ),

          // The task name 
          title: Text(
            task.name,
            style: TextStyle(
              decoration: task.completed ? TextDecoration.lineThrough : null,
              fontSize: 22,
            ),
          ),

          // Check box and delete button
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Mark task as completed or not
              Checkbox(
                value: task.completed,
                onChanged: (value) => {updateTask(index, value!)},
              ),
              // Delete the task
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => removeTasks(index),
              ),
            ],
          ),
        ),
      );
    },
  );
}
