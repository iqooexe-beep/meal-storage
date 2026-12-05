import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'inventory_screen.dart';
import 'today_screen.dart';
import 'selector_screen.dart';
import 'track_screen.dart';
import 'tools_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.onThemeChanged, required this.dark});
  final ValueChanged<bool> onThemeChanged;
  final bool dark;
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  // Dashboard is Home; bottom navigation is Home, Today, and Stocks.
  int page = 0;
  static const _titles = ['Home', 'Stocks', 'Today', 'Meal Selector', 'Meal History'];
  late List<Widget> _pages;

  @override
  void didUpdateWidget(covariant HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dark != widget.dark || oldWidget.onThemeChanged != widget.onThemeChanged) {
      _pages = _makePages();
    }
  }

  List<Widget> _makePages() => [
    DashboardScreen(onThemeChanged: widget.onThemeChanged, dark: widget.dark),
    const InventoryScreen(),
    const TodayScreen(),
    const SelectorScreen(),
    const TrackScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pages = _makePages();
  }

  void _go(int value) => setState(() => page = value);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: Builder(builder: (drawerContext) => IconButton(
          tooltip: 'Open navigation',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(drawerContext).openDrawer(),
        )),
        title: Text(_titles[page], style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: .2)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: scheme.primary.withOpacity(.10),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: scheme.primary.withOpacity(.35)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.bolt_rounded, size: 15, color: scheme.primary),
              const SizedBox(width: 4),
              Text('STORAGE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.1, color: scheme.primary)),
            ]),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: IndexedStack(index: page, children: _pages),
      bottomNavigationBar: _bottomBar(context),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Drawer(
      width: 300,
      child: SafeArea(
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 24, 18, 22),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [scheme.primary.withOpacity(.24), scheme.secondary.withOpacity(.08)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              border: Border(bottom: BorderSide(color: scheme.primary.withOpacity(.25))),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: scheme.primary.withOpacity(.16), borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: scheme.primary.withOpacity(.28), blurRadius: 18)]), child: Icon(Icons.inventory_2_rounded, color: scheme.primary, size: 27)),
              const SizedBox(height: 14),
              const Text('MEAL STORAGE', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
              const SizedBox(height: 4),
              Text('Your kitchen, intelligently managed', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
            ]),
          ),
          const SizedBox(height: 12),
          _drawerItem(context, icon: Icons.space_dashboard_rounded, label: 'Dashboard', index: 0),
          _drawerItem(context, icon: Icons.casino_rounded, label: 'Meal Selector', index: 3),
          _drawerItem(context, icon: Icons.history_rounded, label: 'Meal History', index: 4),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: scheme.primary.withOpacity(.3)), boxShadow: [BoxShadow(color: scheme.primary.withOpacity(.12), blurRadius: 18)]),
              child: SwitchListTile(
                secondary: Icon(widget.dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded, color: scheme.primary),
                title: const Text('Neon dark theme', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(widget.dark ? 'Midnight mode enabled' : 'Light mode enabled', style: const TextStyle(fontSize: 11)),
                value: widget.dark,
                onChanged: (v) { Navigator.pop(context); widget.onThemeChanged(v); },
              ),
            ),
          ),
          ListTile(leading: const Icon(Icons.tune_rounded), title: const Text('Tools & Backup'), trailing: const Icon(Icons.chevron_right_rounded), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => ToolsScreen(onThemeChanged: widget.onThemeChanged, dark: widget.dark))); }),
          Padding(padding: const EdgeInsets.only(bottom: 18, top: 6), child: Text('MEAL STORAGE  •  VERSION 1.0', style: TextStyle(fontSize: 10, letterSpacing: 1, color: Theme.of(context).hintColor))),
        ]),
      ),
    );
  }

  Widget _drawerItem(BuildContext context, {required IconData icon, required String label, required int index}) {
    final selected = page == index;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        selected: selected,
        selectedTileColor: scheme.primary.withOpacity(.13),
        leading: Icon(icon, color: selected ? scheme.primary : null),
        title: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
        trailing: selected ? Icon(Icons.circle, size: 8, color: scheme.primary) : null,
        onTap: () { Navigator.pop(context); _go(index); },
      ),
    );
  }

  Widget _bottomBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: scheme.primary.withOpacity(.18))),
        boxShadow: [BoxShadow(color: scheme.primary.withOpacity(.10), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: Row(children: [
        _bottomItem(context, icon: Icons.home_rounded, label: 'Home', index: 0),
        const SizedBox(width: 8),
        _bottomItem(context, icon: Icons.restaurant_rounded, label: 'Today', index: 2),
        const SizedBox(width: 8),
        _bottomItem(context, icon: Icons.inventory_2_rounded, label: 'Stocks', index: 1),
      ]),
    );
  }

  Widget _bottomItem(BuildContext context, {required IconData icon, required String label, required int index}) {
    final active = page == index;
    final scheme = Theme.of(context).colorScheme;
    return Expanded(child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _go(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: active ? scheme.primary.withOpacity(.13) : Colors.transparent, borderRadius: BorderRadius.circular(16), border: Border.all(color: active ? scheme.primary.withOpacity(.45) : Colors.transparent), boxShadow: active ? [BoxShadow(color: scheme.primary.withOpacity(.14), blurRadius: 14)] : []),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 19, color: active ? scheme.primary : null), const SizedBox(width: 7), Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w800 : FontWeight.w600, color: active ? scheme.primary : null))) ]),
      ),
    ));
  }
}
