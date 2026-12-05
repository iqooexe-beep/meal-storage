import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import '../data/database.dart';

class BackupService {
 static Future<void> exportBackup(BuildContext context) async {
  final db=await AppDatabase.instance.db;
  final data=<String,dynamic>{};
  for(final table in ['inventory','meals','stock_history','selector_history','settings']){
   data[table]=await db.query(table);
  }
  final json=const JsonEncoder.withIndent('  ').convert({
   'app':'Meal Storage','schema_version':1,'exported_at':DateTime.now().toIso8601String(),'data':data});
  final dir=Directory.systemTemp;
  final file=File(p.join(dir.path,'meal_storage_backup_${DateTime.now().millisecondsSinceEpoch}.json'));
  await file.writeAsString(json);
  await Share.shareXFiles([XFile(file.path)],text:'Meal Storage backup');
 }
 static Future<void> restoreBackup(BuildContext context) async {
  final picked=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json'],withData:true);
  if(picked==null)return;
  try{
   final bytes=picked.files.single.bytes;
   final path=picked.files.single.path;
   final raw=bytes!=null?utf8.decode(bytes):await File(path!).readAsString();
   final decoded=jsonDecode(raw) as Map<String,dynamic>;
   final data=decoded['data'] as Map<String,dynamic>;
   if(!context.mounted)return;
   final confirm=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(
    title:const Text('Replace all app data?'),
    content:const Text('Restore replaces current inventory, meals, history and settings. Export a backup first.'),
    actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),
     FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Restore'))]))??false;
   if(!confirm)return;
   final db=await AppDatabase.instance.db;
   await db.transaction((txn)async{
    for(final table in ['inventory','meals','stock_history','selector_history','settings']){
     await txn.delete(table);
     final rows=(data[table] as List<dynamic>? ?? []);
     for(final row in rows){
      final map=Map<String,Object?>.from(row as Map);
      map.remove('id');
      await txn.insert(table,map);
     }
    }
   });
   if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Backup restored.')));
  }catch(e){
   if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Could not restore backup: $e')));
  }
 }
}
