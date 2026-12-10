List<String> stringList(dynamic value) {
  if (value == null) return const [];
  if (value is List) return value.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
  final s = value.toString().trim();
  if (s.isEmpty) return const [];
  return s.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
}

String cleanTitle(String value) {
  final idx = value.indexOf('·');
  if (idx > 0 && idx < 20) return value.substring(idx + 1).trim();
  return value;
}

class UserModel {
  final Map<String, dynamic> raw;

  const UserModel({required this.raw});

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      UserModel(raw: Map<String, dynamic>.from(json));

  String get id => raw['id']?.toString() ?? raw['User ID']?.toString() ?? '';
  String get name => raw['Name']?.toString() ?? 'User';
  String get email => raw['Email']?.toString() ?? '';
  String get designation => raw['Designation']?.toString() ?? '';
  String get businessUnit => raw['Business Unit']?.toString() ?? '';
  String get location => raw['Location']?.toString() ?? '';
  String get account => raw['Account / Project']?.toString() ?? '';
  String get department => raw['Department / Practice']?.toString() ?? '';
  String get manager => raw['Manager']?.toString() ?? '';
  String get employeeId => raw['Employee ID']?.toString() ?? '';
  List<String> get roles => stringList(raw['Application Roles']);
  List<String> get skills => stringList(raw['Skills / Expertise']);
  List<String> get interests => stringList(raw['Areas of Interest']);
  List<String> get notificationPrefs => stringList(raw['Notification Preference']);
  bool get isAdmin => roles.contains('Administrator');

  UserModel copyWith(Map<String, dynamic> patch) =>
      UserModel(raw: {...raw, ...patch});
}

class LookupOption {
  final String id;
  final String label;
  final String value;

  const LookupOption({required this.id, required this.label, required this.value});

  factory LookupOption.fromJson(Map<String, dynamic> json) => LookupOption(
        id: json['id']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        value: json['value']?.toString() ?? json['label']?.toString() ?? '',
      );
}

class FieldSpec {
  final String name;
  final String type;
  final String desc;
  final String control;
  final List<String> options;
  final String? lookup;

  const FieldSpec({
    required this.name,
    required this.type,
    required this.desc,
    required this.control,
    required this.options,
    this.lookup,
  });

  factory FieldSpec.fromJson(Map<String, dynamic> json) => FieldSpec(
        name: json['name']?.toString() ?? '',
        type: json['type']?.toString() ?? 'Text',
        desc: json['desc']?.toString() ?? '',
        control: json['control']?.toString() ?? 'text',
        options: stringList(json['options']),
        lookup: json['lookup']?.toString(),
      );

  bool get isWide =>
      control == 'textarea' ||
      control == 'chips' ||
      control == 'files' ||
      control == 'lookup' ||
      type.toLowerCase().contains('rating');

  bool get isEditable => control != 'readonly';
}

class CollectionMeta {
  final String key;
  final String label;
  final String area;
  final String icon;
  final int moduleNum;
  final String idPrefix;
  final String idField;
  final String titleField;
  final String? ownerField;
  final String? subtitleField;
  final String? statusField;
  final List<String> statuses;
  final List<String> required;
  final List<String> search;
  final List<String> filters;
  final List<String> columns;
  final List<String> computed;
  final bool readOnly;
  final List<FieldSpec> fields;
  final Map<String, List<LookupOption>> lookupOptions;

  const CollectionMeta({
    required this.key,
    required this.label,
    required this.area,
    required this.icon,
    required this.moduleNum,
    required this.idPrefix,
    required this.idField,
    required this.titleField,
    required this.ownerField,
    required this.subtitleField,
    required this.statusField,
    required this.statuses,
    required this.required,
    required this.search,
    required this.filters,
    required this.columns,
    required this.computed,
    required this.readOnly,
    required this.fields,
    required this.lookupOptions,
  });

