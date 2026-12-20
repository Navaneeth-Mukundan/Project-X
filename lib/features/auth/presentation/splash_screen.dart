import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';

/// Shown while Firebase and the saved settings answer. The router leaves it
/// the moment they have (normally well under 1.5 s).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => XScaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(LucideIcons.chartNoAxesCombined, size: XIcon.xl, color: XColors.text),
            const SizedBox(height: XSpace.s12),
            Text('Project X', style: XText.h1),
            const SizedBox(height: XSpace.s4),
            Text('Stocks, explained', style: XText.body.copyWith(color: XColors.textMuted)),
          ]),
        ),
      );
}
