import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportService {
 static Future<void> exportPdf(List<Map<String,Object?>> rows) async {
  final pdf=pw.Document();
  final grouped=<String,int>{};
  for(final r in rows){final key=r['item_name'] as String;grouped[key]=(grouped[key]??0)+(r['quantity'] as int);}
  pdf.addPage(pw.MultiPage(build:(context)=>[
   pw.Text('MEAL STORAGE',style:pw.TextStyle(fontSize:22,fontWeight:pw.FontWeight.bold)),
   pw.Text('Meal consumption report'),
   pw.SizedBox(height:12),
   pw.Table.fromTextArray(headers:['Date','Meal','Item','Quantity'],
    data:rows.map((r)=>[
     DateFormat('dd MMM yyyy').format(DateTime.parse(r['meal_date'] as String)),
     r['meal_type'],r['item_name'],'${r['quantity']} pcs']).toList()),
   pw.SizedBox(height:18),
   pw.Text('Item-wise totals',style:pw.TextStyle(fontSize:16,fontWeight:pw.FontWeight.bold)),
   pw.Table.fromTextArray(headers:['Item','Total consumed'],
    data:grouped.entries.map((e)=>[e.key,'${e.value} pcs']).toList()),
   pw.SizedBox(height:12),
   pw.Text('Total records: ${rows.length}'),
  ]));
  await Printing.layoutPdf(onLayout:(_)=>pdf.save());
 }
}
