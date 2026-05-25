import 'package:daily_tasks/models/Task.dart';
import 'package:daily_tasks/services/taskService.dart';
import 'package:daily_tasks/widgets/Task_tile.dart';
import 'package:flutter/material.dart';
import 'screens/doneTask.dart';

void main() {
  runApp(const MaterialApp(home:HomePage()));
}

class HomePage extends StatefulWidget {

  const HomePage({super.key});


  @override
  State<HomePage> createState() => _HomePageState();

}

class _HomePageState extends State<HomePage> {

  final TextEditingController task_content = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  //fun that return the list
  List<Task> _getPendingTasks() {
    return Task.tasks.where((t) => !t.isDone).toList();
  }

  //will get list of task from API lat
  late Future<List<Task>> _tasksFuture;


  //get the data one time at the regaining
  //will get list of task from API lat
  @override
  void initState() {
    super.initState();
    _tasksFuture =  taskService().getTask();
  }

  void _refreshTasks() {
    setState(() {
      _tasksFuture = taskService().getTask();
    });
  }

  @override
  Widget build(BuildContext context) {

    final taskList = _getPendingTasks();

    return Scaffold(
      backgroundColor:Color(0xFFEEEFF5),
      appBar: AppBar(
        title: Text("Task App",style: TextStyle(color:Colors.white),),
        backgroundColor: Color(0xFF661809),
      ),
      drawer: Drawer(
        child: ListView(
          children:<Widget> [
            const DrawerHeader(
                child: Column(
                  children: [
                    CircleAvatar(
                      backgroundImage:AssetImage("asset/user_image.jpg"),
                      radius: 50,
                    ),
                    Text("User name",style: TextStyle(fontSize: 10),),
                  ],
                )),
            ListTile(
              leading: CircleAvatar(
                  backgroundColor: Color(0xffF5A927), // لون الدائرة
                  child: Icon(Icons.home,
                    color: Colors.white, // لون الأيقونة
                    size: 20,)
              ),
              title: Text("Home page"),
              onTap: (){

                Navigator.pop(context);
                },

            ),
            ListTile(
              leading: CircleAvatar(
                  backgroundColor: Color(0xffF5A927), // لون الدائرة
                  child: Icon(Icons.done,
                    color: Colors.green, // لون الأيقونة
                    size: 20,)
              ),
              title: Text("Completed tasks"),
              onTap: (){
                Navigator.push(context,
                    MaterialPageRoute(builder: (context)=> doneTask())
                );

              },

            )
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
                margin: EdgeInsets.only(top: 20,left: 25),
                child: Text("All Tasks")
            ),
            //with builder to reload the list
            /* very important must specify which type of data will build
            so the app dose not get stuck
             */
            FutureBuilder<List<Task>>(
                future: _tasksFuture,
                builder: (context,snapshot){
        
                  debugPrint("حالة الـ Future الحالية: ${snapshot.connectionState}");
        
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
        
                  if (snapshot.hasError) {
                    debugPrint("❌ حدث خطأ: ${snapshot.error}");
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("حدث خطأ في الاتصال: ${snapshot.error}", style: const TextStyle(fontSize: 11)),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _refreshTasks,
                            child: const Text("إعادة المحاولة"),
                          )
                        ],
                      ),
                    );                  }
        
                  if (snapshot.hasData) {
                    print("نحنا هنا داخل شرط اذا في بيانات ");
        
                    print(snapshot.hasData);
                    print(snapshot.data);
        
                    final List<Task> alltasks = snapshot.data!;
                    print("هاذا طول اللسته كاملة${alltasks.length}");
        
                    final List<Task> visibelTask = alltasks.where((t) => !t.isDone).toList();
        
                    return ListView.builder(
                        itemCount: visibelTask.length,
                        shrinkWrap: true, //list take space of its items
                        itemBuilder: (context,index){
                          final task = visibelTask[index];
                          return task_tile(task: task,onDelet:_deletetask,onTaskChange: (){
                            setState(() {
                              //empty just to reload the page
                              _refreshTasks();
                            });
                          } );
                        }
                    );
        
                  }
                  // return const Center(child: CircularProgressIndicator());
                  return Center(child:Text("No task !"));
        
                }),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                margin: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Color(0xffF5A927),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                    icon: Icon(Icons.add,color: Colors.white,),
                    onPressed: (){
                      addDialgo();
                    }
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  void _deletetask (String id) {
    setState(() {
      _tasksFuture = taskService().getTask();
    });
  }

  void addDialgo() async {

    showDialog(context: context, builder: (context){
      return AlertDialog(
        title: Center(child: Text("Add new task",style: TextStyle(fontSize: 10),)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Form(
                key: _formKey,
                child: TextFormField(
                  controller: task_content,
                  style: TextStyle(fontSize: 10),
                  maxLength: 40,
                  decoration: InputDecoration(
                    labelText: 'Task',
                    counterText: "",
                    errorStyle: TextStyle(fontSize: 8),
                    labelStyle: TextStyle(fontSize: 10,color:Color(0xFF661809) ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF661809), width: 2.0),
                    ),
                  ),

                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    int lines = value.split('\n').length;
                    if (lines>1) {
                      return 'long text ';
                    }
                    return null;
                  },

                )
            ),
            SizedBox(height: 50,),
            Align(
              alignment: Alignment.bottomCenter,
              child: ElevatedButton(onPressed: () async{

                if (_formKey.currentState!.validate()){

                  //i use this variable to generate id but with api it generate id
                  int randomInt ;

                  Task newTask = Task(taskText: task_content.text);

                  try {
                    await taskService().createTask(newTask);
                    _refreshTasks();
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("added successfully!",style: TextStyle(fontSize: 8),)),
                    );

                    // taskList.add(newTask);
                  } catch (error) {
                    print("Something wrong! $error");
                  }

                }

              },
                child: Text('Add',style: TextStyle(color: Color(0xffF5A927)),),
              ),

            ),
          ],
        ),
      );
    });
  }

}

