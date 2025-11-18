import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(const Persona5ChatApp());

class Persona5ChatApp extends StatelessWidget {
  const Persona5ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFD00000),
      brightness: Brightness.dark,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Persona 5 Chat (Flutter)',
      theme: ThemeData(
        colorScheme: scheme,
        textTheme: GoogleFonts.rubikTextTheme(ThemeData.dark().textTheme),
        useMaterial3: true,
      ),
      home: const PersonaChatScreen(),
    );
  }
}

class PersonaChatScreen extends StatefulWidget {
  const PersonaChatScreen({super.key});
  @override
  State<PersonaChatScreen> createState() => _PersonaChatScreenState();
}

class _PersonaChatScreenState extends State<PersonaChatScreen> {
  final _scrollController = ScrollController();
  final bool _showConnectors = true;
  final List<GlobalKey> _bubbleKeys = [];

  final messages = const [
    PersonaMessage(
      avatarUrl: 'https://i.pravatar.cc/80?img=12',
      text: "We should head to the Palace today?",
      isNew: true,
    ),
    PersonaMessage(
      avatarUrl: 'https://i.pravatar.cc/80?img=5',
      text: "Oh, for real? Hey, let’s go, man…",
    ),
    PersonaMessage(
      avatarUrl: 'https://i.pravatar.cc/80?img=12',
      text:
          "It’s been rough lately but I feel like I’m getting back. Let’s level up soon.",
    ),
    PersonaMessage(
      avatarUrl: 'https://i.pravatar.cc/80?img=9',
      text: "We’re gonna run into tough Shadows. We should train, too.",
    ),
    PersonaMessage(
      avatarUrl: 'https://i.pravatar.cc/80?img=12',
      text: "Sounds good to me.",
    ),
    PersonaMessage(
      avatarUrl: 'https://i.pravatar.cc/80?img=11',
      text: "What time?",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bubbleKeys.addAll(List.generate(messages.length, (_) => GlobalKey()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE10600), // Persona red
      body: SafeArea(
        child: Stack(
          children: [
            const _EdgeShards(),                   // decorative torn-paper shards
            const Positioned(top: 8, left: 12, child: _ImBanner()),
            Positioned.fill(
              top: 86,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      if (_showConnectors)
                        _ConnectorLayer(
                          listLength: messages.length,
                          bubbleKeys: _bubbleKeys,
                        ),
                      ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        itemBuilder: (context, i) {
                          return PersonaMessageRow(
                            key: _bubbleKeys[i],
                            message: messages[i],
                            maxWidth:
                                math.min(constraints.maxWidth * 0.78, 560),
                            tilt: (i.isEven ? -6 : -3) * math.pi / 180,
                          );
                        },
                        separatorBuilder: (_, __) => const SizedBox(height: 18),
                        itemCount: messages.length,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ========= model ========= */
class PersonaMessage {
  final String avatarUrl;
  final String text;
  final bool isNew;
  const PersonaMessage({
    required this.avatarUrl,
    required this.text,
    this.isNew = false,
  });
}

/* ========= header banner (IM) ========= */
class _ImBanner extends StatelessWidget {
  const _ImBanner();
  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -6 * math.pi / 180,
      child: CustomPaint(
        painter: _BannerPainter(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Text(
            'IM',
            style: GoogleFonts.bangers(
              textStyle: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.5,
                height: 1.0,
                shadows: [
                  Shadow(
                      blurRadius: 0,
                      color: Colors.black,
                      offset: Offset(3, 3)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BannerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final base = Path()
      ..moveTo(0, size.height * 0.25)
      ..lineTo(size.width * 0.9, 0)
      ..lineTo(size.width, size.height * 0.75)
      ..lineTo(size.width * 0.1, size.height)
      ..close();
    canvas.drawPath(base, Paint()..color = Colors.black);
    canvas.drawPath(
      base,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(_) => false; // => false means the painter does not need to be repainted.
}

/* ========= edge shards ========= */
class _EdgeShards extends StatelessWidget {
  const _EdgeShards();
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _EdgeShardsPainter(), size: Size.infinite),
    );
  }
}

class _EdgeShardsPainter extends CustomPainter {
  final black = Paint()..color = Colors.black;
  final white = Paint()..color = Colors.white;

  @override
  void paint(Canvas canvas, Size size) {
    Path shard(double x, double y, double w, double h) => Path()
      ..moveTo(x, y + h * 0.2)
      ..lineTo(x + w * 0.7, y)
      ..lineTo(x + w, y + h * 0.8)
      ..lineTo(x + w * 0.15, y + h)
      ..close();

    canvas.drawPath(shard(0, size.height * 0.08, 140, 70), black);
    canvas.drawPath(shard(size.width - 160, size.height * 0.18, 180, 80), white);
    canvas.drawPath(shard(12, size.height - 120, 120, 90), white);
    canvas.drawPath(shard(size.width - 130, size.height - 100, 140, 100), black);
  }

  @override
  bool shouldRepaint(_) => false;
}

/* ========= row ========= */
class PersonaMessageRow extends StatefulWidget {
  final PersonaMessage message;
  final double maxWidth;
  final double tilt;
  const PersonaMessageRow({
    super.key,
    required this.message,
    required this.maxWidth,
    this.tilt = 0,
  });

  @override
  State<PersonaMessageRow> createState() => _PersonaMessageRowState();
}

class _PersonaMessageRowState extends State<PersonaMessageRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
        ..repeat(reverse: true);
  late final Animation<double> _bounce =
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(color: Colors.black, offset: Offset(2, 2), blurRadius: 0),
          ],
        ),
        child: Image.network(
          widget.message.avatarUrl, width: 48, height: 48, fit: BoxFit.cover),
      ),
    );

    final bubble = Transform.rotate(
      angle: widget.tilt,
      child: CustomPaint(
        painter: PersonaBubblePainter(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
          child: Text(
            widget.message.text,
            style: GoogleFonts.rubik(
              textStyle: const TextStyle(
                fontSize: 16,
                height: 1.3,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );

    final bubbleConstrained =
        ConstrainedBox(constraints: BoxConstraints(maxWidth: widget.maxWidth), child: bubble);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        avatar,
        const SizedBox(width: 12),
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              bubbleConstrained,
              if (widget.message.isNew)
                Positioned(
                  top: -18,
                  left: -10,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.9, end: 1.05).animate(_bounce),
                    child: Transform.rotate(
                      angle: -10 * math.pi / 180,
                      child: _NewBadge(),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}

/* ========= NEW badge ========= */
class _NewBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _NewBadgePainter(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          'NEW',
          style: GoogleFonts.bangers(
            textStyle: const TextStyle(
              fontSize: 18,
              height: 1.0,
              color: Colors.white,
              letterSpacing: 1.5,
              shadows: [Shadow(color: Colors.black, offset: Offset(2, 2), blurRadius: 0)],
            ),
          ),
        ),
      ),
    );
  }
}

class _NewBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(0, size.height * 0.2)
      ..lineTo(size.width * 0.85, 0)
      ..lineTo(size.width, size.height * 0.9)
      ..lineTo(size.width * 0.1, size.height)
      ..close();
    canvas.drawPath(p, Paint()..color = Colors.black);
    canvas.drawPath(
      p,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

/* ========= bubble painter ========= */
class PersonaBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeJoin = StrokeJoin.miter;

    final fill = Paint()..color = Colors.white;

    // Parallelogram body
    final dx = size.height * 0.15;
    final body = Path()
      ..moveTo(0 + dx, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - dx, size.height)
      ..lineTo(0, size.height)
      ..close();

    // Tail
    const tailW = 26.0, tailH = 16.0;
    final tail = Path()
      ..moveTo(size.width * 0.35, size.height)
      ..lineTo(size.width * 0.35 + tailW, size.height + tailH)
      ..lineTo(size.width * 0.35 + tailW * 0.2, size.height)
      ..close();

    canvas.drawPath(body, fill);
    canvas.drawPath(tail, fill);
    canvas.drawPath(body, outline);
    canvas.drawPath(tail, outline);
  }

  @override
  bool shouldRepaint(_) => false;
}

/* ========= connector layer (optional) ========= */
class _ConnectorLayer extends StatefulWidget {
  final List<GlobalKey> bubbleKeys;
  final int listLength;
  const _ConnectorLayer({required this.bubbleKeys, required this.listLength});

  @override
  State<_ConnectorLayer> createState() => _ConnectorLayerState();
}

class _ConnectorLayerState extends State<_ConnectorLayer> {
  final _positions = <Offset>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didUpdateWidget(covariant _ConnectorLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    _positions.clear();
    for (final key in widget.bubbleKeys) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      final topLeft = box?.localToGlobal(Offset.zero);
      if (box != null && topLeft != null) {
        final center =
            topLeft + Offset(box.size.width * 0.35, box.size.height + 6);
        final stackBox = context.findRenderObject() as RenderBox?;
        final local = stackBox?.globalToLocal(center) ?? Offset.zero;
        _positions.add(local);
      } else {
        _positions.add(Offset.zero);
      }
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _ConnectorPainter(points: _positions),
        size: Size.infinite,
      ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  final List<Offset> points;
  _ConnectorPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.square;

    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i], b = points[i + 1];
      if (a == Offset.zero || b == Offset.zero) continue;
      final midX = (a.dx + b.dx) / 2;
      final mid = Offset(midX, (a.dy + b.dy) / 2);
      final p = Path()
        ..moveTo(a.dx - 6, a.dy)
        ..lineTo(mid.dx + 10, mid.dy - 8)
        ..lineTo(b.dx - 6, b.dy);
      canvas.drawPath(p, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConnectorPainter old) {
    if (old.points.length != points.length) return true;
    for (int i = 0; i < points.length; i++) {
      if (old.points[i] != points[i]) return true;
    }
    return false;
  }
}