  factory CollectionMeta.fromJson(Map<String, dynamic> json) {
    final lookupRaw = json['lookup_options'];
    final lookups = <String, List<LookupOption>>{};
    if (lookupRaw is Map) {
      lookupRaw.forEach((key, value) {
        if (value is List) {
          lookups[key.toString()] = value
              .whereType<Map>()
              .map((e) => LookupOption.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      });
    }
    return CollectionMeta(
      key: json['key']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      area: json['area']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'file',
      moduleNum: int.tryParse(json['module_num']?.toString() ?? '') ?? 0,
      idPrefix: json['id_prefix']?.toString() ?? '',
      idField: json['id_field']?.toString() ?? 'id',
      titleField: json['title_field']?.toString() ?? 'Name',
      ownerField: json['owner_field']?.toString(),
      subtitleField: json['subtitle_field']?.toString(),
      statusField: json['status_field']?.toString(),
      statuses: stringList(json['statuses']),
      required: stringList(json['required']),
      search: stringList(json['search']),
      filters: stringList(json['filters']),
      columns: stringList(json['columns']),
      computed: stringList(json['computed']),
      readOnly: json['read_only'] == true,
      fields: (json['fields'] as List? ?? [])
          .whereType<Map>()
          .map((e) => FieldSpec.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      lookupOptions: lookups,
    );
  }

  FieldSpec? fieldByName(String name) {
    for (final f in fields) {
      if (f.name == name) return f;
    }
    return null;
  }

  String titleOf(RecordModel rec) {
    final raw = rec.data['_display_title'] ?? rec.data[titleField] ?? rec.id;
    return cleanTitle(raw.toString());
  }

  String? statusOf(RecordModel rec) {
    if (statusField == null) return null;
    final value = rec.data[statusField];
    if (value == null || value.toString().isEmpty) return null;
    return value.toString();
  }

  String? ownerOf(RecordModel rec) {
    if (ownerField == null) return null;
    final value = rec.data[ownerField];
    if (value == null || value.toString().isEmpty) return null;
    return value.toString();
  }

  String? subtitleOf(RecordModel rec) {
    if (subtitleField == null) return null;
    final value = rec.data[subtitleField];
    if (value == null || value.toString().isEmpty) return null;
    return value.toString();
  }

  List<FieldSpec> editableFields() =>
      fields.where((f) => f.isEditable && f.name != idField).toList();
}

class RecordModel {
  final String collection;
  final String id;
  final Map<String, dynamic> data;

  const RecordModel({required this.collection, required this.id, required this.data});

  factory RecordModel.fromJson(String collection, Map<String, dynamic> json) {
    return RecordModel(
      collection: collection,
      id: json['id']?.toString() ?? '',
      data: Map<String, dynamic>.from(json),
    );
  }

  dynamic operator [](String key) => data[key];

  String? get updatedAt => data['updatedAt']?.toString();

  List<Map<String, dynamic>> get comments {
    final raw = data['comments'];
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }

  Map<String, dynamic> toJson() => data;
}

class PagedRecords {
  final List<RecordModel> items;
  final int total;
  final int limit;
  final int offset;

  const PagedRecords({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory PagedRecords.fromJson(String collection, Map<String, dynamic> json) {
    final items = (json['items'] as List? ?? [])
        .whereType<Map>()
        .map((e) => RecordModel.fromJson(collection, Map<String, dynamic>.from(e)))
        .toList();
    return PagedRecords(
      items: items,
      total: int.tryParse(json['total']?.toString() ?? '') ?? items.length,
      limit: int.tryParse(json['limit']?.toString() ?? '') ?? items.length,
      offset: int.tryParse(json['offset']?.toString() ?? '') ?? 0,
    );
  }

  bool get hasMore => offset + items.length < total;
}

class ModuleScreen {
  final String slug;
  final String label;
  final String? collection;
  final String area;
  final String icon;
  final String? view;
  final int recordCount;

  const ModuleScreen({
    required this.slug,
    required this.label,
    required this.collection,
    required this.area,
    required this.icon,
    required this.view,
    required this.recordCount,
  });

  factory ModuleScreen.fromJson(Map<String, dynamic> json) => ModuleScreen(
        slug: json['slug']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        collection: json['collection']?.toString(),
        area: json['area']?.toString() ?? '',
        icon: json['icon']?.toString() ?? 'file',
        view: json['view']?.toString(),
        recordCount: int.tryParse(json['record_count']?.toString() ?? '') ?? 0,
      );
}

class CoachSuggestion {
  final String key;
  final String label;
  final String text;

  const CoachSuggestion({required this.key, required this.label, required this.text});

  factory CoachSuggestion.fromJson(Map<String, dynamic> json) => CoachSuggestion(
        key: json['key']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        text: json['text']?.toString() ?? '',
      );
}

class CoachResult {
  final String input;
  final List<CoachSuggestion> suggestions;
  final String model;
  final String generatedAt;
  final String notice;

  const CoachResult({
    required this.input,
    required this.suggestions,
    required this.model,
    required this.generatedAt,
    required this.notice,
  });

  factory CoachResult.fromJson(Map<String, dynamic> json) => CoachResult(
        input: json['input']?.toString() ?? '',
        suggestions: (json['suggestions'] as List? ?? [])
            .whereType<Map>()
            .map((e) => CoachSuggestion.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        model: json['model']?.toString() ?? '',
        generatedAt: json['generated_at']?.toString() ?? '',
        notice: json['notice']?.toString() ?? '',
      );

  String? textFor(String key) {
    for (final s in suggestions) {
      if (s.key == key) return s.text;
    }
    return null;
  }
}

class SimilarMatch {
  final RecordModel record;
  final int score;
  final List<String> common;

  const SimilarMatch({required this.record, required this.score, required this.common});

  factory SimilarMatch.fromJson(Map<String, dynamic> json) => SimilarMatch(
        record: RecordModel.fromJson(
          'ideas',
          Map<String, dynamic>.from(json['record'] as Map? ?? {}),
        ),
        score: int.tryParse(json['score']?.toString() ?? '') ?? 0,
        common: stringList(json['common']),
      );
}

class SimilarResult {
  final RecordModel source;
  final List<SimilarMatch> matches;
  final String notice;

  const SimilarResult({required this.source, required this.matches, required this.notice});

  factory SimilarResult.fromJson(Map<String, dynamic> json) => SimilarResult(
        source: RecordModel.fromJson(
          'ideas',
          Map<String, dynamic>.from(json['source'] as Map? ?? {}),
        ),
        matches: (json['matches'] as List? ?? [])
            .whereType<Map>()
            .map((e) => SimilarMatch.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        notice: json['notice']?.toString() ?? '',
      );
}
