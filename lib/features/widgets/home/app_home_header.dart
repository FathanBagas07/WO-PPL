import 'package:material_ui/material_ui.dart';

import '../../../../../app/app_theme.dart';

class AppHomeHeader extends StatelessWidget {
  final String subtitle;
  final Widget? trailing;

  const AppHomeHeader({
    super.key,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        WOrganiceSpacing.lg,
        WOrganiceSpacing.lg,
        WOrganiceSpacing.lg,
        WOrganiceSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: WOrganiceColors.white,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(WOrganiceSpacing.cardRadius),
        ),
        border: Border(
          bottom: BorderSide(color: WOrganiceColors.line),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WOrganice',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: WOrganiceColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: WOrganiceSpacing.xxs),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.7,
                        color: WOrganiceColors.muted,
                      ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}