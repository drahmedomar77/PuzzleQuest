"""يولّد lib/visual_questions.dart: 15 سؤالاً بصرياً لكل مستوى، كل إجابة محققة بالحساب.
الاستعمال: python3 gen_visual.py <مسار lib/visual_questions.dart>
"""
import itertools
import random
import sys

rnd = random.Random(20261124)
FRUITS = ['🍎', '🍌', '🍇', '🍒', '🍓', '🍊', '🍉', '🍍', '🥝', '🍋']


# ---------------- معادلات الرموز ----------------
def ev(terms, op, env):
    vals = [env[t] for t in terms]
    if op == '+':
        return sum(vals)
    p = 1
    for v in vals:
        p *= v
    return p


def make_equation(rows, target, vals):
    """rows: [(terms, op)]، target: (terms, op)، vals: قيم حقيقية للمتغيرات.
    يتحقق من أن الحل وحيد في المدى 1..20 ثم يبني السؤال."""
    names = sorted(vals)
    consts = [ev(t, o, vals) for t, o in rows]
    sols = []
    for combo in itertools.product(range(1, 21), repeat=len(names)):
        env = dict(zip(names, combo))
        if all(ev(t, o, env) == c for (t, o), c in zip(rows, consts)):
            sols.append(env)
    assert len(sols) == 1 and sols[0] == vals, ('غير وحيد', rows, vals, len(sols))
    answer = ev(target[0], target[1], vals)
    emojis = dict(zip(names, rnd.sample(FRUITS, len(names))))

    def fmt(terms, op):
        return (' %s ' % op).join(emojis[t] for t in terms)

    lines = ['%s = %d' % (fmt(t, o), c) for (t, o), c in zip(rows, consts)]
    lines.append('%s = ?' % fmt(*target))
    # كل معادلة داخل عزل اتجاهي LTR حتى لا ينقلب ترتيبها داخل الجملة العربية
    sol_txt = '، '.join('\u2066%s = %d\u2069' % (emojis[n], vals[n]) for n in names)
    explain = 'نبدأ بأسهل معادلة ثم نعوّض. الحل: ' + sol_txt
    return ('equation', 'حلّ المعادلات ثم أوجد القيمة المطلوبة', lines, answer, explain)


def eq_easy():
    out = []
    # 1) A+A=a ; A+B=b ؟ B+B
    v = {'A': 6, 'B': 3}
    out.append(make_equation([(('A', 'A'), '+'), (('A', 'B'), '+')], (('B', 'B'), '+'), v))
    # 2) A+A+A=a ; A+B=b ؟ A+B+B
    v = {'A': 5, 'B': 4}
    out.append(make_equation([(('A', 'A', 'A'), '+'), (('A', 'B'), '+')], (('A', 'B', 'B'), '+'), v))
    # 3) A+B=a ; B+B=b ؟ A+A
    v = {'A': 8, 'B': 3}
    out.append(make_equation([(('A', 'B'), '+'), (('B', 'B'), '+')], (('A', 'A'), '+'), v))
    # 4) A+A=a ; A+B+B=b ؟ B+B+B
    v = {'A': 4, 'B': 5}
    out.append(make_equation([(('A', 'A'), '+'), (('A', 'B', 'B'), '+')], (('B', 'B', 'B'), '+'), v))
    # 5) A+B=a ; A+A+B=b ؟ A+B+B
    v = {'A': 7, 'B': 2}
    out.append(make_equation([(('A', 'B'), '+'), (('A', 'A', 'B'), '+')], (('A', 'B', 'B'), '+'), v))
    return out


