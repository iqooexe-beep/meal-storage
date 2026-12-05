import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key,required this.onThemeChanged,required this.dark});
  final ValueChanged<bool> onThemeChanged; final bool dark;
  @override State<DashboardScreen> createState()=>_DashboardScreenState();
}
class _DashboardScreenState extends State<DashboardScreen> {
  int stock=0, average=10; bool loading=true;
  @override void initState(){super.initState();refresh();}
  Future<void> refresh() async {
    final s=await AppDatabase.instance.totalStock();
    final a=await AppDatabase.instance.dailyAverage();
    if(mounted) setState(() { stock=s; average=a; loading=false; });
  }
  @override Widget build(BuildContext context) {
    final low=stock<20;
    final depletion=DateTime.now().add(Duration(days:average>0?(stock/average).ceil():0));
    final bazar=depletion.subtract(const Duration(days:1));
    return RefreshIndicator(onRefresh:refresh,child:ListView(padding:const EdgeInsets.all(16),
      children:[
        Card(color:low?Colors.red.shade100:null,child:Padding(padding:const EdgeInsets.all(20),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Available stock',style:Theme.of(context).textTheme.titleMedium),
            Text('$stock pieces',style:TextStyle(fontSize:34,fontWeight:FontWeight.bold,
              color:low?Colors.red.shade900:null)),
            if(low) const Text('Low stock — fewer than 20 pieces remaining',
              style:TextStyle(color:Colors.red,fontWeight:FontWeight.bold)),
          ]))),
        const SizedBox(height:14),
        Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(
          crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('Average meals / pieces used per day'),
            Row(children:[Expanded(child:Text('$average per day',
              style:Theme.of(context).textTheme.headlineSmall)),
              IconButton(onPressed:editAverage,icon:const Icon(Icons.edit))]),
            const Divider(),
            _dateRow('Expected stock depletion',depletion),
            _dateRow('Expected Bazar date',bazar),
            const Text('Estimate only; update the daily average as needed.',
              style:TextStyle(fontSize:12,color:Colors.grey)),
          ]))),
        const SizedBox(height:12),
        SwitchListTile(title:const Text('Black theme with Green Neon'),
          value:widget.dark,onChanged:widget.onThemeChanged),
        const SizedBox(height:8),
        const Card(child:Padding(padding:EdgeInsets.all(16),
          child:Text('Your data is stored locally on this phone. Export a backup regularly to move it to another device.'))),
      ]));
  }
  Widget _dateRow(String label,DateTime date)=>Padding(
    padding:const EdgeInsets.symmetric(vertical:6),
    child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
      Expanded(child:Text(label)),Text(DateFormat('dd MMM yyyy').format(date),
        style:const TextStyle(fontWeight:FontWeight.bold))]));
  Future<void> editAverage() async {
    final c=TextEditingController(text:'$average');
    final value=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Daily average'),
      content:TextField(controller:c,keyboardType:TextInputType.number,
        decoration:const InputDecoration(labelText:'Pieces used per day')),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,int.tryParse(c.text)),
          child:const Text('Save'))]));
    if(value!=null&&value>0){await AppDatabase.instance.setDailyAverage(value);refresh();}
  }
}
