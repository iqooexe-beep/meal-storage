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
  int index = 0;
  late final pages = [
    DashboardScreen(onThemeChanged: widget.onThemeChanged, dark: widget.dark),
    const InventoryScreen(), const TodayScreen(), const SelectorScreen(),
    const TrackScreen(),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Meal Storage',style:TextStyle(fontWeight:FontWeight.bold)),
      actions:[IconButton(tooltip:'More tools',icon:const Icon(Icons.more_horiz),
        onPressed:()=>Navigator.push(context,MaterialPageRoute(
          builder:(_)=>ToolsScreen(onThemeChanged:widget.onThemeChanged,dark:widget.dark))))]),
    body: IndexedStack(index:index,children:pages),
    bottomNavigationBar: NavigationBar(selectedIndex:index,
      onDestinationSelected:(v)=>setState(()=>index=v),
      destinations:const [
        NavigationDestination(icon:Icon(Icons.home_outlined),label:'Home'),
        NavigationDestination(icon:Icon(Icons.inventory_2_outlined),label:'Stock'),
        NavigationDestination(icon:Icon(Icons.restaurant_outlined),label:'Today'),
        NavigationDestination(icon:Icon(Icons.casino_outlined),label:'Selector'),
        NavigationDestination(icon:Icon(Icons.history_outlined),label:'Track'),
      ]),
  );
}
