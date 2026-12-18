import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/atode_store.dart';
import '../../router.dart';
import '../../theme/tokens.dart';
import '../../widgets/atode_screen.dart';
import '../../widgets/buttons.dart';
import '../../widgets/cards.dart';

/// 5. Ticket created (Figma 160:2115).
class TicketScreen extends StatefulWidget {
  const TicketScreen({
    super.key,
    required this.ticket,
    this.fromQuickAdd = false,
  });

  final int ticket;

  /// After Quick add rather than onboarding: no "how Atode works" words.
  final bool fromQuickAdd;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  bool _announced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_announced) return;
    _announced = true;
    final store = AtodeScope.read(context);
    // Said without moving focus (WCAG 4.1.3).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SemanticsService.sendAnnouncement(
        View.of(context),
        'Parked till ${_collectLabel(store)}.',
        Directionality.of(context),
      );
    });
  }

  String _collectLabel(AtodeStore store) {
    final next = store.nextCollection();
    final now = store.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(next.year, next.month, next.day);
    return day.isAfter(today)
        ? '${store.worryTime.label} tomorrow'
        : store.worryTime.label;
  }

  Future<void> _undo(AtodeStore store) async {
    await store.remove(widget.ticket);
    if (!mounted) return;
    await SemanticsService.sendAnnouncement(
      View.of(context),
      'Ticket removed. Nothing new is parked.',
      Directionality.of(context),
    );
    if (!mounted) return;
    if (widget.fromQuickAdd) {
      context.pushReplacement(Routes.quickAdd);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AtodeScope.of(context);
    final worry = store.byTicket(widget.ticket);
    final textTheme = Theme.of(context).textTheme;
    void home() => context.go(Routes.home);

    return AtodeScreen(
      title: widget.fromQuickAdd ? 'It’s parked' : 'That’s how Atode works',
      bottom: [
        if (!widget.fromQuickAdd) ...[
          Text(
            'Next time a worry pops up, open Atode and tap. That’s all.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AtodeSpace.md),
        ],
        PrimaryButton(label: 'Done', onPressed: home),
      ],
      children: [
        if (worry == null)
          Text('This ticket has been removed.', style: textTheme.bodyLarge)
        else
          TicketCard(
            number: worry.ticket,
            topic: worry.topic.label,
            collectAt: _collectLabel(store),
            onEdit: () => context.push(Routes.editWorry(worry.ticket)),
            onUndo: () => _undo(store),
          ),
        const SizedBox(height: AtodeSpace.xl),
        Semantics(
          header: true,
          child: Text(
            'Now, back to your day. What were you doing?',
            style: textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: AtodeSpace.md),
        Wrap(
          spacing: AtodeSpace.sm,
          runSpacing: AtodeSpace.sm,
          children: [
            for (final label in const [
              'Back to work',
              'Back to my day',
              'A short walk',
              '5 slow breaths',
            ])
              PillButton(label: label, onPressed: home),
          ],
        ),
      ],
    );
  }
}
