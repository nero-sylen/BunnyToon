import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_theme.dart';
import '../../engine/plugin_manager.dart';

class PlatformSwitcher extends ConsumerWidget {
  const PlatformSwitcher({super.key, this.onChanged});

  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String activeId = ref.watch(activeSourceIdProvider);
    final PluginInfo active = PluginManager.availablePlugins.firstWhere(
      (PluginInfo p) => p.id == activeId,
      orElse: () => PluginManager.availablePlugins.first,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openSelector(context, ref, active.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.surfaceBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              active.name,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              LucideIcons.chevronDown,
              size: 15,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSelector(
    BuildContext context,
    WidgetRef ref,
    String currentId,
  ) async {
    final String? selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceBorder,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'SELECT PLATFORM',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                ...PluginManager.availablePlugins.map((PluginInfo plugin) {
                  final bool isSelected = plugin.id == currentId;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? AppTheme.primary : AppTheme.surfaceBorder,
                      ),
                    ),
                    tileColor: isSelected ? AppTheme.surface : AppTheme.background,
                    leading: CircleAvatar(
                      radius: 17,
                      backgroundColor: isSelected
                          ? AppTheme.primary
                          : AppTheme.surface,
                      child: Text(
                        plugin.name.substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: isSelected ? Colors.white : AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    title: Text(
                      plugin.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            LucideIcons.checkCircle2,
                            color: AppTheme.primary,
                            size: 20,
                          )
                        : null,
                    onTap: () => Navigator.of(ctx).pop(plugin.id),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null && selected != currentId) {
      ref.read(activeSourceIdProvider.notifier).state = selected;
      onChanged?.call(selected);
    }
  }
}
