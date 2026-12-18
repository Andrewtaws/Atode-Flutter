import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// A switch with a title and an optional line under it. The whole row is
/// one target, read as one switch with its state (WCAG 2.5.8, 4.1.2).
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(AtodeRadius.control),
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AtodeSize.tapMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AtodeSpace.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.bodyLarge),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AtodeSpace.lg),
                Switch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A text box with its label always visible above it (WCAG 3.3.2), and an
/// error shown as text under it (WCAG 3.3.1).
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.errorText,
    this.maxLines = 3,
    this.maxLength,
    this.onChanged,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? errorText;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(label, style: textTheme.labelMedium)),
        const SizedBox(height: AtodeSpace.sm),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            minLines: 2,
            maxLines: maxLines,
            maxLength: maxLength,
            onChanged: onChanged,
            style: textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: hint,
              errorText: errorText,
              errorMaxLines: 3,
            ),
          ),
        ),
      ],
    );
  }
}
