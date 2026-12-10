import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

String formatMoney(num value, {bool compact = false}) {
  if (compact && value.abs() >= 1000) {
    if (value.abs() >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
    }
    return '\$${(value / 1000).round()}K';
  }
  final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
  return formatter.format(value);
}

String prettyDate(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  return DateFormat('d MMM yyyy').format(parsed.toLocal());
}

String timeAgo(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  final diff = DateTime.now().difference(parsed.toLocal());
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes}m ago';
  if (diff.inDays < 1) return '${diff.inHours}h ago';
  if (diff.inDays < 30) return '${diff.inDays}d ago';
  return prettyDate(raw);
}

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  return parts.take(2).map((e) => e[0].toUpperCase()).join();
}

String formatFieldValue(FieldSpec? field, dynamic value) {
  if (value == null) return '—';
  if (value is bool) return value ? 'Yes' : 'No';
  if (value is List) {
    if (value.isEmpty) return '—';
    return value.join(', ');
  }
  final text = value.toString();
  if (text.trim().isEmpty) return '—';
  final type = field?.type.toLowerCase() ?? '';
  if (value is num) {
    if (type.contains('currency')) return formatMoney(value);
    if (type.contains('percentage') || type.contains('%')) return '${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)}%';
    return NumberFormat.decimalPattern().format(value);
  }
  if (type.contains('date') && RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(text)) {
    return prettyDate(text);
  }
  return text;
}

Color statusColor(String? status) {
  final s = (status ?? '').toLowerCase();
  const green = ['selected', 'poc', 'conquered', 'completed', 'approved', 'published', 'validated', 'realized', 'production ready', 'reusable', 'enterprise standard', 'closed', 'resolved', 'green', 'accepted', 'active'];
  const red = ['parked', 'rejected', 'stopped', 'blocked', 'red', 'critical', 'restricted', 'declined', 'superseded'];
  const amber = ['screening', 'under challenge', 'clarification', 'on hold', 'at risk', 'conditional', 'estimated', 'measured', 'pilot', 'in review', 'review', 'amber', 'mitigating', 'invited', 'open', 'measuring', 'proposed'];
  const blue = ['in progress', 'running', 'submitted', 'blueprint'];
  if (green.contains(s)) return AppColors.success;
  if (red.contains(s)) return AppColors.danger;
  if (amber.contains(s)) return AppColors.warning;
  if (blue.contains(s)) return AppColors.discover;
  return AppColors.muted;
}

Color areaColor(String area) {
  switch (area) {
    case 'Discover':
      return AppColors.discover;
    case 'Think':
      return AppColors.think;
    case 'Challenge':
      return AppColors.challenge;
    case 'Conquer':
      return AppColors.conquer;
    case 'Amplify':
      return AppColors.amplify;
    case 'Insights':
      return AppColors.insights;
    default:
      return AppColors.muted;
  }
}

IconData iconForModule(String icon) {
  switch (icon) {
    case 'home':
      return Icons.home_outlined;
    case 'compass':
      return Icons.explore_outlined;
    case 'bulb':
      return Icons.lightbulb_outline;
    case 'shield':
      return Icons.shield_outlined;
    case 'rocket':
      return Icons.rocket_launch_outlined;
    case 'megaphone':
      return Icons.campaign_outlined;
    case 'chart':
      return Icons.insert_chart_outlined;
    case 'person':
    case 'user':
      return Icons.person_outline;
    case 'settings':
      return Icons.settings_outlined;
    case 'search':
      return Icons.search;
    case 'bell':
      return Icons.notifications_none;
    case 'sparkles':
      return Icons.auto_awesome_outlined;
    case 'layers':
      return Icons.layers_outlined;
    case 'grid':
      return Icons.grid_view_outlined;
    case 'robot':
      return Icons.smart_toy_outlined;
    case 'target':
      return Icons.gps_fixed;
    case 'alert':
      return Icons.warning_amber_outlined;
    case 'clock':
      return Icons.schedule;
    case 'file':
      return Icons.description_outlined;
    case 'message':
      return Icons.chat_bubble_outline;
    case 'award':
      return Icons.workspace_premium_outlined;
    case 'link':
      return Icons.link;
    case 'check':
      return Icons.check_circle_outline;
    case 'users':
      return Icons.groups_outlined;
    default:
      return Icons.circle_outlined;
  }
}

String stringOf(dynamic value) => value == null ? '' : value.toString();
