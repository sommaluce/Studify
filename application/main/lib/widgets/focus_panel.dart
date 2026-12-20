import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class FocusPanel extends StatefulWidget {
  const FocusPanel({super.key});
  @override
  State<FocusPanel> createState() => _FocusPanelState();
}

class _FocusPanelState extends State<FocusPanel> {
  int minutes = 25, remaining = 1500;
  DateTime? end;
  Timer? timer;
  bool get running => end != null;

  void reset(int value) {
    timer?.cancel();
    setState(() {
      minutes = value;
      remaining = minutes * 60;
      end = null;
    });
  }

  void tick() {
    final seconds = ((end!.difference(DateTime.now()).inMilliseconds) / 1000)
        .ceil();
    if (seconds <= 0) {
      timer?.cancel();
      setState(() {
        remaining = 0;
        end = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Focus session complete. Time for a break.'),
        ),
      );
    } else if (seconds != remaining) {
      setState(() => remaining = seconds);
    }
  }

  void toggle() {
    if (running) {
      timer?.cancel();
      tick();
      setState(() => end = null);
      return;
    }
    setState(() {
      if (remaining == 0) remaining = minutes * 60;
      end = DateTime.now().add(Duration(seconds: remaining));
      timer = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final panel = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xff141414)
        : Colors.black;
    final fresh = !running && remaining == minutes * 60;
    final time =
        '${(remaining ~/ 60).toString().padLeft(2, "0")}:${(remaining % 60).toString().padLeft(2, "0")}';
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: panel,
        child: CustomPaint(
          painter: _Dial(remaining / (60 * minutes)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.graphic_eq_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'FOCUS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (fresh)
                      PopupMenuButton<int>(
                        tooltip: 'Session length',
                        onSelected: reset,
                        itemBuilder: (_) => [
                          for (final m in [15, 25, 45, 60])
                            PopupMenuItem(value: m, child: Text('$m minutes')),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Text(
                                '$minutes min',
                                style: const TextStyle(color: Colors.white),
                              ),
                              const Icon(
                                Icons.expand_more,
                                color: Colors.white,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      IconButton(
                        tooltip: 'Reset timer',
                        onPressed: () => reset(minutes),
                        icon: const Icon(
                          Icons.restart_alt,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 52,
                    height: 1.2,
                    letterSpacing: -2,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: toggle,
                  icon: Icon(
                    running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    running
                        ? 'Pause'
                        : fresh
                        ? 'Start focus'
                        : remaining == 0
                        ? 'Start again'
                        : 'Resume',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dial extends CustomPainter {
  const _Dial(this.fraction);
  final double fraction;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width - 32, size.height * .78);
    final radius = math.min(size.width * .32, 126.0);
    final pen = Paint()..strokeCap = StrokeCap.round;
    for (int i = 0; i < 96; i++) {
      pen
        ..color = i < 96 * fraction
            ? const Color(0xffaaaaaa)
            : const Color(0xff414141)
        ..strokeWidth = i % 8 == 0 ? 3 : 1.3;
      canvas.drawLine(
        Offset(radius * .7, 0),
        Offset(radius * (i % 8 == 0 ? 1 : .89), 0),
        pen,
      );
      canvas.rotate(math.pi / 48);
    }
    pen
      ..style = PaintingStyle.stroke
      ..color = const Color(0xff777777)
      ..strokeWidth = 1;
    for (int i = 1; i < 6; i++) {
      canvas.drawCircle(Offset.zero, radius * i * .11, pen);
    }
    final a = math.pi * 2 * (1 - fraction) - math.pi * .65;
    canvas.drawCircle(
      Offset(math.cos(a), math.sin(a)) * radius * .61,
      5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_Dial old) => old.fraction != fraction;
}
