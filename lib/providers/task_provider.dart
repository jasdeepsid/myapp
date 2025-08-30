import 'package:myapp/services/task_service.dart';
import 'package:provider/provider.dart';
import 'package:myapp/models/task.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';


//create a task provider to manage state
class TaskProvider extends ChangeNotifier {
  final TaskService taskService = TaskService();
  List<Task> tasks = [];

  //populates tasks list/array with documents from database
  //notifies the root provider of stateful change
  Future<void> loadTasks() async {
    tasks = await taskService.fetchTasks();
    notifyListeners();
  }

  Future<void> addTask(String name) async {
    //check to see if name is not empty or null
    if (name.trim().isNotEmpty) {
      //add the trimmed task name to the database
      final id = await taskService.addTask(name.trim());
      //adding the task name to the local list held in memory
      tasks.add(Task(id: id, name: name, completed: false));
      notifyListeners();
    }
  }

  Future<void> updateTask(int index, bool completed) async {
    //uses array index to find tasks
    final task = tasks[index];
    //update the task collection in the database by id, using bool for completed
    await taskService.updateTask(task.id, completed);
    //updating the local tasks list
    tasks[index] = Task(id: task.id, name: task.name, completed: completed);
    notifyListeners();
  }

  Future<void> removeTask(int index) async {
    //uses array index  to find tasks
    final task = tasks[index];
    //delete the task from the collection
    await taskService.deleteTasks(task.id);
    //remote the task from the list in memory
    tasks.removeAt(index);
    notifyListeners();
  }
}

class Home_Page extends StatefulWidget {
  const Home_Page({super.key});

  @override
  State<Home_Page> createState() => _Home_PageState();
}

class _Home_PageState extends State<Home_Page> {
  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).loadTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(child: Image.asset('assets/rdplogo.png', height: 80)),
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
      body: Column(
        children: [
          TableCalendar(
            calendarFormat: CalendarFormat.month,
            focusedDay: DateTime.now(),
            firstDay: DateTime(2025),
            lastDay: DateTime(2026),
          ),
          Consumer<TaskProvider>( builder:(context, taskProvider, child){
            return buildAddTaskSection(
              nameController,
              () async {
                await taskProvider.addTask(nameController.text);
                nameController.clear();
              });
          })
        ],
      ),
      drawer: Drawer(),
    );
  }
}

//Build the section for adding tasks
Widget buildAddTaskSection(nameController, addTask) {
  return Container(
    decoration: BoxDecoration(color: Colors.white),
    child: Row(
      children: [
        Expanded(
          child: Container(
            child: TextField(
              maxLength: 32,
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Add Task',
                border: OutlineInputBorder(),
              )
          )
          ),
        ),
        ElevatedButton(onPressed: addTask, child: Text('Add Task')),
      ],
    ),
  );
}