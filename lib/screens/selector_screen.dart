import 'dart:math';
import 'package:flutter/material.dart';
import '../data/database.dart';

class SelectorScreen extends StatefulWidget {const SelectorScreen({super.key});@override State<SelectorScreen> createState()=>_SelectorScreenState();}
class _SelectorScreenState extends State<SelectorScreen>{
 List<Map<String,Object?>> stock=[];String? lunch,dinner;
 @override void initState(){super.initState();load();}
 Future<void> load()async{stock=await AppDatabase.instance.inventory();if(mounted)setState((){});}
 void spin(){final options=stock.where((e)=>(e['quantity'] as int)>0).map((e)=>e['name'] as String).toList();
  if(options.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('No available stock items.')));return;}
  final r=Random();setState((){lunch=options[r.nextInt(options.length)];final other=options.where((e)=>e!=lunch).toList();dinner=other.isEmpty?null:other[r.nextInt(other.length)];});
 }
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  Text('Meal Selector',style:Theme.of(context).textTheme.titleLarge),
  const SizedBox(height:8),const Text('Random suggestions use available inventory. Choosing a meal does not deduct stock.'),
  const SizedBox(height:20),
  _result('Lunch',lunch),const SizedBox(height:12),_result('Dinner',dinner),
  const SizedBox(height:20),FilledButton.icon(onPressed:spin,icon:const Icon(Icons.casino),label:const Text('Spin meals')),
  TextButton(onPressed:load,child:const Text('Refresh inventory')),
 ]);
 Widget _result(String label,String? value)=>Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(children:[
  Text(label,style:Theme.of(context).textTheme.titleMedium),
  const SizedBox(height:8),Text(value??'Spin to choose',style:Theme.of(context).textTheme.headlineSmall),
 ])));
}
