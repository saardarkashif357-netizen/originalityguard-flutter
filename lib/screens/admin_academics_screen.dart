import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../services/services.dart';

class AdminAcademicsScreen extends StatefulWidget{const AdminAcademicsScreen({super.key});@override State<AdminAcademicsScreen> createState()=>_AdminAcademicsScreenState();}
class _AdminAcademicsScreenState extends State<AdminAcademicsScreen>{
  final course=TextEditingController(); final code=TextEditingController(); final cls=TextEditingController(); final dept=TextEditingController(text:'Computer Science');
  Future<void> addCourse()async{if(course.text.trim().isEmpty)return;await DatabaseService().createCourse({'id':const Uuid().v4(),'course_name':course.text.trim(),'course_code':code.text.trim(),'semester':'5'});if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Course added')));}
  Future<void> addClass()async{if(cls.text.trim().isEmpty)return;await DatabaseService().createClassRoom({'id':const Uuid().v4(),'class_name':cls.text.trim(),'department':dept.text.trim(),'semester':'5','section':'A','session':'SP24'});if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Class added')));}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Courses & Classes')),body:ListView(padding:const EdgeInsets.all(18),children:[
    Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[const Text('Add Course',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:14),TextField(controller:course,decoration:const InputDecoration(labelText:'Course Name')),const SizedBox(height:12),TextField(controller:code,decoration:const InputDecoration(labelText:'Course Code')),const SizedBox(height:12),ElevatedButton(onPressed:addCourse,child:const Text('Save Course'))]))),
    const SizedBox(height:16),
    Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[const Text('Add Class / Section',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:14),TextField(controller:cls,decoration:const InputDecoration(labelText:'Class Name')),const SizedBox(height:12),TextField(controller:dept,decoration:const InputDecoration(labelText:'Department')),const SizedBox(height:12),ElevatedButton(onPressed:addClass,child:const Text('Save Class'))]))),
  ]));
}
