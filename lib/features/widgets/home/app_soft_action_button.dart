import 'package:material_ui/material_ui.dart';

import '../../../../../app/app_theme.dart';

class AppSoftActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const AppSoftActionButton({
    super.key,
    required this.label,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: WOrganiceSpacing.minTouchTarget,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: WOrganiceColors.pale,
          foregroundColor: WOrganiceColors.primary,
          disabledBackgroundColor: WOrganiceColors.pale,
          disabledForegroundColor: WOrganiceColors.muted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              WOrganiceSpacing.controlRadius,
            ),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: onPressed == null
                    ? WOrganiceColors.muted
                    : WOrganiceColors.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}