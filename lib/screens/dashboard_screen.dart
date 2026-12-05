import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.onThemeChanged, required this.dark});
  final ValueChanged<bool> onThemeChanged;
  final bool dark;
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int stock = 0, average = 10, mealCount = 0;
  bool loading = true;
  @override
  void initState() { super.initState(); refresh(); }

  Future<void> refresh() async {
    final s = await AppDatabase.instance.totalStock();
    final a = await AppDatabase.instance.dailyAverage();
    final meals = await AppDatabase.instance.meals(date: DateFormat('yyyy-MM-dd').format(DateTime.now()));
    if (mounted) setState(() { stock = s; average = a; mealCount = meals.length; loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final low = stock < 20;
    final depletion = DateTime.now().add(Duration(days: average > 0 ? (stock / average).ceil() : 0));
    final bazar = depletion.subtract(const Duration(days: 1));
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 28), children: [
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: LinearGradient(colors: [const Color(0xFF102C3A), const Color(0xFF101A2A), scheme.primary.withOpacity(.72)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            boxShadow: [BoxShadow(color: const Color(0xFF00D9FF).withOpacity(.20), blurRadius: 26, offset: const Offset(0, 9))],
            border: Border.all(color: const Color(0xFF00D9FF).withOpacity(.42)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.waves_rounded, color: Color(0xFF72E8FF)), const SizedBox(width: 8), Text('SMART OVERVIEW', style: TextStyle(color: Colors.white.withOpacity(.72), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5))]),
            const SizedBox(height: 15),
            const Text('Kitchen control\ncenter.', style: TextStyle(color: Colors.white, fontSize: 28, height: 1.08, fontWeight: FontWeight.w900)),
            const SizedBox(height: 9),
            Text(DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now()), style: const TextStyle(color: Color(0xFFB5D7E2), fontSize: 12)),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(child: _heroMetric('TOTAL STOCK', '$stock', 'pieces', Icons.inventory_2_rounded)),
              Container(width: 1, height: 48, color: Colors.white.withOpacity(.18)),
              Expanded(child: _heroMetric("TODAY'S RECORDS", '$mealCount', 'entries', Icons.restaurant_rounded)),
            ]),
          ]),
        ),
        const SizedBox(height: 19),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Inventory insights', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          if (loading) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _neonCard(context, icon: Icons.speed_rounded, label: 'Daily average', value: '$average', unit: 'pieces / day', accent: const Color(0xFF8B7CFF))),
          const SizedBox(width: 12),
          Expanded(child: _neonCard(context, icon: low ? Icons.warning_amber_rounded : Icons.verified_rounded, label: 'Stock status', value: low ? 'LOW' : 'GOOD', unit: low ? 'Restock soon' : 'Stock available', accent: low ? const Color(0xFFFF6B83) : const Color(0xFF42E6A4))),
        ]),
        const SizedBox(height: 19),
        Text('Stock forecast', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        _forecastCard(context, depletion, bazar),
        const SizedBox(height: 19),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: scheme.primary.withOpacity(.24)), boxShadow: [BoxShadow(color: scheme.primary.withOpacity(.12), blurRadius: 19, offset: const Offset(0, 5))]),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.shield_moon_rounded, color: scheme.primary, size: 23), const SizedBox(width: 12), const Expanded(child: Text('Your records are saved locally on this phone. Export a backup regularly to keep a safe copy of your data.', style: TextStyle(fontSize: 12, height: 1.45)))]),
        ),
      ]),
    );
  }

  Widget _heroMetric(String label, String value, String unit, IconData icon) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(children: [Icon(icon, color: const Color(0xFF72E8FF), size: 22), const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Color(0xFFB5D7E2), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .8)), Text(value, style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)), Text(unit, style: const TextStyle(color: Color(0xFFB5D7E2), fontSize: 10))]))]),
  );

  Widget _neonCard(BuildContext context, {required IconData icon, required String label, required String value, required String unit, required Color accent}) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(21), border: Border.all(color: accent.withOpacity(.48)), boxShadow: [BoxShadow(color: accent.withOpacity(.17), blurRadius: 19, offset: const Offset(0, 5))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 37, height: 37, decoration: BoxDecoration(color: accent.withOpacity(.13), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: accent)), const SizedBox(height: 14), Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor, fontWeight: FontWeight.w700)), const SizedBox(height: 3), Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: accent)), Text(unit, style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor))]),
  );

  Widget _forecastCard(BuildContext context, DateTime depletion, DateTime bazar) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(21), border: Border.all(color: scheme.secondary.withOpacity(.38)), boxShadow: [BoxShadow(color: scheme.secondary.withOpacity(.14), blurRadius: 20, offset: const Offset(0, 5))]),
      child: Column(children: [
        _dateRow(context, 'Expected stock depletion', depletion, Icons.hourglass_bottom_rounded),
        Padding(padding: const EdgeInsets.symmetric(vertical: 11), child: Divider(color: scheme.primary.withOpacity(.16), height: 1)),
        _dateRow(context, 'Suggested Bazar date', bazar, Icons.shopping_basket_rounded),
        const SizedBox(height: 10),
        Align(alignment: Alignment.centerLeft, child: Text('Estimate based on your daily average.', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor))),
        const SizedBox(height: 12),
        Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: editAverage, icon: const Icon(Icons.edit_rounded, size: 16), label: const Text('Edit daily average'))),
      ]),
    );
  }

  Widget _dateRow(BuildContext context, String label, DateTime date, IconData icon) => Row(children: [Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 10), Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))), Text(DateFormat('dd MMM yyyy').format(date), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12))]);

  Future<void> editAverage() async {
    final c = TextEditingController(text: '$average');
    final value = await showDialog<int>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Daily average'),
      content: TextField(controller: c, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Pieces used per day')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(ctx, int.tryParse(c.text)), child: const Text('Save'))],
    ));
    if (value != null && value > 0) { await AppDatabase.instance.setDailyAverage(value); await refresh(); }
  }
}
