import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class TagFilterBar extends StatelessWidget {
  const TagFilterBar({
    super.key,
    required this.tags,
    required this.selectedTag,
    required this.onSelected,
  });

  final List<String> tags;
  final String selectedTag;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: tags.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final String tag = tags[index];
          final bool active = tag.toLowerCase() == selectedTag.toLowerCase();
          return GestureDetector(
            onTap: () => onSelected(tag),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: active ? AppTheme.chipSelectedBg : AppTheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: active ? AppTheme.chipSelectedBg : AppTheme.surfaceBorder,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                tag,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active
                      ? AppTheme.chipSelectedText
                      : AppTheme.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
