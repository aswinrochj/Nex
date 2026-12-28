import 'package:flutter/material.dart';

import '../../app/constants/layout.dart';

/// Scrollable screen content with standard padding and a readable max width.
class PageBody extends StatelessWidget {
  const PageBody({
    required this.children,
    this.keepAlive = false,
    this.margin = Insets.md,
    super.key,
  });

  final List<Widget> children;

  /// Builds all children at once instead of as they scroll into view.
  final bool keepAlive;

  /// Space on the left and right.
  final double margin;

  EdgeInsets get _padding => EdgeInsets.fromLTRB(
    margin,
    Insets.sm,
    margin,
    // Room for a floating button below the last item.
    96,
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: Breakpoints.maxContentWidth,
          ),
          child: keepAlive
              ? SingleChildScrollView(
                  padding: _padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                )
              : ListView(padding: _padding, children: children),
        ),
      ),
    );
  }
}