def eq_medium():
    out = []
    v = {'A': 8, 'B': 6, 'C': 5}  # A+A+A ; A+B+B ; B+C+C ؟ A+B+C
    out.append(make_equation([(('A', 'A', 'A'), '+'), (('A', 'B', 'B'), '+'), (('B', 'C', 'C'), '+')],
                             (('A', 'B', 'C'), '+'), v))
    v = {'A': 8, 'B': 5, 'C': 3}  # A+B ; B+C ; C+C ؟ A+C
    out.append(make_equation([(('A', 'B'), '+'), (('B', 'C'), '+'), (('C', 'C'), '+')],
                             (('A', 'C'), '+'), v))
    v = {'A': 6, 'B': 4, 'C': 9}  # A+A ; A+B+B ; B+C ؟ C+C+A
    out.append(make_equation([(('A', 'A'), '+'), (('A', 'B', 'B'), '+'), (('B', 'C'), '+')],
                             (('C', 'C', 'A'), '+'), v))
    v = {'A': 5, 'B': 8, 'C': 2}  # A+B+C ; A+B ; B+C ؟ A+C
    out.append(make_equation([(('A', 'B', 'C'), '+'), (('A', 'B'), '+'), (('B', 'C'), '+')],
                             (('A', 'C'), '+'), v))
    v = {'A': 3, 'B': 7, 'C': 4}  # A+A+B ; B+B+C ; C+C+C ؟ A+B+C
    out.append(make_equation([(('A', 'A', 'B'), '+'), (('B', 'B', 'C'), '+'), (('C', 'C', 'C'), '+')],
                             (('A', 'B', 'C'), '+'), v))
    v = {'A': 4, 'B': 5, 'C': 6}  # A+A ; A×B ; B+C ؟ A+B+C
    out.append(make_equation([(('A', 'A'), '+'), (('A', 'B'), '×'), (('B', 'C'), '+')],
                             (('A', 'B', 'C'), '+'), v))
    return out


def eq_hard():
    out = []
    v = {'A': 12, 'B': 5, 'C': 9}  # A+B ; B+C ; A+C ؟ A×B
    out.append(make_equation([(('A', 'B'), '+'), (('B', 'C'), '+'), (('A', 'C'), '+')],
                             (('A', 'B'), '×'), v))
    v = {'A': 9, 'B': 4, 'C': 6}  # A+B ; B+C ; A+C ؟ B×C
    out.append(make_equation([(('A', 'B'), '+'), (('B', 'C'), '+'), (('A', 'C'), '+')],
                             (('B', 'C'), '×'), v))
    v = {'A': 8, 'B': 3, 'C': 5}  # A+B ; B+C ; A+C ؟ A×C
    out.append(make_equation([(('A', 'B'), '+'), (('B', 'C'), '+'), (('A', 'C'), '+')],
                             (('A', 'C'), '×'), v))
    v = {'A': 6, 'B': 4, 'C': 3}  # A+A ; A×B ; B+C ؟ A×C
    out.append(make_equation([(('A', 'A'), '+'), (('A', 'B'), '×'), (('B', 'C'), '+')],
                             (('A', 'C'), '×'), v))
    v = {'A': 5, 'B': 6, 'C': 2}  # A+A+A ; A×B ; B+C ؟ C×C×A... C×A
    out.append(make_equation([(('A', 'A', 'A'), '+'), (('A', 'B'), '×'), (('B', 'C'), '+')],
                             (('C', 'A', 'B'), '×'), v))
    v = {'A': 3, 'B': 5, 'C': 4}  # A×A ; A+B ; B×C ؟ A+B+C
    out.append(make_equation([(('A', 'A'), '×'), (('A', 'B'), '+'), (('B', 'C'), '×')],
                             (('A', 'B', 'C'), '+'), v))
    v = {'A': 6, 'B': 2, 'C': 3}  # A+B+C ... A+A ; B+B+B ; C×A ؟ C×B
    out.append(make_equation([(('A', 'A'), '+'), (('B', 'B', 'B'), '+'), (('C', 'A'), '×'), (('A', 'B', 'C'), '+')],
                             (('C', 'B'), '×'), v))
    return out


# ---------------- مربعات الأعداد ----------------
def make_tiles(seq, explain):
    """seq: كل الحدود المعروضة ثم الحد المطلوب كآخر عنصر."""
    shown = [str(x) for x in seq[:-1]] + ['?']
    return ('tiles', 'ما العدد التالي؟', shown, seq[-1], explain)


def arith(s, d, n):
    return [s + d * i for i in range(n + 1)]


def tiles_easy():
    return [
        make_tiles(arith(7, 10, 5), 'نضيف 10 في كل خطوة'),
        make_tiles(arith(40, -6, 5), 'ننقص 6 في كل خطوة'),
        make_tiles([3 * 2 ** i for i in range(5)], 'نضاعف العدد في كل خطوة'),
        make_tiles(arith(4, 5, 5), 'نضيف 5 في كل خطوة'),
        make_tiles(arith(100, -15, 5), 'ننقص 15 في كل خطوة'),
    ]


