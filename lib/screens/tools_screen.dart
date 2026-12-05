import 'package:flutter/material.dart';
import '../services/backup_service.dart';
import '../data/database.dart';

class ToolsScreen extends StatelessWidget {
 const ToolsScreen({super.key,required this.onThemeChanged,required this.dark});
 final ValueChanged<bool> onThemeChanged;final bool dark;
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Tools & Settings')),
 body:ListView(padding:const EdgeInsets.all(16),children:[
  Card(child:ListTile(leading:const Icon(Icons.backup),title:const Text('Export backup'),
   subtitle:const Text('Save all local data as a JSON file'),onTap:()=>BackupService.exportBackup(context))),
  Card(child:ListTile(leading:const Icon(Icons.restore),title:const Text('Restore backup'),
   subtitle:const Text('Replace this app data from a JSON backup'),onTap:()=>BackupService.restoreBackup(context))),
  Card(child:ListTile(leading:const Icon(Icons.history),title:const Text('Stock history'),
   onTap:()async{final rows=await AppDatabase.instance.stockHistory();if(!context.mounted)return;
    showModalBottomSheet(context:context,isScrollControlled:true,builder:(_)=>SizedBox(height:500,
      child:ListView(padding:const EdgeInsets.all(16),children:[
       const Text('Stock history',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
       ...rows.map((r)=>ListTile(title:Text(r['item_name'] as String),
        subtitle:Text('${r['reason']} • ${r['created_at']}'),
        trailing:Text('${(r['change_amount'] as int)>0?'+':''}${r['change_amount']}')))
      ])));})),
  SwitchListTile(title:const Text('Black theme with Green Neon'),value:dark,onChanged:onThemeChanged),
  const ListTile(leading:Icon(Icons.info_outline),title:Text('Meal Storage'),subtitle:Text('Offline-first starter • Version 1.0.0')),
 ]));
}
