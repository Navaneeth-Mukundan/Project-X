import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'x_card.dart';

/// A card with a question that opens to show its answer (FAQ).
class XExpandable extends StatefulWidget {
  const XExpandable({super.key, required this.title, required this.body});
  final String title, body;

  @override
  State<XExpandable> createState() => _XExpandableState();
}

class _XExpandableState extends State<XExpandable> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        expanded: _open,
        label: widget.title,
        child: XCard(
          onTap: () => setState(() => _open = !_open),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(widget.title, style: XText.bodyL)),
              const SizedBox(width: XSpace.s8),
              Icon(_open ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: XIcon.md, color: XColors.textMuted),
            ]),
            if (_open) ...[
              const SizedBox(height: XSpace.s8),
              Text(widget.body, style: XText.body),
            ],
          ]),
        ),
      );
}
