import 'package:material_ui/material_ui.dart';

import '../../../../../app/app_theme.dart';

class AppBottomNavBar extends StatelessWidget {
  final List<String> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  }) : assert(items.length > 0);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: WOrganiceColors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(
            height: 1,
            thickness: 1,
            color: WOrganiceColors.line,
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: WOrganiceSpacing.xs,
                vertical: WOrganiceSpacing.xs,
              ),
              child: Row(
                children: List.generate(items.length, (index) {
                  final selected = index == currentIndex;

                  return Expanded(
                    child: InkWell(
                      onTap: () => onTap(index),
                      borderRadius: BorderRadius.circular(
                        WOrganiceSpacing.cardRadius,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: WOrganiceSpacing.sm,
                          horizontal: WOrganiceSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? WOrganiceColors.pale
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            WOrganiceSpacing.cardRadius,
                          ),
                        ),
                        child: Text(
                          items[index],
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: selected
                                        ? WOrganiceColors.primary
                                        : WOrganiceColors.muted,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}