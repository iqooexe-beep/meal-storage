
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/database.dart';

class SelectorScreen extends StatefulWidget {
  const SelectorScreen({super.key});

  @override
  State<SelectorScreen> createState() => _SelectorScreenState();
}

class _SelectorScreenState extends State<SelectorScreen>
    with SingleTickerProviderStateMixin {
  static const _key = 'manual_selector_options_v1';

  final _random = math.Random();

  late final AnimationController _controller;

  Animation<double>? _animation;

  List<String> options = [];
  double wheelAngle = 0;
  bool spinning = false;
  String? result;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );

    _controller.addListener(() {
      if (mounted) {
        setState(() {
          wheelAngle = _animation?.value ?? wheelAngle;
        });
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          spinning = false;
        });
      }
    });

    loadOptions();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> loadOptions() async {
    final saved = await AppDatabase.instance.getSetting(_key);

    List<String> loaded = [];
    var hasSavedOptions = false;

    if (saved != null) {
      try {
        loaded = (jsonDecode(saved) as List)
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

        hasSavedOptions = true;
      } catch (_) {
        loaded = [];
      }
    }

    if (!hasSavedOptions) {
      final stock = await AppDatabase.instance.inventory();
      loaded = stock.map((e) => e['name'] as String).toSet().toList();
    }

    if (mounted) {
      setState(() {
        options = loaded;
      });
    }
  }

  Future<void> _saveOptions() {
    return AppDatabase.instance.setSetting(
      _key,
      jsonEncode(options),
    );
  }

  Future<void> addOption() async {
    final c = TextEditingController();

    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add wheel option'),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Option name',
            hintText: 'e.g. Fried rice',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    c.dispose();

    if (value != null &&
        value.isNotEmpty &&
        !options.any((e) => e.toLowerCase() == value.toLowerCase())) {
      setState(() {
        options.add(value);
        result = null;
      });

      await _saveOptions();
    }
  }

  Future<void> removeOption(String value) async {
    setState(() {
      options.remove(value);

      if (result == value) {
        result = null;
      }
    });

    await _saveOptions();
  }

  void spin() {
    if (spinning || options.isEmpty) return;

    final chosen = _random.nextInt(options.length);
    final slice = 2 * math.pi / options.length;

    // Rotate the selected segment under the fixed pointer.
    final target =
        (math.pi * 2 * (5 + _random.nextInt(4))) -
        (chosen + .5) * slice;

    final begin = wheelAngle;

    _animation = Tween<double>(
      begin: begin,
      end: begin + target,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    setState(() {
      spinning = true;
      result = options[chosen];
    });

    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                scheme.primary.withOpacity(.20),
                scheme.secondary.withOpacity(.08),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: scheme.primary.withOpacity(.34),
            ),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withOpacity(.13),
                blurRadius: 19,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DECIDE WHAT TO EAT',
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Let the wheel decide.',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add your own options, spin the wheel and get a random meal idea.',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        if (options.isEmpty)
          Container(
            height: 260,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Text(
              'Add at least one option to start.',
            ),
          )
        else
          SizedBox(
            height: 310,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: 16,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) {
                      return Transform.rotate(
                        angle: wheelAngle,
                        child: CustomPaint(
                          size: const Size(278, 278),
                          painter: _WheelPainter(
                            options: options,
                            dark: Theme.of(context).brightness ==
                                Brightness.dark,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Positioned(
                  top: 0,
                  child: Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 48,
                    color: Color(0xFFFFB74D),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: SizedBox(
                    width: 190,
                    child: FilledButton.icon(
                      onPressed: spinning ? null : spin,
                      icon: Icon(
                        spinning
                            ? Icons.hourglass_top_rounded
                            : Icons.casino_rounded,
                      ),
                      label: Text(
                        spinning ? 'Spinning...' : 'SPIN THE WHEEL',
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        if (result != null)
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF42E6A4).withOpacity(.65),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF42E6A4).withOpacity(.17),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'THE WHEEL PICKED',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF42C98F),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  result!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Wheel options (${options.length})',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            TextButton.icon(
              onPressed: addOption,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add option'),
            ),
          ],
        ),

        const SizedBox(height: 6),

        if (options.isEmpty)
          const Text('Your options will appear here.')
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options
                .map(
                  (e) => InputChip(
                    label: Text(e),
                    onDeleted: spinning ? null : () => removeOption(e),
                  ),
                )
                .toList(),
          ),

        const SizedBox(height: 12),

        Text(
          'Options are saved on this phone. Removing an option only changes the wheel list; it does not change your stock.',
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).hintColor,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _WheelPainter extends CustomPainter {
  _WheelPainter({
    required this.options,
    required this.dark,
  });

  final List<String> options;
  final bool dark;

  static const colors = [
    Color(0xFF087E9B),
    Color(0xFF6556C8),
    Color(0xFF138B72),
    Color(0xFFB45D38),
    Color(0xFF315DAD),
    Color(0xFF9A477C),
    Color(0xFF687F31),
    Color(0xFFAA7A27),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (options.isEmpty) return;

    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius = size.width / 2 - 5;
    final slice = 2 * math.pi / options.length;
    final rect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    for (var i = 0; i < options.length; i++) {
      final start = -math.pi / 2 + i * slice;

      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        rect,
        start,
        slice,
        true,
        paint,
      );

      final border = Paint()
        ..color = Colors.white.withOpacity(.78)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawArc(
        rect,
        start,
        slice,
        true,
        border,
      );

      final angle = start + slice / 2;

      final textPainter = TextPainter(
        text: TextSpan(
          text: options[i].length > 13
              ? '${options[i].substring(0, 12)}…'
              : options[i],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      );

      textPainter.layout(maxWidth: radius * .53);

      canvas.save();

      canvas.translate(
        center.dx + math.cos(angle) * radius * .62,
        center.dy + math.sin(angle) * radius * .62,
      );

      canvas.rotate(angle + math.pi / 2);

      textPainter.paint(
        canvas,
        Offset(
          -textPainter.width / 2,
          -textPainter.height / 2,
        ),
      );

      canvas.restore();
    }

    canvas.drawCircle(
      center,
      23,
      Paint()
        ..color = dark
            ? const Color(0xFF101923)
            : Colors.white,
    );

    canvas.drawCircle(
      center,
      23,
      Paint()
        ..color = const Color(0xFF72E8FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    canvas.drawCircle(
      center,
      7,
      Paint()..color = const Color(0xFF72E8FF),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF72E8FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) {
    return oldDelegate.options != options ||
        oldDelegate.dark != dark;
  }
}
