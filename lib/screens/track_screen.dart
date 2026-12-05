import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database.dart';
import '../services/report_service.dart';

class TrackScreen extends StatefulWidget {const TrackScreen({super.key});@override State<TrackScreen> createState()=>_TrackScreenState();}
class _TrackScreenState extends State<TrackScreen>{
 List<Map<String,Object?>> records=[];
 @override void initState(){super.initState();load();}
 Future<void> load()async{records=await AppDatabase.instance.meals();if(mounted)setState((){});}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
   Text('Meal Track',style:Theme.of(context).textTheme.titleLarge),
   IconButton(tooltip:'Export PDF',onPressed:()=>ReportService.exportPdf(records),icon:const Icon(Icons.picture_as_pdf))]),
  if(records.isEmpty)const Text('No meal history yet.'),
  ...records.map((r)=>Card(child:ListTile(
   leading:const Icon(Icons.restaurant),
   title:Text('${r['meal_type']} • ${r['item_name']}'),
   subtitle:Text('${DateFormat('dd MMM yyyy').format(DateTime.parse(r['meal_date'] as String))} • ${r['quantity']} pieces'),
  ))),
 ]);
}
