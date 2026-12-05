import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database.dart';

class TodayScreen extends StatefulWidget {const TodayScreen({super.key});@override State<TodayScreen> createState()=>_TodayScreenState();}
class _TodayScreenState extends State<TodayScreen>{
 DateTime date=DateTime.now(); List<Map<String,Object?>> inventory=[],records=[];
 @override void initState(){super.initState();load();}
 String get dateKey=>DateFormat('yyyy-MM-dd').format(date);
 Future<void> load()async{inventory=await AppDatabase.instance.inventory();records=await AppDatabase.instance.meals(date:dateKey);if(mounted)setState((){});}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
   Text('Meal records',style:Theme.of(context).textTheme.titleLarge),
   TextButton.icon(onPressed:pickDate,icon:const Icon(Icons.calendar_month),label:Text(DateFormat('dd MMM').format(date)))]),
  for(final type in ['Lunch','Dinner']) ...[
   Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
      Text(type,style:Theme.of(context).textTheme.titleMedium),
      TextButton.icon(onPressed:()=>add(type),icon:const Icon(Icons.add),label:const Text('Record'))]),
    ...records.where((r)=>r['meal_type']==type).map((r)=>ListTile(
      contentPadding:EdgeInsets.zero,title:Text(r['item_name'] as String),
      subtitle:Text('${r['quantity']} pieces'),
      trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{
        final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(
          title:const Text('Delete record?'),content:const Text('Stock will be restored.'),
          actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),
            FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Delete'))]))??false;
        if(ok){await AppDatabase.instance.deleteMeal(r['id'] as int);load();}
      }))),
    if(records.where((r)=>r['meal_type']==type).isEmpty) const Text('No items recorded.')
   ]))),
  ],
 ]);
 Future<void> pickDate()async{final d=await showDatePicker(context:context,initialDate:date,firstDate:DateTime(2020),lastDate:DateTime(2100));if(d!=null){date=d;load();}}
 Future<void> add(String type)async{
  if(inventory.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Add inventory items first.')));return;}
  String item=inventory.first['name'] as String;final q=TextEditingController(text:'1');
  final ok=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,setD)=>AlertDialog(
   title:Text('Record $type'),
   content:Column(mainAxisSize:MainAxisSize.min,children:[
    DropdownButtonFormField<String>(value:item,items:inventory.map((e)=>DropdownMenuItem(value:e['name'] as String,child:Text('${e['name']} (${e['quantity']})'))).toList(),onChanged:(v)=>setD(()=>item=v??item)),
    TextField(controller:q,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Quantity consumed')),
   ]),
   actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),
    FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Save'))])));
  final qty=int.tryParse(q.text);
  if(ok==true&&qty!=null&&qty>0){try{
    await AppDatabase.instance.saveMeal(date:dateKey,type:type,item:item,quantity:qty);await load();
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString().replaceFirst('Exception: ',''))));}}
 }
}
