import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/services.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});
  Widget section(String title, Future<List<AppUser>> f)=>FutureBuilder<List<AppUser>>(future:f,builder:(c,s){final list=s.data??[];return Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)), const SizedBox(height:10),
    if(!s.hasData)const Center(child:CircularProgressIndicator()),
    if(s.hasData&&list.isEmpty)const Text('No users found'),
    ...list.map((u)=>ListTile(contentPadding:EdgeInsets.zero,leading:CircleAvatar(child:Text(u.name.isEmpty?'?':u.name[0].toUpperCase())),title:Text(u.name,style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text('${u.email}\n${u.regNo}'),isThreeLine:true)),
  ])));});
  @override Widget build(BuildContext context){final db=DatabaseService();return Scaffold(appBar:AppBar(title:const Text('Manage Users')),body:ListView(padding:const EdgeInsets.all(18),children:[
    const Text('Create users in Supabase Auth, then add their profile rows.',style:TextStyle(fontWeight:FontWeight.w700)), const SizedBox(height:16),
    section('Teachers',db.users('teacher')), const SizedBox(height:16), section('Students',db.users('student')),
  ]));}
}
