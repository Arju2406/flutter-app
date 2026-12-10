import 'package:flutter/material.dart';

import '../../core/models/models.dart';
import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../../shared/widgets/app_widgets.dart';

class RecordFormScreen extends StatefulWidget {
  final PlatformRepository repository;
  final String collection;
  final CollectionMeta? meta;
  final RecordModel? existing;
  final Map<String, dynamic>? prefill;

  const RecordFormScreen({
    super.key,
    required this.repository,
    required this.collection,
    this.meta,
    this.existing,
    this.prefill,
  });

  @override
  State<RecordFormScreen> createState() => _RecordFormScreenState();
}

class _RecordFormScreenState extends State<RecordFormScreen> {
  CollectionMeta? _meta;
  final Map<String, dynamic> _values = {};
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, List<String>> _listValues = {};
  List<String> _people = [];
  bool _loading = true;
  bool _saving = false;
  String? _error;
  bool _initialized = false;

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    _meta = widget.meta;
    if (_meta != null) {
      _initialize();
    } else {
      _loadMeta();
    }
    _loadPeople();
  }

  Future<void> _loadMeta() async {
    try {
      final meta = await widget.repository.collectionMeta(widget.collection);
      if (!mounted) return;
      setState(() {
        _meta = meta;
        _loading = false;
      });
      _initialize();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load the form definition: $e';
      });
    }
  }

  Future<void> _loadPeople() async {
    try {
      final users = await widget.repository.demoUsers();
      if (!mounted) return;
      setState(() => _people = users.map((u) => u.name).toList());
    } catch (_) {
      // Person fields fall back to free text if the list is unavailable.
    }
  }

  void _initialize() {
    if (_initialized || _meta == null) return;
    _initialized = true;
    final meta = _meta!;
    final source = <String, dynamic>{
      ...?widget.existing?.data,
      ...?widget.prefill,
    };
    for (final field in meta.fields) {
      if (!field.isEditable) continue;
      if (field.name == meta.idField && meta.idField != meta.titleField) continue;
      final raw = source[field.name];
      _values[field.name] = raw;
      if (field.control == 'chips' || field.control == 'files') {
        _listValues[field.name] = stringList(raw);
      }
      if (['text', 'textarea', 'number', 'currency', 'percent', 'score'].contains(field.control)) {
        _controllers[field.name] = TextEditingController(text: raw?.toString() ?? '');
      }
    }
    if (meta.statusField != null && (_values[meta.statusField!] == null || _values[meta.statusField!] == '')) {
      _values[meta.statusField!] = meta.statuses.isNotEmpty ? meta.statuses.first : '';
    }
    if (_isNew && meta.idField == meta.titleField) {
      _values[meta.idField] = '';
    }
    _loading = false;
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<FieldSpec> _visibleFields(CollectionMeta meta) {
    return meta.fields.where((field) {
      if (!field.isEditable) return false;
      if (field.name == meta.idField && meta.idField != meta.titleField) return false;
      return true;
    }).toList();
  }

  Future<void> _save() async {
    final meta = _meta;
    if (meta == null) return;
    FocusScope.of(context).unfocus();

    for (final entry in _controllers.entries) {
      _values[entry.key] = entry.value.text;
    }
    for (final entry in _listValues.entries) {
      _values[entry.key] = entry.value;
    }

    final missing = <String>[];
    for (final name in meta.required) {
      final value = _values[name];
      final empty = value == null ||
          (value is String && value.trim().isEmpty) ||
          (value is List && value.isEmpty);
      if (empty) missing.add(name);
    }
    if (missing.isNotEmpty) {
      setState(() => _error = 'Required: ${missing.join(', ')}');
      showAppSnackBar(context, 'Please complete: ${missing.join(', ')}', error: true);
      return;
    }

    final payload = <String, dynamic>{};
    for (final field in _visibleFields(meta)) {
      var value = _values[field.name];
      if (field.control == 'number' || field.control == 'currency' || field.control == 'percent' || field.control == 'score') {
        if (value == null || value.toString().trim().isEmpty) {
          value = '';
        } else {
          value = num.tryParse(value.toString()) ?? value;
        }
      }
      if (value is List) {
        value = value.map((e) => e.toString()).toList();
      }
      payload[field.name] = value;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_isNew) {
        final created = await widget.repository.create(widget.collection, payload);
        if (!mounted) return;
        showAppSnackBar(context, '${meta.label} created');
        Navigator.of(context).pop(true);
        // Keep the created reference available to callers via the snackbar flow.
        debugPrint('Created ${created.id}');
      } else {
        await widget.repository.update(widget.collection, widget.existing!.id, payload);
        if (!mounted) return;
        showAppSnackBar(context, '${meta.label} updated');
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
      showAppSnackBar(context, e.message, error: true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save the record.';
      });
      showAppSnackBar(context, 'Could not save the record.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = _meta;
    return PlatformScaffold(
      title: _isNew ? 'New ${(meta?.label ?? 'record').toLowerCase()}' : 'Edit ${(meta?.label ?? 'record').toLowerCase()}',
      subtitle: meta == null ? 'Loading form…' : '${meta.area} · ${meta.label}',
      showBack: true,
      showSearch: false,
      showBell: false,
      actions: [
        if (meta != null)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: TextButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
      ],
      body: _loading
          ? const LoadingView(message: 'Preparing the form…')
          : meta == null
              ? ErrorStateView(message: _error ?? 'Unknown form', onRetry: _loadMeta)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                  children: [
                    if (_error != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDECEC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, size: 17, color: AppColors.danger),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _error!,
                                style: const TextStyle(fontSize: 11.5, color: AppColors.danger, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Text(
                      _isNew
                          ? 'Complete the fields below. Required fields are marked with an asterisk.'
                          : 'Changes are written to the record activity and audit trail.',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.muted, height: 1.5),
                    ),
                    const SizedBox(height: 14),
                    ..._buildSections(meta),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.check, size: 18),
                      label: Text(_isNew ? 'Create ${meta.label.toLowerCase()}' : 'Save changes'),
                    ),
                  ],
                ),
    );
  }

  List<Widget> _buildSections(CollectionMeta meta) {
    final fields = _visibleFields(meta);
    final groups = <MapEntry<String, List<FieldSpec>>>[
      MapEntry('Overview', fields.take(8).toList()),
      MapEntry('Detail & evidence', fields.skip(8).take(10).toList()),
      MapEntry('Impact, governance & system', fields.skip(18).toList()),
    ];
    return groups.where((g) => g.value.isNotEmpty).map((group) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: AppCard(
          padding: const EdgeInsets.fromLTRB(15, 14, 15, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.key.toUpperCase(),
                style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.muted, letterSpacing: 0.7),
              ),
              const SizedBox(height: 10),
              ...group.value.map((field) => _buildField(meta, field)),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _fieldLabel(CollectionMeta meta, FieldSpec field) {
    final required = meta.required.contains(field.name);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              field.name + (required ? ' *' : ''),
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
            ),
          ),
          if (field.control == 'lookup')
            const Icon(Icons.link, size: 12, color: AppColors.muted),
        ],
      ),
    );
  }

  Widget _wrapField(CollectionMeta meta, FieldSpec field, Widget control) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(meta, field),
          control,
          if (field.desc.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                field.desc,
                style: const TextStyle(fontSize: 9.5, color: AppColors.muted, height: 1.35),
              ),
            ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration() => const InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );

  Widget _buildField(CollectionMeta meta, FieldSpec field) {
    final value = _values[field.name];

    switch (field.control) {
      case 'textarea':
        return _wrapField(
          meta,
          field,
          TextField(
            controller: _controllers[field.name],
            minLines: 3,
            maxLines: 6,
            decoration: _inputDecoration().copyWith(hintText: 'Add ${field.name.toLowerCase()}…'),
            onChanged: (v) => _values[field.name] = v,
          ),
        );

      case 'number':
      case 'currency':
      case 'percent':
      case 'score':
        return _wrapField(
          meta,
          field,
          TextField(
            controller: _controllers[field.name],
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: false),
            decoration: _inputDecoration().copyWith(
              hintText: field.control == 'currency' ? 'USD amount' : field.control == 'percent' ? 'Percent' : field.control == 'score' ? '0–5' : 'Number',
              prefixText: field.control == 'currency' ? '\$ ' : null,
              suffixText: field.control == 'percent' ? '%' : null,
            ),
            onChanged: (v) => _values[field.name] = v,
          ),
        );

      case 'boolean':
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(field.name, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
            subtitle: field.desc.isNotEmpty ? Text(field.desc, style: const TextStyle(fontSize: 9.5, color: AppColors.muted)) : null,
            value: value == true,
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => _values[field.name] = v),
          ),
        );

      case 'rating':
        final rating = value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;
        return _wrapField(
          meta,
          field,
          Row(
            children: List.generate(5, (index) {
              final n = index + 1;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => setState(() => _values[field.name] = n),
                  child: Container(
                    width: 40,
                    height: 36,
                    decoration: BoxDecoration(
                      color: n <= rating ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: n <= rating ? AppColors.primary : AppColors.line),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$n',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: n <= rating ? Colors.white : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );

      case 'date':
        final raw = value?.toString() ?? '';
        final display = raw.isEmpty ? 'Select a date' : prettyDate(raw);
        return _wrapField(
          meta,
          field,
          InkWell(
            onTap: () async {
              final initial = DateTime.tryParse(raw) ?? DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (picked != null) {
                setState(() => _values[field.name] = picked.toIso8601String().substring(0, 10));
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.line),
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      display,
                      style: TextStyle(fontSize: 12.5, color: raw.isEmpty ? AppColors.muted : AppColors.ink),
                    ),
                  ),
                  const Icon(Icons.calendar_today_outlined, size: 15, color: AppColors.muted),
                ],
              ),
            ),
          ),
        );

      case 'chips':
      case 'files':
        final items = _listValues[field.name] ?? [];
        return _wrapField(
          meta,
          field,
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...items.map(
                (item) => InputChip(
                  avatar: field.control == 'files'
                      ? const Icon(Icons.attach_file, size: 13)
                      : null,
                  label: Text(item, style: const TextStyle(fontSize: 11)),
                  onDeleted: () => setState(() {
                    _listValues[field.name] = [...items]..remove(item);
                  }),
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 14),
                label: Text(field.control == 'files' ? 'Add file' : 'Add', style: const TextStyle(fontSize: 10.5)),
                onPressed: () async {
                  final text = await _promptText(field.control == 'files' ? 'Add a file reference' : 'Add ${field.name}');
                  if (text != null && text.trim().isNotEmpty) {
                    setState(() {
                      _listValues[field.name] = [...items, text.trim()];
                    });
                  }
                },
              ),
            ],
          ),
        );

      case 'person':
        final options = _people;
        final current = value?.toString();
        final hasValue = options.contains(current);
        return _wrapField(
          meta,
          field,
          _dropdown(
            value: hasValue ? current : null,
            hint: options.isEmpty ? 'Type a name' : 'Select a person',
            options: options,
            onChanged: (v) => setState(() => _values[field.name] = v),
            allowCustom: options.isEmpty,
            customValue: current,
            onCustom: (v) => _values[field.name] = v,
          ),
        );

      case 'lookup':
        final options = meta.lookupOptions[field.name] ?? const <LookupOption>[];
        final current = value?.toString();
        final hasValue = options.any((o) => o.value == current);
        return _wrapField(
          meta,
          field,
          _dropdown(
            value: hasValue ? current : null,
            hint: options.isEmpty ? 'No linked records available' : 'Select ${field.name.toLowerCase()}',
            options: options.map((o) => o.value).toList(),
            labels: {for (final o in options) o.value: o.label},
            onChanged: (v) => setState(() => _values[field.name] = v),
          ),
        );

      case 'status':
        final options = meta.statuses;
        return _wrapField(
          meta,
          field,
          _dropdown(
            value: options.contains(value?.toString()) ? value.toString() : null,
            hint: 'Select stage',
            options: options,
            onChanged: (v) => setState(() => _values[field.name] = v),
          ),
        );

      case 'select':
        final options = field.options;
        final hasValue = options.contains(value?.toString());
        return _wrapField(
          meta,
          field,
          _dropdown(
            value: hasValue ? value.toString() : null,
            hint: options.isEmpty ? 'Enter a value' : 'Select…',
            options: options,
            onChanged: (v) => setState(() => _values[field.name] = v),
          ),
        );

      default:
        return _wrapField(
          meta,
          field,
          TextField(
            controller: _controllers[field.name],
            decoration: _inputDecoration().copyWith(
              hintText: field.name == meta.titleField
                  ? 'A clear, outcome-oriented title'
                  : field.name == meta.idField && meta.idField == meta.titleField
                      ? 'Short name (the ID is added automatically)'
                      : 'Add ${field.name.toLowerCase()}…',
            ),
            onChanged: (v) => _values[field.name] = v,
          ),
        );
    }
  }

  Widget _dropdown({
    required String? value,
    required String hint,
    required List<String> options,
    required ValueChanged<String?> onChanged,
    Map<String, String>? labels,
    bool allowCustom = false,
    String? customValue,
    ValueChanged<String>? onCustom,
  }) {
    if (allowCustom) {
      final controller = TextEditingController(text: customValue ?? '');
      return TextField(
        controller: controller,
        decoration: _inputDecoration().copyWith(hintText: hint),
        onChanged: onCustom,
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          hint: Text(hint, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
          icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.muted),
          style: const TextStyle(fontSize: 12.5, color: AppColors.ink),
          items: options
              .map((option) => DropdownMenuItem<String>(
                    value: option,
                    child: Text(
                      labels?[option] ?? option,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Future<String?> _promptText(String title) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Value'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Add')),
        ],
      ),
    );
  }
}
