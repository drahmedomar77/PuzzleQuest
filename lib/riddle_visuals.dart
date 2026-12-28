import 'package:flutter/material.dart';

import 'brain_riddles.dart';

/// رسوم توضيحية للألغاز، مبنية بعناصر Flutter (بدون صور خارجية ولا تغيير للخط).
class RiddleVisualView extends StatelessWidget {
  final RiddleVisual kind;

  const RiddleVisualView({super.key, required this.kind});

  @override
  Widget build(BuildContext context) {
    final Widget? child = switch (kind) {
      RiddleVisual.none => null,
      RiddleVisual.boxes => const _BoxesVisual(),
      RiddleVisual.fruits => const _FruitsVisual(),
      RiddleVisual.liars => const _LiarsVisual(),
      RiddleVisual.river => const _RiverVisual(),
      RiddleVisual.balls => const _BallsVisual(),
      RiddleVisual.jugs => const _JugsVisual(),
      RiddleVisual.switches => const _SwitchesVisual(),
      RiddleVisual.guards => const _GuardsVisual(),
      RiddleVisual.coins => const _CoinsVisual(),
      RiddleVisual.ropes => const _RopesVisual(),
      RiddleVisual.hats => const _HatsVisual(),
      RiddleVisual.cups => const _CupsVisual(),
    };
    if (child == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: const Color(0xFF3949AB).withValues(alpha: 0.22),
        border: Border.all(color: Colors.white24),
      ),
      child: child,
    );
  }
}

// ---------- الصناديق ذات الملصقات الخاطئة ----------
class _BoxesVisual extends StatelessWidget {
  const _BoxesVisual();

  Widget _box(String label, Color tag) {
    return Expanded(
      child: Column(
        children: [
          const Text('📦', style: TextStyle(fontSize: 54)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: tag,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white54),
            ),
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _box('تفاح 🍎', const Color(0xFFFFCDD2)),
            _box('برتقال 🍊', const Color(0xFFFFE0B2)),
            _box('مختلط 🍎🍊', const Color(0xFFC8E6C9)),
          ],
        ),
        const SizedBox(height: 10),
        const Text('كل الملصقات خاطئة ❌',
            style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
      ],
    );
  }
}

// ---------- معادلة الفواكه ----------
class _FruitsVisual extends StatelessWidget {
  const _FruitsVisual();

  Widget _row(String text) {
    // اتجاه ثابت من اليسار لليمين حتى لا ينعكس ترتيب المعادلة في الواجهة العربية
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row('🍎 + 🍎 + 🍎 = 15'),
        _row('🍎 + 🍇 = 9'),
        _row('🍎 + 🍇 + 🍇 = ❓'),
      ],
    );
  }
}

// ---------- الصادق والكاذب ----------
class _LiarsVisual extends StatelessWidget {
  const _LiarsVisual();

  Widget _person(String emoji, String name, String says) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('«$says»',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
          ),
          const Icon(Icons.arrow_drop_down, color: Colors.white, size: 26),
          Text(emoji, style: const TextStyle(fontSize: 44)),
          Text(name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _person('🧔', 'أحمد', 'خالد يكذب'),
        const SizedBox(width: 6),
        _person('👨', 'خالد', 'سعيد يكذب'),
        const SizedBox(width: 6),
        _person('👱', 'سعيد', 'أحمد وخالد كلاهما يكذب'),
      ],
    );
  }
}

// ---------- عبور النهر ----------
class _RiverVisual extends StatelessWidget {
  const _RiverVisual();

  Widget _panel(String title, String body, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(body,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 30, height: 1.3)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _panel('الضفة الأولى', '🧑‍🌾\n🐺 🐐 🥬', const Color(0xFF558B2F)),
          const SizedBox(width: 6),
          _panel('النهر', '🌊\n⛵\n🌊', const Color(0xFF0288D1)),
          const SizedBox(width: 6),
          _panel('الضفة الأخرى', '🏞️\n؟', const Color(0xFF558B2F)),
        ],
      ),
    );
  }
}

// ---------- الكرة الأثقل ----------
class _BallsVisual extends StatelessWidget {
  const _BallsVisual();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('⚖️', style: TextStyle(fontSize: 56)),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 1; i <= 8; i++)
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                      colors: [Color(0xFFFFE082), Color(0xFFFFA000)]),
                  border: Border.all(color: Colors.white54),
                ),
                child: Text('$i',
                    style: const TextStyle(
                        color: Colors.black87, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const Text('8 كرات متطابقة، واحدة منها أثقل',
            style: TextStyle(color: Colors.white70)),
      ],
    );
  }
}

// ---------- إبريقا الماء ----------
class _JugsVisual extends StatelessWidget {
  const _JugsVisual();

