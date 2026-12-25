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
