import 'package:material_ui/material_ui.dart';

import '../theme/responsive.dart';

/// Keeps its child from getting too wide on tablets (centered).
/// On phones it does nothing.
class MaxWidthBox extends StatelessWidget {
  final Widget child;

  const MaxWidthBox({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      // heightFactor 1 = only as tall as the child. Without it, Center
      // grows to the whole screen height inside a Scaffold's bottom bar.
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
        child: child,
      ),
    );
  }
}
