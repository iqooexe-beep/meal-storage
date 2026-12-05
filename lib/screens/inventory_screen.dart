import 'package:flutter/material.dart';
import '../data/database.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override State<InventoryScreen> createState()=>_InventoryScreenState();
}
class _InventoryScreenState extends State<InventoryScreen>{
  List<Map<String,Object?>> rows=[];
  @override void initState(){super.initState();load();}
  Future<void> load() async {rows=await AppDatabase.instance.inventory();if(mounted)setState((){});}
  @override Widget build(BuildContext context)=>Scaffold(
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>edit(),icon:const Icon(Icons.add),label:const Text('Add item')),
    body:RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(16),children:[
      Text('Inventory',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:8),
      if(rows.isEmpty) const Padding(padding:EdgeInsets.all(24),child:Text('No stock items yet. Tap Add item to begin.')),
      ...rows.map((r)=>Card(child:ListTile(
        leading:const CircleAvatar(child:Icon(Icons.food_bank_outlined)),
        title:Text(r['name'] as String,style:const TextStyle(fontWeight:FontWeight.w600)),
        subtitle:Text('${r['category']} • ${r['quantity']} pieces'),
        trailing:PopupMenuButton<String>(onSelected:(v)async{
          if(v=='edit')await edit(row:r);
          if(v=='delete'){final ok=await confirm('Delete ${r['name']}?');
            if(ok){await AppDatabase.instance.deleteItem(r['id'] as int);load();}}
        },itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Edit')),
          PopupMenuItem(value:'delete',child:Text('Delete'))]),
      ))),
      const SizedBox(height:70),
    ])));
  Future<bool> confirm(String message)async=>await showDialog<bool>(context:context,
    builder:(ctx)=>AlertDialog(title:const Text('Confirm'),content:Text(message),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]))??false;
  Future<void> edit({Map<String,Object?>? row}) async {
    final name=TextEditingController(text:row?['name'] as String? ?? '');
    final qty=TextEditingController(text:'${row?['quantity'] ?? 0}');
    String category=row?['category'] as String? ?? 'Other';
    final result=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(
      title:Text(row==null?'Add inventory item':'Edit inventory item'),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:name,decoration:const InputDecoration(labelText:'Item name')),
        TextField(controller:qty,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Quantity (pieces)')),
        DropdownButtonFormField<String>(value:category,decoration:const InputDecoration(labelText:'Category'),
          items:['Fish','Meat','Vegetables','Eggs','Other'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),
          onChanged:(v)=>setD(()=>category=v??'Other')),
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Save'))])));
    final n=int.tryParse(qty.text);
    if(result==true&&name.text.trim().isNotEmpty&&n!=null&&n>=0){
      await AppDatabase.instance.saveItem(id:row?['id'] as int?,name:name.text.trim(),category:category,quantity:n);load();
    }
  }
}