def tiles_medium():
    out = []
    # +5 ثم −3 بالتناوب
    s = [10]
    for i in range(6):
        s.append(s[-1] + (5 if i % 2 == 0 else -3))
    out.append(make_tiles(s, 'نضيف 5 ثم نطرح 3 بالتناوب'))
    # متتاليتان متداخلتان: +3 و −4
    a = [2 + 3 * i for i in range(4)]
    b = [40 - 4 * i for i in range(4)]
    s = [x for pair in zip(a, b) for x in pair]  # 2,40,5,36,8,32,11,28
    out.append(make_tiles(s, 'متتاليتان متداخلتان: الأولى تزيد 3 والثانية تنقص 4'))
    # ×2 − 1
    s = [3]
    for _ in range(5):
        s.append(s[-1] * 2 - 1)
    out.append(make_tiles(s, 'نضاعف العدد ثم نطرح 1'))
    # مربعات
    out.append(make_tiles([n * n for n in range(2, 8)], 'مربعات الأعداد: 2×2 و 3×3 و 4×4 ...'))
    # فروق متزايدة
    s = [1]
    for d in range(1, 6):
        s.append(s[-1] + d)
    out.append(make_tiles(s, 'الفروق تزيد واحداً كل مرة: 1 ثم 2 ثم 3 ...'))
    # ×3
    out.append(make_tiles([3 ** i for i in range(5)], 'نضرب في 3 في كل خطوة'))
    return out