  Widget _jug(int liters) {
    const unit = 28.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 74,
          height: unit * liters,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            border: Border.all(color: Colors.lightBlueAccent, width: 3),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Column(
            children: [
              for (var i = 0; i < liters; i++)
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: i == 0
                          ? null
                          : const Border(
                              top: BorderSide(color: Colors.white24)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text('$liters لترات',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _jug(3),
        const SizedBox(width: 36),
        _jug(5),
      ],
    );
  }
}

// ---------- المفاتيح الثلاثة ----------
class _SwitchesVisual extends StatelessWidget {
  const _SwitchesVisual();

  Widget _switch(int n) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 66,
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.black38,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white54),
          ),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('مفتاح $n',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _switch(1),
            const SizedBox(width: 10),
            _switch(2),
            const SizedBox(width: 10),
            _switch(3),
          ],
        ),
        Column(
          children: [
            const Text('🚪', style: TextStyle(fontSize: 46)),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white38),
              ),
              child: const Text('💡 ؟',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            ),
            const Text('غرفة مغلقة', style: TextStyle(fontSize: 12)),
          ],
        ),
      ],
    );
  }
}

// ---------- الحارسان ----------
class _GuardsVisual extends StatelessWidget {
  const _GuardsVisual();

  Widget _door(String title) {
    return Expanded(
      child: Column(
        children: [
          const Text('🚪', style: TextStyle(fontSize: 52)),
          const Text('💂', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 2),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _door('باب (أ)'),
            _door('باب (ب)'),
          ],
        ),
        const SizedBox(height: 8),
        const Text('أحدهما للحرية والآخر للهلاك • حارس صادق وحارس كاذب',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }
}

// ---------- 9 عملات ----------
class _CoinsVisual extends StatelessWidget {
  const _CoinsVisual();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 1; i <= 9; i++)
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                      colors: [Color(0xFFFFF59D), Color(0xFFFBC02D)]),
                  border: Border.all(color: Colors.white54),
                ),
                child: Text('$i',
                    style: const TextStyle(
                        color: Colors.black87, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const Text('⚖️ ميزان بكفتين • وزنتان فقط',
            style: TextStyle(color: Colors.white70)),
      ],
    );
  }
}

// ---------- الحبلان ----------
class _RopesVisual extends StatelessWidget {
  const _RopesVisual();

  Widget _rope(String label) {
    // أجزاء بسماكات مختلفة للدلالة على أن الاحتراق غير منتظم
    const widths = [34.0, 18.0, 42.0, 22.0, 30.0, 16.0, 38.0];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🔥', style: TextStyle(fontSize: 20)),
                for (var i = 0; i < widths.length; i++)
                  Container(
                    width: widths[i],
                    height: 6 + (i % 3) * 3.0,
                    color: const Color(0xFFBCAAA4),
                  ),
                const Text('🔥', style: TextStyle(fontSize: 20)),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _rope('حبل ١ • يحترق في ساعة'),
        _rope('حبل ٢ • يحترق في ساعة'),
        const Text('سرعة الاحتراق غير منتظمة',
            style: TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }
}

// ---------- القبعات ----------
class _HatsVisual extends StatelessWidget {
  const _HatsVisual();

  Widget _prisoner(String name, String sees) {
    return Expanded(
      child: Column(
        children: [
          const Text('🧍', style: TextStyle(fontSize: 42)),
          Text(name,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          Text(sees,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('⚪ ⚪ ⚪ ⚫ ⚫',
            style: TextStyle(fontSize: 26, letterSpacing: 2)),
        const Text('القبعات الخمس: 3 بيضاء و2 سوداء',
            style: TextStyle(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _prisoner('الأخير', 'يرى قبعتين'),
            _prisoner('الأوسط', 'يرى قبعة واحدة'),
            _prisoner('الأول', 'لا يرى شيئاً'),
          ],
        ),
      ],
    );
  }
}

// ---------- الكؤوس ----------
class _CupsVisual extends StatelessWidget {
  const _CupsVisual();

  Widget _cup(int n) {
    return Expanded(
      child: Column(
        children: [
          SizedBox(
            width: 70,
            height: 74,
            child: CustomPaint(painter: _InvertedCupPainter()),
          ),
          const SizedBox(height: 4),
          Text('كأس $n',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(children: [_cup(1), _cup(2), _cup(3)]),
        const SizedBox(height: 6),
        const Text('🔴 الكرة تحت أحد الكؤوس',
            style: TextStyle(color: Colors.white70, fontSize: 14)),
      ],
    );
  }
}

/// كأس مقلوب: القاعدة الضيقة للأعلى والفوهة الواسعة للأسفل.
class _InvertedCupPainter extends CustomPainter {
  const _InvertedCupPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = Path()
      ..moveTo(w * 0.18, h * 0.06)
      ..lineTo(w * 0.82, h * 0.06)
      ..lineTo(w * 0.96, h * 0.92)
      ..lineTo(w * 0.04, h * 0.92)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFB7D8F5), Color(0xFF6FA8DC)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white70,
    );
    // لمعة زجاج
    canvas.drawLine(
      Offset(w * 0.30, h * 0.22),
      Offset(w * 0.24, h * 0.72),
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = Colors.white54,
    );
    // خط الطاولة
    canvas.drawLine(
      Offset(0, h * 0.96),
      Offset(w, h * 0.96),
      Paint()
        ..strokeWidth = 3
        ..color = Colors.white24,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
