import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/atode_screen.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/choices.dart';
import '../widgets/fields.dart';

/// Every component on one screen, for checking them with TalkBack, large
/// text and contrast tools. Only in debug builds, at /components.
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryState();
}

class _ComponentGalleryState extends State<ComponentGalleryScreen> {
  String? _time = '18:00';
  String? _topic;
  bool _reminder = true;
  bool _pill = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const gap = SizedBox(height: AtodeSpace.lg);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: AtodeSpace.xl),
      child: Semantics(
        header: true,
        child: Text(text, style: textTheme.titleLarge),
      ),
    );

    return AtodeScreen(
      title: 'Components',
      showBack: true,
      children: [
        heading('Buttons'),
        gap,
        PrimaryButton(label: 'Get started', onPressed: () {}),
        gap,
        SecondaryButton(
          label: 'Call NHS 111, then choose option 2',
          onPressed: () {},
        ),
        gap,
        UrgentButton(label: 'Call 999', onPressed: () {}),
        gap,
        Align(
          alignment: Alignment.centerLeft,
          child: LinkButton(
            label: 'Nothing right now, skip',
            arrow: true,
            onPressed: () {},
          ),
        ),
        const Align(alignment: Alignment.centerLeft, child: BackLink()),
        heading('Pills'),
        gap,
        Wrap(
          spacing: AtodeSpace.sm,
          runSpacing: AtodeSpace.sm,
          children: [
            PillButton(label: 'Back to work', onPressed: () {}),
            PillButton(
              label: 'I can do something',
              selected: _pill,
              onPressed: () => setState(() => _pill = !_pill),
            ),
          ],
        ),
        heading('Choices'),
        gap,
        StepLabel(step: 1, of: 2),
        gap,
        ChoiceGroup<String>(
          label: 'Worry time',
          choices: const [
            Choice('18:00', 'Early evening · 6pm'),
            Choice('20:00', 'After dinner · 8pm'),
            Choice('other', 'Pick another time'),
          ],
          value: _time,
          onChanged: (v) => setState(() => _time = v),
        ),
        gap,
        SwitchRow(
          title: 'Remind me at 6pm',
          subtitle: 'The reminder never shows your worries.',
          value: _reminder,
          onChanged: (v) => setState(() => _reminder = v),
        ),
        gap,
        TopicGrid<String>(
          label: 'Topic',
          choices: const [
            Choice('work', 'My work'),
            Choice('money', 'Money'),
            Choice('someone', 'Someone in my life'),
            Choice('health', 'My health'),
            Choice('else', 'Something else'),
          ],
          value: _topic,
          onChanged: (v) => setState(() => _topic = v),
        ),
        gap,
        const LabeledTextField(
          label: 'A few words (optional)',
          hint: 'Just enough to remember it by',
        ),
        heading('Cards'),
        gap,
        SafetyNote(onGetHelp: () {}),
        gap,
        const StepCard(
          number: 1,
          title: 'Notice it',
          body: 'A worry pops up while you’re busy.',
          tone: StepTone.yellow,
        ),
        gap,
        const StepCard(
          number: 2,
          title: 'Park it',
          body:
              'One tap. You get a ticket, and go back to what you were doing.',
          tone: StepTone.violet,
        ),
        gap,
        const StepCard(
          number: 3,
          title: 'Collect it at your time',
          body: 'Look at each one for a moment. Many will have faded by then, and that’s the point.',
          tone: StepTone.lilac,
        ),
        gap,
        TicketCard(
          number: 1,
          topic: 'My work',
          collectAt: '6pm',
          onEdit: () {},
          onUndo: () {},
        ),
        gap,
        AtodeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Review note time', style: textTheme.labelMedium),
              Text('6pm', style: textTheme.displaySmall),
              Text('Reminder on', style: textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
