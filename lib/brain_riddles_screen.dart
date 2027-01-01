import 'package:flutter/material.dart';

import 'ads.dart';
import 'brain_riddles.dart';
import 'riddle_visuals.dart';
import 'sfx.dart';
import 'store.dart';
import 'widgets.dart';

/// لمعات تُمنح عند حل لغز بنفسك لأول مرة
const int kRiddleReward = 5;

/// قائمة ألغاز العقول
class BrainRiddlesScreen extends StatelessWidget {
  const BrainRiddlesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'ألغاز العقول 🧩',
      body: ValueListenableBuilder<int>(
        valueListenable: Store.tick,
        builder: (context, _, __) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'ألغاز منطقية بلا مؤقّت، خذ وقتك في التفكير. '
                'وإن أردت الحل الكامل يمكنك مشاهدة إعلان اختياري.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < brainRiddles.length; i++)
                _RiddleTile(index: i, riddle: brainRiddles[i]),
            ],
          );
        },
      ),
    );
  }
}

class _RiddleTile extends StatelessWidget {
  final int index;
  final Riddle riddle;

  const _RiddleTile({required this.index, required this.riddle});

  @override
  Widget build(BuildContext context) {
    final done = Store.riddleDone(riddle.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => RiddleScreen(riddle: riddle, number: index + 1))),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withValues(alpha: 0.08),
            border: Border.all(
                color: done
                    ? Colors.greenAccent.withValues(alpha: 0.6)
                    : Colors.white24),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: done ? Colors.green : const Color(0xFF3949AB),
                child: done
                    ? const Icon(Icons.check, color: Colors.white)
                    : Text('${index + 1}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(riddle.title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const Icon(Icons.chevron_left),
            ],
          ),
        ),
      ),
    );
  }
}

/// شاشة لغز واحد: يجيب اللاعب بنفسه مجاناً، أو يشاهد إعلاناً اختيارياً ليظهر الحل.
class RiddleScreen extends StatefulWidget {
  final Riddle riddle;
  final int number;

  const RiddleScreen({super.key, required this.riddle, required this.number});

  @override
  State<RiddleScreen> createState() => _RiddleScreenState();
}

class _RiddleScreenState extends State<RiddleScreen> {
  final Set<int> _wrong = {};
  bool _solved = false; // أجاب بنفسه إجابة صحيحة
  bool _revealed = false; // ظهر الحل الكامل

  @override
  void initState() {
    super.initState();
    _revealed = Store.riddleDone(widget.riddle.id);
  }

  void _pick(int i) {
    if (_revealed) return;
    if (i == widget.riddle.answer) {
      Sfx.correct();
      // مكافأة لمعات عند أول حل بنفسه فقط
      final first = !Store.riddleDone(widget.riddle.id);
      Store.markRiddle(widget.riddle.id);
      if (first) Store.addCoins(kRiddleReward);
      setState(() {
        _solved = true;
        _revealed = true;
      });
      if (first) showSnack(context, 'أحسنت! +$kRiddleReward لمعات ✨');
    } else {
      Sfx.wrong();
      setState(() => _wrong.add(i));
      showSnack(context, 'ليست هذه الإجابة، فكّر مرة أخرى 🤔');
    }
  }

  void _reveal() {
    Ads.showRewarded(
      onReward: () {
        Store.markRiddle(widget.riddle.id);
        if (mounted) setState(() => _revealed = true);
      },
      onUnavailable: () {
        // لا نحرم اللاعب إن تعذّر تحميل الإعلان
        Store.markRiddle(widget.riddle.id);
        if (!mounted) return;
        setState(() => _revealed = true);
        showSnack(context, 'لا يوجد إعلان متاح الآن، هذا الحل مجاناً 🎁');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.riddle;
    return AppScaffold(
      title: 'لغز ${widget.number}',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(r.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: kGold)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.white.withValues(alpha: 0.08),
            ),
            child: Text(r.text,
                style: const TextStyle(fontSize: 18, height: 1.6)),
          ),
          RiddleVisualView(kind: r.visual),
          if (r.chips.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final c in r.chips)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: const Color(0xFF3949AB).withValues(alpha: 0.35),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(c,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          for (var i = 0; i < r.options.length; i++) _option(i),
          const SizedBox(height: 12),
          if (!_revealed)
            OutlinedButton.icon(
              onPressed: _reveal,
              icon: const Icon(Icons.ondemand_video),
              label: const Text('اعرض الحل (بمشاهدة إعلان)'),
            ),
          if (_revealed) _solution(r),
        ],
      ),
    );
  }

  Widget _option(int i) {
    final r = widget.riddle;
    final isAnswer = i == r.answer;
    Color? bg;
    if (_revealed && isAnswer) {
      bg = Colors.green.withValues(alpha: 0.55);
    } else if (_wrong.contains(i)) {
      bg = Colors.red.withValues(alpha: 0.35);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FilledButton.tonal(
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        onPressed: (_revealed || _wrong.contains(i)) ? null : () => _pick(i),
        child: Text(r.options[i],
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  Widget _solution(Riddle r) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.green.withValues(alpha: 0.18),
        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_solved ? 'أحسنت! إجابتك صحيحة 🎉' : 'الحل 💡',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('الإجابة: ${r.options[r.answer]}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(r.explanation, style: const TextStyle(fontSize: 16, height: 1.6)),
        ],
      ),
    );
  }
}
