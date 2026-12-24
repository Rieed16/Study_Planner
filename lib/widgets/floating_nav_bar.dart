import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';

/// Satu menu pada [FloatingNavBar].
class FloatingNavItem {
  const FloatingNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Menu bawah melayang: tab aktif melebar menjadi kapsul bergradasi.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<FloatingNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _duration = Duration(milliseconds: 380);
  static const _curve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
        child: Container(
          height: 64,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.10),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Tab aktif mendapat ruang lebih, sisanya dibagi rata.
              final activeWidth =
                  (constraints.maxWidth * 0.36).clamp(0.0, 140.0);
              final idleWidth =
                  (constraints.maxWidth - activeWidth) / (items.length - 1);

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < items.length; i++)
                    _buildItem(
                      context,
                      index: i,
                      width: i == currentIndex ? activeWidth : idleWidth,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required int index,
    required double width,
  }) {
    final item = items[index];
    final selected = index == currentIndex;
    final idleColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textLightMuted
        : AppColors.textMuted;
    final radius = BorderRadius.circular(24);

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: () => onTap(index),
      child: Tooltip(
        message: item.label,
        child: AnimatedContainer(
          duration: _duration,
          curve: _curve,
          width: width,
          height: double.infinity,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: radius,
              onTap: () {
                if (!selected) HapticFeedback.selectionClick();
                onTap(index);
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedOpacity(
                    duration: _duration,
                    opacity: selected ? 1 : 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppGradients.hero,
                        borderRadius: radius,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedScale(
                          duration: _duration,
                          curve: Curves.easeOutBack,
                          scale: selected ? 1.1 : 1,
                          child: Icon(
                            selected ? item.activeIcon : item.icon,
                            size: 22,
                            color: selected ? AppColors.textDark : idleColor,
                          ),
                        ),
                        if (selected)
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: AppColors.textDark,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
