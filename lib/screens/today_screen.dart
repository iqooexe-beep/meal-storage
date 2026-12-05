import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  DateTime date = DateTime.now();
  List<Map<String, Object?>> inventory = [], records = [];
  String selectedType = 'Lunch';
  String? selectedItem;
  final quantity = TextEditingController(text: '1');
  bool saving = false;
  String get dateKey => DateFormat('yyyy-MM-dd').format(date);

  @override
  void initState() { super.initState(); load(); }
  @override
  void dispose() { quantity.dispose(); super.dispose(); }

  Future<void> load() async {
    final inv = await AppDatabase.instance.inventory();
    final rows = await AppDatabase.instance.meals(date: dateKey);
    if (!mounted) return;
    setState(() {
      inventory = inv;
      records = rows;
      if (selectedItem == null || !inv.any((e) => e['name'] == selectedItem)) {
        selectedItem = inv.isEmpty ? null : inv.first['name'] as String;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RefreshIndicator(onRefresh: load, child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 28), children: [
      Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(gradient: LinearGradient(colors: [scheme.primary.withOpacity(.20), scheme.secondary.withOpacity(.08)]), borderRadius: BorderRadius.circular(22), border: Border.all(color: scheme.primary.withOpacity(.35)), boxShadow: [BoxShadow(color: scheme.primary.withOpacity(.13), blurRadius: 18, offset: const Offset(0, 5))]),
        child: Row(children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: scheme.primary.withOpacity(.15), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.calendar_month_rounded, color: scheme.primary)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('MEAL ENTRY', style: TextStyle(fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w900, color: scheme.primary)), const SizedBox(height: 3), Text(DateFormat('EEEE, dd MMM yyyy').format(date), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800))])),
          IconButton(onPressed: pickDate, tooltip: 'Choose date', icon: const Icon(Icons.edit_calendar_rounded)),
        ]),
      ),
      const SizedBox(height: 17),
      Text('Choose meal session', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 9),
      DropdownButtonFormField<String>(
        value: selectedType,
        decoration: InputDecoration(prefixIcon: const Icon(Icons.restaurant_menu_rounded), labelText: 'Meal type', filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
        items: const [DropdownMenuItem(value: 'Lunch', child: Text('Lunch')), DropdownMenuItem(value: 'Dinner', child: Text('Dinner'))],
        onChanged: (v) { if (v != null) setState(() => selectedType = v); },
      ),
      const SizedBox(height: 13),
      _entryCard(context),
      const SizedBox(height: 22),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Meal records', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        Text('${records.length} entries', style: TextStyle(fontSize: 11, color: scheme.primary, fontWeight: FontWeight.w800)),
      ]),
      const SizedBox(height: 9),
      _recordsTable(context),
    ]));
  }

  Widget _entryCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(21), border: Border.all(color: scheme.secondary.withOpacity(.4)), boxShadow: [BoxShadow(color: scheme.secondary.withOpacity(.13), blurRadius: 19, offset: const Offset(0, 5))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(Icons.add_circle_outline_rounded, color: scheme.primary), const SizedBox(width: 8), const Text('Add meal record', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15))]),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: selectedItem,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Stock item', prefixIcon: Icon(Icons.fastfood_rounded), border: OutlineInputBorder()),
          items: inventory.map((e) => DropdownMenuItem(value: e['name'] as String, child: Text('${e['name']}  •  ${e['quantity']} pcs', overflow: TextOverflow.ellipsis))).toList(),
          onChanged: (v) => setState(() => selectedItem = v),
        ),
        const SizedBox(height: 11),
        TextField(controller: quantity, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity consumed', prefixIcon: Icon(Icons.numbers_rounded), suffixText: 'pieces', border: OutlineInputBorder())),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: saving || inventory.isEmpty ? null : saveRecord, icon: saving ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.add_rounded), label: Text(saving ? 'Saving...' : 'Add $selectedType record'), style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)))),
        if (inventory.isEmpty) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Add stock items before recording meals.', style: TextStyle(color: Colors.orange, fontSize: 12))),
      ]),
    );
  }

  Widget _recordsTable(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (records.isEmpty) return Container(padding: const EdgeInsets.all(25), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: scheme.primary.withOpacity(.2))), child: Column(children: [Icon(Icons.receipt_long_rounded, size: 35, color: scheme.primary.withOpacity(.65)), const SizedBox(height: 8), const Text('No meal records for this date', style: TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 3), Text('Choose Lunch or Dinner above to add a record.', style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor))]));
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: scheme.primary.withOpacity(.23)), boxShadow: [BoxShadow(color: scheme.primary.withOpacity(.10), blurRadius: 17)]),
      child: Column(children: [
        Container(color: scheme.primary.withOpacity(.10), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12), child: const Row(children: [Expanded(flex: 3, child: Text('DATE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900))), Expanded(flex: 2, child: Text('MEAL', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900))), Expanded(flex: 4, child: Text('DETAILS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900))), SizedBox(width: 30)])),
        ...records.map((r) => Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Column(children: [
          Row(children: [
            Expanded(flex: 3, child: Text(DateFormat('d MMM').format(DateTime.parse(r['meal_date'] as String)), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
            Expanded(flex: 2, child: Container(alignment: Alignment.center, padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4), decoration: BoxDecoration(color: (r['meal_type'] == 'Lunch' ? const Color(0xFFFFB74D) : const Color(0xFF8B7CFF)).withOpacity(.15), borderRadius: BorderRadius.circular(8)), child: Text(r['meal_type'] as String, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)))),
            Expanded(flex: 4, child: Text('${r['item_name']} - ${r['quantity']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
            SizedBox(width: 30, child: IconButton(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact, tooltip: 'Delete record', icon: const Icon(Icons.delete_outline_rounded, size: 18), onPressed: () => deleteRecord(r))),
          ]),
          Divider(height: 1, color: scheme.primary.withOpacity(.10)),
        ]))),
      ]),
    );
  }

  Future<void> pickDate() async {
    final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (d != null) { setState(() => date = d); await load(); }
  }

  Future<void> saveRecord() async {
    final qty = int.tryParse(quantity.text.trim());
    if (selectedItem == null || qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose an item and enter a valid quantity.')));
      return;
    }
    setState(() => saving = true);
    try {
      await AppDatabase.instance.saveMeal(date: dateKey, type: selectedType, item: selectedItem!, quantity: qty);
      quantity.text = '1';
      await load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$selectedType record added.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally { if (mounted) setState(() => saving = false); }
  }

  Future<void> deleteRecord(Map<String, Object?> row) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Delete record?'), content: const Text('The consumed quantity will be returned to stock.'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete'))])) ?? false;
    if (ok) { await AppDatabase.instance.deleteMeal(row['id'] as int); await load(); }
  }
}
