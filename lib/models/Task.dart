class Task{
  bool isDone ;
  String? taskText ;
  String? id;

  Task({
    this.id,
    this.taskText,
    this.isDone=false
  });

  static List<Task> tasks = [];

  //get data from json
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'].toString(),
      taskText: json['title'],
      isDone: json['completed']?? false,
    );
  }

  //send data to json
  Map<String,dynamic> toJson(){
    return {
      'id' : id ,
      'title':taskText,
      'completed':isDone
    };
  }


}