def tiles_hard():
    out = []
    out.append(make_tiles([n ** 3 for n in range(1, 7)], 'مكعبات الأعداد: 1 و 8 و 27 و 64 ...'))
    out.append(make_tiles([n * (n + 1) // 2 for n in range(1, 8)], 'الفروق 2 ثم 3 ثم 4 ...: الأعداد المثلثية'))
    primes = [p for p in range(2, 40) if all(p % k for k in range(2, p))][:7]
    out.append(make_tiles(primes, 'الأعداد الأولية المتتالية'))
    f = [1, 1]
    while len(f) < 8:
        f.append(f[-1] + f[-2])
    out.append(make_tiles(f, 'كل عدد هو مجموع العددين قبله'))
    a = [2 ** i for i in range(4)]  # 1,2,4,8
    b = [50 - 10 * i for i in range(4)]  # 50,40,30,20
    s = [x for pair in zip(a, b) for x in pair]  # 1,50,2,40,4,30,8,20
    out.append(make_tiles(s, 'متتاليتان متداخلتان: الأولى تتضاعف والثانية تنقص 10'))
    s = [3]
    for i in range(5):
        s.append(s[-1] + 2 ** i)
    out.append(make_tiles(s, 'الفروق تتضاعف: 1 ثم 2 ثم 4 ثم 8 ...'))
    out.append(make_tiles([n * n - 1 for n in range(1, 7)], 'مربع العدد ناقص 1: 1×1-1 و 2×2-1 ...'))
    s = [2]
    for i in range(6):
        s.append(s[-1] * 2 if i % 2 == 0 else s[-1] + 3)
    out.append(make_tiles(s, 'نضرب في 2 ثم نضيف 3 بالتناوب'))
    return out


# ---------------- الشكل المختلف ----------------
def make_odd(group, odd, explain):
    items = group + [odd]
    rnd.shuffle(items)
    return ('odd', 'اختر الشكل المختلف', [], items.index(odd), explain, items)


ODD_EASY = [
    (['🍎', '🍌', '🍇', '🍓'], '🥕', 'بقية الأشكال من الفواكه، أما هذا فمن الخضروات'),
    (['🐶', '🐱', '🐰', '🐴'], '🚗', 'بقية الأشكال حيوانات، أما هذا فمركبة'),
    (['⚽', '🏀', '🏐', '🎾'], '🎸', 'بقية الأشكال كرات رياضية، أما هذا فآلة موسيقية'),
    (['🚗', '🚌', '🚲', '🚆'], '🍕', 'بقية الأشكال وسائل نقل، أما هذا فطعام'),
    (['☕', '🥤', '🍵', '🥛'], '🐶', 'بقية الأشكال مشروبات، أما هذا فحيوان'),
]
ODD_HARD = [
    (['🚗', '🚌', '🚕', '🚚'], '🚢', 'بقية الأشكال مركبات برية، أما هذا فسفينة بحرية'),
    (['🔨', '🔧', '🪛', '🪚'], '🍴', 'بقية الأشكال أدوات ورشة، أما هذا فأداة طعام'),
    (['🦅', '🦉', '🦜', '🕊️'], '🦇', 'بقية الأشكال طيور، أما هذا فثديي يطير'),
    (['🌙', '⭐', '☀️', '🪐'], '☁️', 'بقية الأشكال أجرام في الفضاء، أما هذا فمن الغلاف الجوي'),
    (['📘', '📕', '📗', '📙'], '💻', 'بقية الأشكال كتب، أما هذا فجهاز إلكتروني'),
]
ODD_MEDIUM = [
    (['🐟', '🐬', '🦈', '🐙'], '🐘', 'بقية الأشكال تعيش في البحر، أما هذا فيعيش على اليابسة'),
    (['🎸', '🎹', '🥁', '🎺'], '⚽', 'بقية الأشكال آلات موسيقية، أما هذا فكرة رياضية'),
    (['🥦', '🥕', '🌽', '🥒'], '🍓', 'بقية الأشكال من الخضروات، أما هذا فمن الفواكه'),
]


# ---------------- بناء الخيارات وإخراج Dart ----------------
def numeric_options(v, pos):
    pool = [v + k for k in (-5, -3, -2, -1, 1, 2, 3, 5, 10) if v + k > 0 and v + k != v]
    wrong = rnd.sample(pool, 3)
    opts = wrong[:]
    opts.insert(pos, v)
    return [str(o) for o in opts], pos


def to_dart(q, idx):
    skill_of = {'equation': 'math', 'tiles': 'patterns', 'odd': 'language'}
    kind = q[0]
    kind_dart = {'equation': 'QKind.equation', 'tiles': 'QKind.tiles', 'odd': 'QKind.emojiOdd'}[kind]
    if kind == 'odd':
        text, visual, ans_idx, explain, items = q[1], q[2], q[3], q[4], q[5]
        options, answer = items, ans_idx
    else:
        text, visual, value, explain = q[1], q[2], q[3], q[4]
        options, answer = numeric_options(value, idx % 4)
    for s in [text, explain] + visual + options:
        assert "'" not in s and '$' not in s and '\\' not in s, s
    assert len(set(options)) == len(options)
    vis = '[' + ', '.join("'%s'" % x for x in visual) + ']'
    opt = '[' + ', '.join("'%s'" % x for x in options) + ']'
    return ("    Question.visual(%s, '%s', %s, %s, %d,\n        '%s', Skill.%s),"
            % (kind_dart, text, vis, opt, answer, explain, skill_of[kind]))


def tier_block(name, eqs, tiles, odds):
    qs = eqs + tiles + odds
    assert len(qs) == 15, (name, len(qs))
    lines = []
    for i, q in enumerate(qs):
        lines.append(to_dart(q, i))
    return '  Tier.%s: [\n%s\n  ],\n' % (name, '\n'.join(lines))


easy = tier_block('easy', eq_easy(), tiles_easy(), [make_odd(*o) for o in ODD_EASY])
medium = tier_block('medium', eq_medium(), tiles_medium(), [make_odd(*o) for o in ODD_MEDIUM])
hard = tier_block('hard', eq_hard()[:6], tiles_hard()[:4], [make_odd(*o) for o in ODD_HARD])

src = """import 'questions.dart';

/// أسئلة بصرية (معادلات رموز، مربعات أعداد، شكل مختلف): 15 لكل مستوى.
/// مولّدة برمجياً (tools/gen_visual.py) وكل إجابة محققة بالحساب، وتُدمج مع الأسئلة النصية في questions.dart.
const Map<Tier, List<Question>> iqVisual = {
""" + easy + medium + hard + "};\n"
open(sys.argv[1], 'w', encoding='utf-8').write(src)
print('ok', src.count('Question.visual('))
