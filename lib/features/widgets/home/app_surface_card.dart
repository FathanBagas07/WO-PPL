import 'package:material_ui/material_ui.dart';

import '../../../../../app/app_theme.dart';

class AppSurfaceCard extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final EdgeInsetsGeometry padding;

  const AppSurfaceCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.padding = const EdgeInsets.all(WOrganiceSpacing.md),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? WOrganiceColors.white,
        borderRadius: BorderRadius.circular(
          WOrganiceSpacing.cardRadius,
        ),
        border: Border.all(color: WOrganiceColors.line),
      ),
      child: child,
    );
  }
}