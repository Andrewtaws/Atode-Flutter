import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/atode_store.dart';
import '../../data/models.dart';
import '../../data/when.dart';
import '../../router.dart';
import '../../theme/atode_theme.dart';
import '../../theme/tokens.dart';
import '../../widgets/atode_screen.dart';
import '../../widgets/buttons.dart';
import '../../widgets/focus_ring.dart';

/// Review worries: the parked worries as sticky notes, and the reviewed
/// ones under "Past worries" (Figma 169:867).
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, this.showPast = false});

  /// Opens on "Past worries".
  final bool showPast;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late bool _past = widget.showPast;

  @override
  void initState() {
    super.initState();
    // Looking at the list counts as collecting for today: Home's "ready"
    // card and today's reminder step aside.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AtodeScope.read(context).notToday();
    });
  }

  Future<void> _later() async {
    await AtodeScope.read(context).notToday();
    if (mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final store = AtodeScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final parked = store.parked;
    final reviewed = store.reviewed;
    final now = store.now();
    final muted = AtodeExtras.of(context).mutedOnTinted;
    return AtodeScreen(
      title: 'Review worries',
      showBack: true,
      children: [
        Text(
          _past ? _pastIntro(reviewed.length) : _intro(parked.length),
          style: textTheme.bodyLarge,
        ),
        if (!_past && parked.isNotEmpty || _past && reviewed.isNotEmpty) ...[
          const SizedBox(height: AtodeSpace.sm),
          Text(
            _past
                ? 'Tap a worry to see what you added.'
                : 'Tap a worry to review it.',
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
        const SizedBox(height: AtodeSpace.lg),
        Semantics(
          container: true,
          label: 'Show',
          child: Wrap(
            spacing: AtodeSpace.sm,
            runSpacing: AtodeSpace.sm,
            children: [
              PillButton(
                label: 'Today’s worries',
                selected: !_past,
                onPressed: () => setState(() => _past = false),
              ),
              PillButton(
                label: 'Past worries',
                selected: _past,
                onPressed: () => setState(() => _past = true),
              ),
            ],
          ),
        ),
        const SizedBox(height: AtodeSpace.lg),
        if (!_past)
          for (final (i, w) in parked.indexed) ...[
            NoteCard(
              worry: w,
              number: i + 1,
              color: AtodeColors.notes[i % AtodeColors.notes.length],
              meta: 'Added ${whenText(w.parkedAt, now)}',
              onTap: () => context.push(Routes.reviewWorry(w.ticket)),
            ),
            const SizedBox(height: AtodeSpace.md),
          ]
        else
          for (final (i, w) in reviewed.indexed) ...[
            NoteCard(
              worry: w,
              number: i + 1,
              color: AtodeColors.notes[i % AtodeColors.notes.length],
              meta: 'Reviewed ${whenText(w.reviewedAt!, now)}',
              extra: w.note.isEmpty
                  ? w.outcome!.label
                  : '${w.outcome!.label} · Note added',
              onTap: () => context.push(Routes.pastWorry(w.ticket)),
            ),
            const SizedBox(height: AtodeSpace.md),
          ],
        if (!_past && parked.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: LinkButton(
              label: 'I’ll look at these tomorrow',
              arrow: true,
              onPressed: _later,
            ),
          ),
        if (_past && reviewed.isEmpty || !_past && parked.isEmpty)
          Text(
            _past
                ? 'Worries you review will show here.'
                : 'Worries you park will show here.',
            style: textTheme.bodyMedium?.copyWith(color: muted),
          ),
      ],
    );
  }

  static String _intro(int n) => switch (n) {
    0 => 'Nothing to review right now.',
    1 =>
      'You’ve parked 1 worry. We’ll take a look at it and see if you '
          'need a plan for it.',
    _ =>
      'You’ve parked $n worries. We’ll take a look at each one and see if '
          'you need a plan for them.',
  };

  static String _pastIntro(int n) => n == 0
      ? 'Nothing here yet.'
      : 'These are the worries you’ve reviewed, newest first.';
}

/// Short sticky-note titles per topic (Figma 156:1955).
String noteTitle(Topic topic) => switch (topic) {
  Topic.work => 'Work related',
  Topic.money => 'Money worries',
  Topic.someone => 'Someone in my life',
  Topic.health => 'Health related',
  Topic.other => 'Something else',
};

/// One worry as a sticky note. The whole note is one button.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.worry,
    required this.number,
    required this.color,
    required this.meta,
    this.extra,
    this.onTap,
  });

  final Worry worry;
  final int number;
  final Color color;
  final String meta;
  final String? extra;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = AtodeColors.mutedOnLilac;
    final radius = BorderRadius.circular(AtodeRadius.card);
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: FocusRing(
          radius: AtodeRadius.card,
          child: Material(
            color: color,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: const BorderSide(color: AtodeColors.lineDecorative),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AtodeSize.tapMin),
                child: Padding(
                  padding: const EdgeInsets.all(AtodeSpace.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Worry $number · $meta',
                        style: textTheme.labelMedium?.copyWith(color: muted),
                      ),
                      const SizedBox(height: AtodeSpace.xs),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              noteTitle(worry.topic),
                              style: textTheme.titleLarge,
                            ),
                          ),
                          const ExcludeSemantics(
                            child: Icon(Icons.arrow_forward, size: 24),
                          ),
                        ],
                      ),
                      if (worry.words.isNotEmpty) ...[
                        const SizedBox(height: AtodeSpace.xs),
                        Text(worry.words, style: textTheme.bodyLarge),
                      ],
                      if (extra != null) ...[
                        const SizedBox(height: AtodeSpace.sm),
                        Text(
                          extra!,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
