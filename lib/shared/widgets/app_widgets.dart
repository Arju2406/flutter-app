import 'package:flutter/material.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? AppColors.line),
        boxShadow: const [
          BoxShadow(color: Color(0x0A101D36), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: content,
    );
  }
}

class StatusChip extends StatelessWidget {
  final String? text;
  final bool small;

  const StatusChip({super.key, required this.text, this.small = false});

  @override
  Widget build(BuildContext context) {
    if (text == null || text!.trim().isEmpty) return const SizedBox.shrink();
    final color = statusColor(text);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 7 : 9, vertical: small ? 3 : 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.11),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            text!,
            style: TextStyle(
              fontSize: small ? 10 : 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class AvatarCircle extends StatelessWidget {
  final String name;
  final double size;

  const AvatarCircle({super.key, required this.name, this.size = 34});

  @override
  Widget build(BuildContext context) {
    const gradients = [
      [Color(0xFF6366F1), Color(0xFF0EA5E9)],
      [Color(0xFF8B5CF6), Color(0xFFEC4899)],
      [Color(0xFF0EA5E9), Color(0xFF14B8A6)],
      [Color(0xFFF59E0B), Color(0xFFEF4444)],
      [Color(0xFF10B981), Color(0xFF0EA5E9)],
    ];
    final index = name.codeUnits.fold<int>(0, (a, b) => a + b) % gradients.length;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: gradients[index]),
      ),
      alignment: Alignment.center,
      child: Text(
        initialsOf(name),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.33,
        ),
      ),
    );
  }
}

class KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final String? foot;
  final IconData icon;
  final Color accent;

  const KpiTile({
    super.key,
    required this.label,
    required this.value,
    this.foot,
    this.icon = Icons.insights_outlined,
    this.accent = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.7),
          ),
          if (foot != null) ...[
            const SizedBox(height: 2),
            Text(
              foot!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;

  const SectionHeading({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 17, color: AppColors.muted),
            const SizedBox(width: 7),
          ],
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                children: [
                  Text(actionLabel!, style: const TextStyle(fontSize: 11.5)),
                  const Icon(Icons.chevron_right, size: 16),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF1F8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.muted, size: 25),
          ),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted, height: 1.5),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 14),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorStateView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      title: 'Could not load this view',
      message: message,
      icon: Icons.cloud_off_outlined,
      actionLabel: 'Try again',
      onAction: onRetry,
    );
  }
}

class LoadingView extends StatelessWidget {
  final String message;

  const LoadingView({super.key, this.message = 'Loading…'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(strokeWidth: 2.4),
            const SizedBox(height: 14),
            Text(message, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}

class ProgressLine extends StatelessWidget {
  final double fraction;
  final Color? color;
  final double height;

  const ProgressLine({super.key, required this.fraction, this.color, this.height = 6});

  @override
  Widget build(BuildContext context) {
    final value = fraction.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: const Color(0xFFEEF1F7),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value,
          child: Container(
            decoration: BoxDecoration(
              color: color ?? AppColors.primary,
              borderRadius: BorderRadius.circular(height),
            ),
          ),
        ),
      ),
    );
  }
}

class FunnelChart extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const FunnelChart({super.key, required this.items});

  Color _hex(String value) {
    try {
      return Color(int.parse('FF${value.replaceAll('#', '')}', radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxValue = items.fold<int>(1, (max, e) {
      final v = (e['value'] as num?)?.toInt() ?? 0;
      return v > max ? v : max;
    });
    return Column(
      children: items.map((item) {
        final value = (item['value'] as num?)?.toInt() ?? 0;
        final color = _hex(item['color']?.toString() ?? '#4F46E5');
        return Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: Row(
            children: [
              SizedBox(
                width: 94,
                child: Text(
                  item['name']?.toString() ?? '',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Container(
                    height: 20,
                    color: const Color(0xFFEEF1F7),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: (value / maxValue).clamp(0.02, 1.0),
                      child: Container(color: color),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              SizedBox(
                width: 26,
                child: Text(
                  '$value',
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class MiniBars extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final String valueKey;
  final Color color;

  const MiniBars({
    super.key,
    required this.items,
    required this.valueKey,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Text('No data yet', style: TextStyle(fontSize: 12, color: AppColors.muted));
    }
    final maxValue = items.fold<int>(1, (max, e) {
      final v = (e[valueKey] as num?)?.toInt() ?? 0;
      return v > max ? v : max;
    });
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: items.map((item) {
          final raw = item[valueKey];
          final value = raw is num ? raw.toDouble() : double.tryParse('$raw') ?? 0;
          final height = 116 * (value / maxValue).clamp(0.03, 1.0);
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${value.toInt()}', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Container(
                    height: height,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item['name']?.toString() ?? '',
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 8.5, color: AppColors.muted, height: 1.2),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class RecordTile extends StatelessWidget {
  final CollectionMeta meta;
  final RecordModel record;
  final VoidCallback onTap;

  const RecordTile({
    super.key,
    required this.meta,
    required this.record,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = meta.titleOf(record);
    final subtitle = meta.subtitleOf(record);
    final status = meta.statusOf(record);
    final owner = meta.ownerOf(record);
    final icon = iconForModule(meta.icon);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: areaColor(meta.area).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 16, color: areaColor(meta.area)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, height: 1.3),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        record.id,
                        style: const TextStyle(fontSize: 10, color: AppColors.muted, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                if (status != null) ...[
                  const SizedBox(width: 8),
                  StatusChip(text: status, small: true),
                ],
              ],
            ),
            if (subtitle != null && subtitle.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.muted, height: 1.45),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                if (owner != null && owner.isNotEmpty) ...[
                  AvatarCircle(name: owner, size: 20),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      owner,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10.5, color: AppColors.inkSoft),
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  timeAgo(record.updatedAt),
                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                ),
                const Icon(Icons.chevron_right, size: 15, color: AppColors.muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;

  const InfoRow({super.key, required this.label, required this.value, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12.5, color: AppColors.ink, fontWeight: FontWeight.w600, height: 1.4),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class TagWrap extends StatelessWidget {
  final List<String> values;
  final Color? color;

  const TagWrap({super.key, required this.values, this.color});

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const Text('—', style: TextStyle(color: AppColors.muted));
    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: values
          .map((v) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: (color ?? AppColors.primary).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  v,
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: color ?? AppColors.primaryDark),
                ),
              ))
          .toList(),
    );
  }
}

void showAppSnackBar(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(error ? Icons.error_outline : Icons.check_circle_outline, color: error ? const Color(0xFFFCA5A5) : const Color(0xFF6EE7B7), size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

Future<bool> confirmAction(BuildContext context, {required String title, required String message, String confirmLabel = 'Confirm', bool danger = false}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      content: Text(message, style: const TextStyle(fontSize: 13, height: 1.5)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: danger ? AppColors.danger : AppColors.primary),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<String?> showChoiceSheet(BuildContext context, {required String title, required List<String> options, String? selected}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: options
                      .map((option) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text(option, style: const TextStyle(fontSize: 13)),
                            trailing: selected == option ? const Icon(Icons.check, color: AppColors.primary, size: 19) : null,
                            onTap: () => Navigator.pop(context, option),
                          ))
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
