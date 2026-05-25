import 'package:daily_tasks/models/Task.dart';
import 'package:daily_tasks/services//taskService.dart';
import 'package:daily_tasks/widgets/Task_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class doneTask extends StatefulWidget {

  @override
  State<doneTask> createState() => _doneTaskState();
}

class _doneTaskState extends State<doneTask> {


  late Future<List<Task>> _tasksFuture;

  @override
  void initState() {
    // TODO: implement initState
    _tasksFuture = taskService().getTask();
  }

  void refreshList (){
    setState(() {
      _tasksFuture = taskService().getTask();
    });
  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
                margin: EdgeInsets.only(top: 20,left: 25),
                child: Text("Done Tasks")
            ),
            //with builder to reload the list
            Expanded(

              child: FutureBuilder<List<Task>> (
                  future: _tasksFuture,
                  builder: (context,snapshot){

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if(snapshot.hasError){
                      debugPrint("❌ حدث خطأ: ${snapshot.error}");
                    }

                    if(snapshot.hasData){
                      final List<Task> alltasks = snapshot.data!;
                      final List<Task> doneTask = alltasks.where((t) => t.isDone).toList();

                      return ListView.builder(
                          itemCount: doneTask.length,
                          itemBuilder: (context,index){
                            final task = doneTask[index];
                            return task_tile(task: task,onDelet:_deletetask,onTaskChange: (){
                              setState(() {
                                //empty just to reload the page
                                refreshList();

                              });
                            } );
                          }

                      );

                    }

                    return Center(child:Text("No task !"));

                  }



              )
            )
          ],

        ),
      ),
    );
  }

  void _deletetask (String id) {
    setState(() {
      refreshList();
    });
  }


}