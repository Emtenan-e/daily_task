import 'dart:async';
import '../models/Task.dart';
import 'dart:convert';
import 'package:http/http.dart' as http ;

class taskService {

  //ip of pc
  final String basicUrl = 'http://YOUR_API_URL';

  Future<List<Task>> getTask() async{

    print("بدا لاتصال بالشبكه هنا ");

    //http to get
    final response = await http.get(Uri.parse(basicUrl));
    print("البيانات القادمة من السيرفر: ${response.body}");
    print("${response.statusCode}بدا لاتصال بالشبكه هنا ");

    //check response state
    if(response.statusCode==200){
      final List <dynamic> jsonData = jsonDecode(response.body);
      print("عدد العناصر كاملة${jsonData.length}");

      //will use fromJson
      List<Task> tasksList = jsonData.map((dynamic e)=>Task.fromJson(e)).toList();
      return tasksList;
    }else{
      throw Exception('Filed to load task! ${response.statusCode}');
    }
  }

  //http to post
  Future<Task> createTask(Task task) async{

    final response = await http.post(
        Uri.parse(basicUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(task.toJson())  //will use toJason
    );
    print("${response.statusCode}");

    if(response.statusCode==200 ||response.statusCode == 201){
      return Task.fromJson(jsonDecode(response.body));
    }else{
      throw Exception('Filed to load task! ${response.statusCode}');
    }

  }

 Future<Task> updateCheck(String id,bool isCompleted) async{

   final response = await http.patch(Uri.parse("$basicUrl/$id"),
     headers: {'Content-Type': 'application/json'},
     body: jsonEncode({'completed': isCompleted}),
   );

   if(response.statusCode==200 ||response.statusCode == 201){
     return Task.fromJson(jsonDecode(response.body));
   }else{
     throw Exception('Filed to update task! ${response.statusCode}');
   }

 }

 Future<Task> deleteTask(String id)async{

   final response = await http.delete(Uri.parse("$basicUrl/$id"));

   if(response.statusCode==200 ||response.statusCode == 201){
     return Task.fromJson(jsonDecode(response.body));
   }else{
     throw Exception('Filed to update task! ${response.statusCode}');
   }

 }

}