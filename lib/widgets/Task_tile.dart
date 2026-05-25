import 'package:daily_tasks/models/Task.dart';
import 'package:daily_tasks/services//taskService.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class task_tile extends StatefulWidget{

  final Task task;
  final onDelet ;
  //to reload the homepage after checkbox change
  final VoidCallback  onTaskChange ;

  task_tile({
    super.key,
    required this.task,
    required this.onDelet,
    required this.onTaskChange,
    });

  @override
  State<task_tile> createState() => _task_tileState();
}

class _task_tileState extends State<task_tile> {

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Material(
        elevation: 2,
        color: Colors.white,
        borderRadius: BorderRadiusGeometry.circular(20),
        //so border not get out of width

        clipBehavior: Clip.antiAlias,
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          onTap: (){},
          tileColor: Colors.white,
          leading: Checkbox(
              value: widget.task.isDone,
              onChanged: (bool? value)async{

                bool previousState = widget.task.isDone;

                setState(() {
                  widget.task.isDone = value!;

                });

                try{

                  await taskService().updateCheck(widget.task.id!,value!);
                  widget.onTaskChange();

                  if(value==true){
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content:
                        Text("Well don!",style: TextStyle(fontSize: 8),))
                    );

                  }
                }catch(erro){
                  setState(() {
                    widget.task.isDone = previousState;
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("فشل التحديث: تأكد من الاتصال بالإنترنت")),
                  );

                }



              }),
          title: Text(widget.task.taskText??"",
            style:TextStyle(fontSize: 8 ,
                decoration: widget.task.isDone ? TextDecoration.lineThrough: null )
            ,)
          ,
          trailing: Container(
            width: 24,height: 24,
            decoration: BoxDecoration(
              color: Color(0xFFDA4040),
              borderRadius: BorderRadius.circular(5),
            ),
            child: IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: ()async {

                  try{
                    await taskService().deleteTask(widget.task.id!);
                    widget.onTaskChange;

                    widget.onDelet(widget.task.id);

                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('task deleted!',
                                style: TextStyle(fontSize: 8))));


                  }catch(error){
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("something went wrong$error")),
                    );

                  }

                },
                icon: Icon(Icons.delete,color: Colors.white,size: 20,))
          ),
        ),
      ),
    );
  }
}


//correct background color of tile