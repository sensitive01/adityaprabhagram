import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../../../theme/app_theme.dart';

// ─── Data model ──────────────────────────────────────────────────────────────

class _EnterpriseItem {
  /// Stable client-generated UUID — generated once, reused on every reopen.
  final String id;
  final String enterpriseCode;
  String enterpriseName; // mutable for "other"
  String currentlyPracticing; // "yes" | "no" | ""
  String trainingReceived; // "yes" | "no" | ""
  String skillLevel; // "low" | "medium" | "high" | ""
  String needTraining; // "yes" | "no" | ""
  String priorityLevel; // "high" | "medium" | "low" | ""
  List<String> preferredTrainingAreas; // list of area codes
  String otherSpecify; // free text for "other" enterprise name
  String otherTrainingAreaText; // free text for "other" preferred training area
  String otherTopic1;
  String otherTopic2;
  String specificDetails; // specific crop/livestock name(s)

  _EnterpriseItem({
    required this.id,
    required this.enterpriseCode,
    required this.enterpriseName,
    this.currentlyPracticing = '',
    this.trainingReceived = '',
    this.skillLevel = '',
    this.needTraining = '',
    this.priorityLevel = '',
    List<String>? preferredTrainingAreas,
    this.otherSpecify = '',
    this.otherTrainingAreaText = '',
    this.otherTopic1 = '',
    this.otherTopic2 = '',
    this.specificDetails = '',
  }) : preferredTrainingAreas = preferredTrainingAreas ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'enterprise_code': enterpriseCode,
    'enterprise_name': enterpriseName,
    'currently_practicing': currentlyPracticing,
    'training_received': trainingReceived,
    'skill_level': skillLevel,
    'need_training': needTraining,
    'priority_level': priorityLevel,
    'preferred_training_areas': preferredTrainingAreas,
    'other_specify': otherSpecify,
    'other_training_area_text': otherTrainingAreaText,
    'other_topic_1': otherTopic1,
    'other_topic_2': otherTopic2,
    'specific_details': specificDetails,
  };

  factory _EnterpriseItem.fromJson(Map<String, dynamic> json) {
    final persistedId = (json['id'] as String?)?.trim() ?? '';
    final areas = json['preferred_training_areas'];
    List<String> areaList = [];
    if (areas is List) {
      areaList = areas
          .map((e) => e?.toString() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return _EnterpriseItem(
      id: persistedId.isNotEmpty ? persistedId : const Uuid().v4(),
      enterpriseCode: (json['enterprise_code'] as String?) ?? '',
      enterpriseName: (json['enterprise_name'] as String?) ?? '',
      currentlyPracticing: (json['currently_practicing'] as String?) ?? '',
      trainingReceived: (json['training_received'] as String?) ?? '',
      skillLevel: (json['skill_level'] as String?) ?? '',
      needTraining: (json['need_training'] as String?) ?? '',
      priorityLevel: (json['priority_level'] as String?) ?? '',
      preferredTrainingAreas: areaList,
      otherSpecify: (json['other_specify'] as String?) ?? '',
      otherTrainingAreaText:
          (json['other_training_area_text'] as String?) ?? '',
      otherTopic1: (json['other_topic_1'] as String?) ?? '',
      otherTopic2: (json['other_topic_2'] as String?) ?? '',
      specificDetails: (json['specific_details'] as String?) ?? '',
    );
  }
}

// ─── Fixed enterprise definitions ────────────────────────────────────────────

const List<Map<String, dynamic>> _kFixedEnterprises = [
  {
    'code': 'crop_production',
    'name': 'Crop Production',
    'training_areas': [
      {'code': 'improved_seeds', 'label': 'Improved seeds'},
      {'code': 'ipm', 'label': 'IPM'},
      {'code': 'inm', 'label': 'INM'},
      {'code': 'water_management', 'label': 'Water management'},
    ],
  },
  {
    'code': 'horticulture',
    'name': 'Horticulture',
    'training_areas': [
      {'code': 'nursery', 'label': 'Nursery'},
      {'code': 'pruning', 'label': 'Pruning'},
      {'code': 'pest_management', 'label': 'Pest management'},
    ],
  },
  {
    'code': 'livestock',
    'name': 'Livestock (Dairy/Meat)',
    'training_areas': [
      {'code': 'breed_mgmt', 'label': 'Breed mgmt'},
      {'code': 'feeding', 'label': 'Feeding'},
      {'code': 'health_care', 'label': 'Health care'},
    ],
  },
  {
    'code': 'piggery',
    'name': 'Piggery',
    'training_areas': [
      {'code': 'breed', 'label': 'Breed'},
      {'code': 'feed', 'label': 'Feed'},
      {'code': 'disease_control', 'label': 'Disease control'},
    ],
  },
  {
    'code': 'poultry',
    'name': 'Poultry',
    'training_areas': [
      {'code': 'backyard', 'label': 'Backyard'},
      {'code': 'vaccination', 'label': 'Vaccination'},
      {'code': 'housing', 'label': 'Housing'},
    ],
  },
  {
    'code': 'fishery',
    'name': 'Fishery',
    'training_areas': [
      {'code': 'pond_mgmt', 'label': 'Pond mgmt'},
      {'code': 'feeding_fish', 'label': 'Feeding'},
      {'code': 'stocking', 'label': 'Stocking'},
    ],
  },
  {
    'code': 'beekeeping',
    'name': 'Beekeeping',
    'training_areas': [
      {'code': 'hive_mgmt', 'label': 'Hive mgmt'},
      {'code': 'honey_extraction', 'label': 'Honey extraction'},
    ],
  },
  {
    'code': 'mushroom',
    'name': 'Mushroom',
    'training_areas': [
      {'code': 'spawn', 'label': 'Spawn'},
      {'code': 'cultivation', 'label': 'Cultivation'},
      {'code': 'marketing_mushroom', 'label': 'Marketing'},
    ],
  },
  {
    'code': 'food_processing',
    'name': 'Food Processing',
    'training_areas': [
      {'code': 'value_addition', 'label': 'Value addition'},
      {'code': 'packaging', 'label': 'Packaging'},
    ],
  },
  {
    'code': 'marketing_business',
    'name': 'Marketing & Business',
    'training_areas': [
      {'code': 'pricing', 'label': 'Pricing'},
      {'code': 'branding', 'label': 'Branding'},
      {'code': 'digital_sales', 'label': 'Digital sales'},
    ],
  },
  {
    'code': 'other',
    'name': 'Others 1 (specify)',
    'training_areas': <Map<String, dynamic>>[],
  },
  {
    'code': 'other_2',
    'name': 'Others 2 (specify)',
    'training_areas': <Map<String, dynamic>>[],
  },
];

// ─── Widget ───────────────────────────────────────────────────────────────────

/// P2 — Enterprise-wise Training Needs Assessment.
///
/// Shows 11 fixed enterprise accordion cards. One expanded at a time.
/// Stores the complete matrix under "P2-TRAINING-NEEDS" via [onAnswer].
const String kSectionUTrainingExtrasKey = 'U-TRAINING-EXTRAS';

class P2TrainingNeedsSectionWidget extends StatefulWidget {
  /// Current value of `_answers['P2-TRAINING-NEEDS']`.
  final dynamic answer;

  /// Called whenever any enterprise item changes.
  final ValueChanged<dynamic> onAnswer;

  final bool isReadOnly;

  /// Optional set of enterprise codes automatically identified as practiced
  /// from Section D (cropping/enterprises), Section E (livestock), and Section I (processing).
  final Set<String>? practicingEnterprises;

  /// Optional full answers map (used for Section B1 member linkage & U-TRAINING-EXTRAS).
  final Map<String, dynamic>? allAnswers;

  /// Optional callback to persist auxiliary Section U keys (e.g. U-TRAINING-EXTRAS).
  final void Function(String key, dynamic value)? onSaveKey;

  const P2TrainingNeedsSectionWidget({
    super.key,
    required this.answer,
    required this.onAnswer,
    this.isReadOnly = false,
    this.practicingEnterprises,
    this.allAnswers,
    this.onSaveKey,
  });

  @override
  State<P2TrainingNeedsSectionWidget> createState() =>
      _P2TrainingNeedsSectionWidgetState();
}

class _P2TrainingNeedsSectionWidgetState
    extends State<P2TrainingNeedsSectionWidget> {
  late List<_EnterpriseItem> _items;
  int? _expandedIndex; // null = all collapsed

  // Text controllers for free-text fields
  final Map<String, TextEditingController> _controllers = {};

  // ── U1, U3–U11 Extras State ────────────────────────────────────────────────
  bool? _receivedPastTraining;
  final List<Map<String, dynamic>> _pastTrainings = [];
  final Set<String> _preferredTrainingModes = {};
  final Set<String> _trainingBarriers = {};
  bool? _householdWillingToTrain;
  final Set<String> _willingMemberIds = {};

  bool? _interestedInStartup;
  String? _preferredStartupActivity;
  String? _ownershipModel;
  final Set<String> _startupSupportRequired = {};
  bool? _willingToInvestOwnFunds;
  String? _investmentBudgetBracket;

  @override
  void initState() {
    super.initState();
    _items = _buildInitialItems();
    _initControllers();
    _loadExtras();
  }

  void _loadExtras() {
    final raw = widget.allAnswers?[kSectionUTrainingExtrasKey];
    Map<String, dynamic> data = {};
    if (raw is Map) {
      data = Map<String, dynamic>.from(raw);
    } else if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) data = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }

    _receivedPastTraining = data['received_past_training'] as bool?;
    _pastTrainings.clear();
    if (data['past_trainings'] is List) {
      for (final t in data['past_trainings']) {
        if (t is Map) _pastTrainings.add(Map<String, dynamic>.from(t));
      }
    }
    _preferredTrainingModes.clear();
    if (data['preferred_training_modes'] is List) {
      _preferredTrainingModes.addAll((data['preferred_training_modes'] as List).map((e) => e.toString()));
    }
    _trainingBarriers.clear();
    if (data['training_barriers'] is List) {
      _trainingBarriers.addAll((data['training_barriers'] as List).map((e) => e.toString()));
    }
    _householdWillingToTrain = data['household_willing_to_train'] as bool?;
    _willingMemberIds.clear();
    if (data['willing_member_ids'] is List) {
      _willingMemberIds.addAll((data['willing_member_ids'] as List).map((e) => e.toString()));
    }
    _interestedInStartup = data['interested_in_startup'] as bool?;
    _preferredStartupActivity = data['preferred_startup_activity'] as String?;
    _ownershipModel = data['ownership_model'] as String?;
    _startupSupportRequired.clear();
    if (data['startup_support_required'] is List) {
      _startupSupportRequired.addAll((data['startup_support_required'] as List).map((e) => e.toString()));
    }
    _willingToInvestOwnFunds = data['willing_to_invest_own_funds'] as bool?;
    _investmentBudgetBracket = data['investment_budget_bracket'] as String?;
  }

  void _notifyExtras() {
    if (widget.isReadOnly) return;
    final payload = {
      'received_past_training': _receivedPastTraining,
      'past_trainings': _pastTrainings,
      'preferred_training_modes': _preferredTrainingModes.toList(),
      'training_barriers': _trainingBarriers.toList(),
      'household_willing_to_train': _householdWillingToTrain,
      'willing_member_ids': _willingMemberIds.toList(),
      'interested_in_startup': _interestedInStartup,
      'preferred_startup_activity': _preferredStartupActivity,
      'ownership_model': _ownershipModel,
      'startup_support_required': _startupSupportRequired.toList(),
      'willing_to_invest_own_funds': _willingToInvestOwnFunds,
      'investment_budget_bracket': _investmentBudgetBracket,
    };
    widget.onSaveKey?.call(kSectionUTrainingExtrasKey, payload);
    if (widget.allAnswers != null) {
      widget.allAnswers![kSectionUTrainingExtrasKey] = payload;
    }
  }

  List<Map<String, String>> _getHouseholdMembers() {
    final raw = widget.allAnswers?['b1_members'];
    final list = <Map<String, String>>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          final id = item['member_id']?.toString() ?? '';
          final name = item['member_name']?.toString() ?? '';
          if (id.isNotEmpty) {
            list.add({'id': id, 'label': name.isNotEmpty ? '$id – $name' : id});
          }
        }
      }
    }
    return list;
  }

  @override
  void didUpdateWidget(P2TrainingNeedsSectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.answer != widget.answer ||
        oldWidget.practicingEnterprises != widget.practicingEnterprises) {
      final newItems = _buildInitialItems();
      for (int i = 0; i < _items.length && i < newItems.length; i++) {
        final newItem = newItems[i];
        if (oldWidget.answer != widget.answer) {
          _items[i].currentlyPracticing = newItem.currentlyPracticing;
          _items[i].trainingReceived = newItem.trainingReceived;
          _items[i].skillLevel = newItem.skillLevel;
          _items[i].needTraining = newItem.needTraining;
          _items[i].priorityLevel = newItem.priorityLevel;
          _items[i].preferredTrainingAreas = newItem.preferredTrainingAreas;
          _items[i].otherSpecify = newItem.otherSpecify;
          _items[i].otherTrainingAreaText = newItem.otherTrainingAreaText;
          _items[i].specificDetails = newItem.specificDetails;
          if (_items[i].enterpriseCode.startsWith('other')) {
            _items[i].enterpriseName = newItem.enterpriseName;
          }
        } else if (_items[i].currentlyPracticing.isEmpty &&
            newItem.currentlyPracticing.isNotEmpty) {
          _items[i].currentlyPracticing = newItem.currentlyPracticing;
        }
        _syncControllers(_items[i]);
      }
    }
  }

  /// Builds the initial list of enterprise items, merging saved data if available.
  List<_EnterpriseItem> _buildInitialItems() {
    final Map<String, _EnterpriseItem> savedByCode = {};
    final raw = widget.answer;
    if (raw != null) {
      List<dynamic>? list;
      if (raw is List) {
        list = raw;
      } else if (raw is String && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is List) list = decoded;
        } catch (_) {}
      }
      if (list != null) {
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            final parsed = _EnterpriseItem.fromJson(item);
            if (parsed.enterpriseCode.isNotEmpty) {
              savedByCode[parsed.enterpriseCode] = parsed;
            }
          }
        }
      }
    }

    return _kFixedEnterprises.map((def) {
      final code = def['code'] as String;
      final defaultName = def['name'] as String;
      final isAutoPracticed =
          widget.practicingEnterprises?.contains(code) ?? false;

      if (savedByCode.containsKey(code)) {
        final existing = savedByCode[code]!;
        if (existing.currentlyPracticing.isEmpty && isAutoPracticed) {
          existing.currentlyPracticing = 'yes';
        }
        return existing;
      }
      // New item — generate a stable UUID now
      return _EnterpriseItem(
        id: const Uuid().v4(),
        enterpriseCode: code,
        enterpriseName: defaultName,
        currentlyPracticing: isAutoPracticed ? 'yes' : '',
      );
    }).toList();
  }

  void _initControllers() {
    for (final item in _items) {
      _syncControllers(item);
    }
  }

  void _syncControllers(_EnterpriseItem item) {
    final otherAreaKey = '${item.enterpriseCode}_other_area';
    _controllers.putIfAbsent(otherAreaKey, () => TextEditingController());
    if (_controllers[otherAreaKey]!.text != item.otherTrainingAreaText) {
      _controllers[otherAreaKey]!.text = item.otherTrainingAreaText;
    }
    if (item.enterpriseCode.startsWith('other')) {
      final nameKey = '${item.enterpriseCode}_enterprise_name';
      _controllers.putIfAbsent(nameKey, () => TextEditingController());
      final displayName = item.enterpriseName.startsWith('Others')
          ? ''
          : item.enterpriseName;
      if (_controllers[nameKey]!.text != displayName) {
        _controllers[nameKey]!.text = displayName;
      }
    }
    if (const ['crop_production', 'horticulture', 'livestock']
        .contains(item.enterpriseCode)) {
      final specKey = '${item.enterpriseCode}_specific_details';
      _controllers.putIfAbsent(specKey, () => TextEditingController());
      if (_controllers[specKey]!.text != item.specificDetails) {
        _controllers[specKey]!.text = item.specificDetails;
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _notifyChange() {
    widget.onAnswer(_items.map((e) => e.toJson()).toList());
  }

  void _updateItem(int index, void Function(_EnterpriseItem) updater) {
    setState(() {
      updater(_items[index]);
    });
    _notifyChange();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Section U: Skill-Based Need Assessment & Training',
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A2B4A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'For each enterprise, please provide the following information.',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
        // U1: Past Training History (Last 5 Years)
        _buildU1PastTrainingCard(),
        const SizedBox(height: 14),
        // U2: Enterprise cards
        Text(
          'U2. Enterprise-Wise Skill & Training Needs Matrix',
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1A2B4A),
          ),
        ),
        const SizedBox(height: 8),
        ...List.generate(_items.length, (i) => _buildEnterpriseCard(i)),
        const SizedBox(height: 14),
        // U3–U5: Training Preferences & Barriers
        _buildU3toU5Card(),
        const SizedBox(height: 14),
        // U6–U11: Enterprise Startup & Investment
        _buildU6toU11Card(),
      ],
    );
  }

  Widget _buildEnterpriseCard(int index) {
    final item = _items[index];
    final isExpanded = _expandedIndex == index;
    final def = _kFixedEnterprises[index];
    final trainingAreas = (def['training_areas'] as List)
        .cast<Map<String, dynamic>>();
    final isOther = item.enterpriseCode.startsWith('other');

    // Display name
    final displayName =
        isOther &&
            item.enterpriseName.isNotEmpty &&
            !item.enterpriseName.startsWith('Others')
        ? item.enterpriseName
        : def['name'] as String;

    // Number badge color
    final badgeColors = [
      const Color(0xFF4CAF50),
      const Color(0xFF2196F3),
      const Color(0xFFFF9800),
      const Color(0xFF9C27B0),
      const Color(0xFFE91E63),
      const Color(0xFF00BCD4),
      const Color(0xFF795548),
      const Color(0xFF607D8B),
      const Color(0xFFFF5722),
      const Color(0xFF3F51B5),
      const Color(0xFF9E9E9E),
    ];
    final badgeColor = badgeColors[index % badgeColors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isExpanded ? AppTheme.primary : const Color(0xFFE2E8F0),
          width: isExpanded ? 1.5 : 1,
        ),
        boxShadow: isExpanded
            ? [
                BoxShadow(
                  color: AppTheme.primary.withAlpha(25),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          // Header row (tap to expand/collapse)
          InkWell(
            onTap: () {
              setState(() {
                _expandedIndex = isExpanded ? null : index;
              });
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            displayName,
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A2B4A),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (widget.practicingEnterprises?.contains(item.enterpriseCode) == true) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFA5D6A7)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 11,
                                  color: Color(0xFF2E7D32),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'Practiced',
                                  style: GoogleFonts.manrope(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF2E7D32),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (item.enterpriseCode == 'livestock' &&
                            widget.allAnswers?['E-LIVESTOCK-MGMT'] is Map &&
                            (widget.allAnswers!['E-LIVESTOCK-MGMT']
                                    as Map)['interested_health_training'] ==
                                true) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryContainer.withAlpha(80),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              () {
                                final mId =
                                    (widget.allAnswers!['E-LIVESTOCK-MGMT']
                                                as Map)['interested_training_member_id']
                                            ?.toString() ??
                                        '';
                                return mId.isNotEmpty
                                    ? 'E9: $mId'
                                    : 'E9 Linked';
                              }(),
                              style: GoogleFonts.manrope(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF6B7280),
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          // Expanded content
          if (isExpanded) ...[
            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // "Other" enterprise name field
                  if (isOther) ...[
                    _buildLabel('Enterprise name (specify)'),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller:
                          _controllers['${item.enterpriseCode}_enterprise_name']!,
                      hint: 'Enter enterprise name',
                      onChanged: (v) {
                        _updateItem(index, (it) {
                          it.enterpriseName = v.trim().isEmpty
                              ? 'Others (specify)'
                              : v.trim();
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                  ],
                  // Currently practicing
                  _buildLabel('Currently practicing this enterprise?'),
                  const SizedBox(height: 8),
                  _buildYesNoRow(
                    value: item.currentlyPracticing,
                    onChanged: (v) =>
                        _updateItem(index, (it) => it.currentlyPracticing = v),
                  ),
                  if (const ['crop_production', 'horticulture', 'livestock']
                          .contains(item.enterpriseCode) &&
                      item.currentlyPracticing == 'yes') ...[
                    const SizedBox(height: 12),
                    _buildLabel(
                      item.enterpriseCode == 'livestock'
                          ? 'Specific livestock species / breed(s)'
                          : 'Specific crop(s) grown',
                    ),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: _controllers[
                          '${item.enterpriseCode}_specific_details']!,
                      hint: item.enterpriseCode == 'livestock'
                          ? 'e.g. Dairy cow, backyard poultry, goat...'
                          : 'e.g. Paddy, maize, ginger, mandarin...',
                      onChanged: (v) => _updateItem(
                        index,
                        (it) => it.specificDetails = v.trim(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  // Training received
                  _buildLabel('Have you received any training?'),
                  const SizedBox(height: 8),
                  _buildYesNoRow(
                    value: item.trainingReceived,
                    onChanged: (v) =>
                        _updateItem(index, (it) => it.trainingReceived = v),
                  ),
                  const SizedBox(height: 14),
                  // Skill level
                  _buildLabel('Your skill level'),
                  const SizedBox(height: 8),
                  _buildThreeOptionRow(
                    options: const ['Low', 'Medium', 'High'],
                    values: const ['low', 'medium', 'high'],
                    selected: item.skillLevel,
                    onChanged: (v) =>
                        _updateItem(index, (it) => it.skillLevel = v),
                  ),
                  const SizedBox(height: 14),
                  // Need training
                  _buildLabel('Do you need training?'),
                  const SizedBox(height: 8),
                  _buildYesNoRow(
                    value: item.needTraining,
                    onChanged: (v) =>
                        _updateItem(index, (it) => it.needTraining = v),
                  ),
                  const SizedBox(height: 14),
                  // Priority level
                  _buildLabel('Priority level'),
                  const SizedBox(height: 8),
                  _buildThreeOptionRow(
                    options: const ['High', 'Medium', 'Low'],
                    values: const ['high', 'medium', 'low'],
                    selected: item.priorityLevel,
                    onChanged: (v) =>
                        _updateItem(index, (it) => it.priorityLevel = v),
                  ),
                  const SizedBox(height: 14),
                  // Preferred training areas
                  _buildLabel(
                    'Preferred training area (select all that apply)',
                  ),
                  const SizedBox(height: 8),
                  if (isOther) ...[
                    // Free text for "other" enterprise
                    _buildTextField(
                      controller:
                          _controllers['${item.enterpriseCode}_other_area']!,
                      hint: 'Enter preferred training area(s)',
                      onChanged: (v) {
                        _updateItem(
                          index,
                          (it) => it.otherTrainingAreaText = v,
                        );
                      },
                    ),
                  ] else ...[
                    // Multi-select checkboxes
                    ...trainingAreas.map((area) {
                      final areaCode = area['code'] as String;
                      final areaLabel = area['label'] as String;
                      final isChecked = item.preferredTrainingAreas.contains(
                        areaCode,
                      );
                      return _buildCheckboxRow(
                        label: areaLabel,
                        checked: isChecked,
                        onChanged: widget.isReadOnly
                            ? null
                            : (checked) {
                                _updateItem(index, (it) {
                                  if (checked == true) {
                                    if (!it.preferredTrainingAreas.contains(
                                      areaCode,
                                    )) {
                                      it.preferredTrainingAreas = [
                                        ...it.preferredTrainingAreas,
                                        areaCode,
                                      ];
                                    }
                                  } else {
                                    it.preferredTrainingAreas = it
                                        .preferredTrainingAreas
                                        .where((c) => c != areaCode)
                                        .toList();
                                  }
                                });
                              },
                      );
                    }),
                    const SizedBox(height: 10),
                    _buildLabel('Additional training topics (optional)'),
                    const SizedBox(height: 6),
                    TextFormField(
                      initialValue: item.otherTopic1,
                      readOnly: widget.isReadOnly,
                      decoration: const InputDecoration(
                        hintText: 'Other training topic 1',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) =>
                          _updateItem(index, (it) => it.otherTopic1 = v),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: item.otherTopic2,
                      readOnly: widget.isReadOnly,
                      decoration: const InputDecoration(
                        hintText: 'Other training topic 2',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) =>
                          _updateItem(index, (it) => it.otherTopic2 = v),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF374151),
      ),
    );
  }

  Widget _buildYesNoRow({
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return Row(
      children: [
        _buildRadioOption(
          label: 'Yes',
          selected: value == 'yes',
          onTap: widget.isReadOnly ? null : () => onChanged('yes'),
        ),
        const SizedBox(width: 16),
        _buildRadioOption(
          label: 'No',
          selected: value == 'no',
          onTap: widget.isReadOnly ? null : () => onChanged('no'),
        ),
      ],
    );
  }

  Widget _buildThreeOptionRow({
    required List<String> options,
    required List<String> values,
    required String selected,
    required ValueChanged<String> onChanged,
  }) {
    return Row(
      children: List.generate(options.length, (i) {
        return Padding(
          padding: EdgeInsets.only(right: i < options.length - 1 ? 16 : 0),
          child: _buildRadioOption(
            label: options[i],
            selected: selected == values[i],
            onTap: widget.isReadOnly ? null : () => onChanged(values[i]),
          ),
        );
      }),
    );
  }

  Widget _buildRadioOption({
    required String label,
    required bool selected,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppTheme.primary : const Color(0xFFD1D5DB),
                width: 2,
              ),
            ),
            child: selected
                ? Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.primary,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 13,
              color: selected ? AppTheme.primary : const Color(0xFF374151),
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxRow({
    required String label,
    required bool checked,
    ValueChanged<bool?>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged(!checked),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: checked ? AppTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: checked ? AppTheme.primary : const Color(0xFFD1D5DB),
                  width: 2,
                ),
              ),
              child: checked
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 13,
                color: const Color(0xFF374151),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required ValueChanged<String> onChanged,
  }) {
    return TextField(
      controller: controller,
      readOnly: widget.isReadOnly,
      onChanged: onChanged,
      style: GoogleFonts.manrope(fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.manrope(
          fontSize: 13,
          color: const Color(0xFF9CA3AF),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppTheme.primary),
        ),
        isDense: true,
      ),
    );
  }

  Widget _buildU1PastTrainingCard() {
    final members = _getHouseholdMembers();
    return _uCard(
      'U1. Past Training Received (Last 5 Years)',
      Icons.history_edu_outlined,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _uYesNo(
            'Has any household member received agricultural / allied training in the last 5 years?',
            _receivedPastTraining,
            (val) {
              _receivedPastTraining = val;
              if (val && _pastTrainings.isEmpty) {
                _pastTrainings.add({
                  'member_id': members.isNotEmpty ? members.first['id'] : '',
                  'topic': '',
                  'year': '',
                  'agency': 'KVK',
                });
              }
            },
          ),
          if (_receivedPastTraining == true) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Training Records:',
                  style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                if (!widget.isReadOnly)
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _pastTrainings.add({
                          'member_id': members.isNotEmpty ? members.first['id'] : '',
                          'topic': '',
                          'year': '',
                          'agency': 'KVK',
                        });
                        _notifyExtras();
                      });
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Training'),
                  ),
              ],
            ),
            ...List.generate(_pastTrainings.length, (idx) {
              final rec = _pastTrainings[idx];
              return Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (members.isNotEmpty)
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: members.any((m) => m['id'] == rec['member_id'])
                                  ? rec['member_id'] as String?
                                  : members.first['id'],
                              decoration: const InputDecoration(labelText: 'Member', isDense: true, border: OutlineInputBorder()),
                              items: members
                                  .map((m) => DropdownMenuItem(value: m['id'], child: Text(m['label']!, style: const TextStyle(fontSize: 12))))
                                  .toList(),
                              onChanged: widget.isReadOnly
                                  ? null
                                  : (v) {
                                      setState(() => rec['member_id'] = v);
                                      _notifyExtras();
                                    },
                            ),
                          ),
                        if (!widget.isReadOnly && _pastTrainings.length > 1)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                            onPressed: () => setState(() {
                              _pastTrainings.removeAt(idx);
                              _notifyExtras();
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: rec['topic']?.toString() ?? '',
                      readOnly: widget.isReadOnly,
                      decoration: const InputDecoration(labelText: 'Training Topic / Skill', isDense: true, border: OutlineInputBorder()),
                      onChanged: (v) {
                        rec['topic'] = v;
                        _notifyExtras();
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: rec['year']?.toString() ?? '',
                            readOnly: widget.isReadOnly,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Year', isDense: true, border: OutlineInputBorder()),
                            onChanged: (v) {
                              rec['year'] = v;
                              _notifyExtras();
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: ['KVK', 'Agri/Horti Dept', 'NGO', 'FPO / SHG', 'Other'].contains(rec['agency'])
                                ? rec['agency'] as String?
                                : 'KVK',
                            decoration: const InputDecoration(labelText: 'Agency', isDense: true, border: OutlineInputBorder()),
                            items: ['KVK', 'Agri/Horti Dept', 'NGO', 'FPO / SHG', 'Other']
                                .map((a) => DropdownMenuItem(value: a, child: Text(a, style: const TextStyle(fontSize: 12))))
                                .toList(),
                            onChanged: widget.isReadOnly
                                ? null
                                : (v) {
                                    setState(() => rec['agency'] = v);
                                    _notifyExtras();
                                  },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildU3toU5Card() {
    final members = _getHouseholdMembers();
    return _uCard(
      'U3–U5. Training Preferences, Barriers & Willingness',
      Icons.school_outlined,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _uMultiChips(
            'U3. Preferred training delivery mode:',
            ['Hands-on field demonstration', 'Village-level camp', 'KVK / residential training', 'Video / WhatsApp advisory', 'Exposure visit'],
            _preferredTrainingModes,
          ),
          const SizedBox(height: 12),
          _uMultiChips(
            'U4. Barriers to attending training:',
            ['Distance to training center', 'Timing / peak farm season', 'Household / childcare duties', 'Language barrier', 'Travel / opportunity cost', 'Lack of information'],
            _trainingBarriers,
          ),
          const SizedBox(height: 12),
          _uYesNo(
            'U5. Is the household willing to participate in upcoming skill trainings?',
            _householdWillingToTrain,
            (val) => _householdWillingToTrain = val,
          ),
          if (_householdWillingToTrain == true && members.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Select participating household members:',
              style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: members.map((m) {
                final id = m['id'] ?? '';
                return FilterChip(
                  label: Text(m['label'] ?? id, style: GoogleFonts.manrope(fontSize: 11)),
                  selected: _willingMemberIds.contains(id),
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: widget.isReadOnly
                      ? null
                      : (v) {
                          setState(() {
                            if (v) {
                              _willingMemberIds.add(id);
                            } else {
                              _willingMemberIds.remove(id);
                            }
                            _notifyExtras();
                          });
                        },
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildU6toU11Card() {
    return _uCard(
      'U6–U11. Enterprise Startup / Expansion & Investment',
      Icons.rocket_launch_outlined,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _uYesNo(
            'U6. Is the household interested in starting or expanding a micro-enterprise?',
            _interestedInStartup,
            (val) => _interestedInStartup = val,
          ),
          if (_interestedInStartup == true) ...[
            const SizedBox(height: 12),
            _uChoiceChips(
              'U7. Preferred enterprise activity:',
              ['Horticulture / Nursery', 'Piggery / Goatry', 'Poultry', 'Fishery', 'Beekeeping', 'Mushroom', 'Food Processing / Value Addition', 'Handloom / Handicrafts', 'Other'],
              _preferredStartupActivity,
              (v) => _preferredStartupActivity = v,
            ),
            const SizedBox(height: 12),
            _uChoiceChips(
              'U8. Preferred ownership / management model:',
              ['Individual', 'Family', 'SHG', 'Youth group', 'FPO', 'Cooperative'],
              _ownershipModel,
              (v) => _ownershipModel = v,
            ),
            const SizedBox(height: 12),
            _uMultiChips(
              'U9. Support required for enterprise:',
              ['Technical training', 'Machinery / equipment', 'Credit / working capital', 'Certification / licensing', 'Market linkage & branding'],
              _startupSupportRequired,
            ),
            const SizedBox(height: 12),
            _uYesNo(
              'U10. Willing to invest own funds as margin / contribution?',
              _willingToInvestOwnFunds,
              (val) => _willingToInvestOwnFunds = val,
            ),
            if (_willingToInvestOwnFunds == true) ...[
              const SizedBox(height: 12),
              _uChoiceChips(
                'U11. Own investment budget bracket:',
                ['< ₹10,000', '₹10,000 – ₹25,000', '₹25,000 – ₹50,000', '₹50,000 – ₹1,00,000', '> ₹1,00,000'],
                _investmentBudgetBracket,
                (v) => _investmentBudgetBracket = v,
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _uCard(String title, IconData icon, Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _uYesNo(String label, bool? value, void Function(bool) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Row(
          children: [
            ChoiceChip(
              label: const Text('Yes'),
              selected: value == true,
              selectedColor: AppTheme.primaryContainer,
              onSelected: widget.isReadOnly
                  ? null
                  : (_) {
                      setState(() => onChanged(true));
                      _notifyExtras();
                    },
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('No'),
              selected: value == false,
              selectedColor: AppTheme.primaryContainer,
              onSelected: widget.isReadOnly
                  ? null
                  : (_) {
                      setState(() => onChanged(false));
                      _notifyExtras();
                    },
            ),
          ],
        ),
      ],
    );
  }

  Widget _uMultiChips(String label, List<String> options, Set<String> target) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: options.map((opt) {
            return FilterChip(
              label: Text(opt, style: GoogleFonts.manrope(fontSize: 11)),
              selected: target.contains(opt),
              selectedColor: AppTheme.primaryContainer,
              onSelected: widget.isReadOnly
                  ? null
                  : (v) {
                      setState(() {
                        if (v) {
                          target.add(opt);
                        } else {
                          target.remove(opt);
                        }
                      });
                      _notifyExtras();
                    },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _uChoiceChips(
    String label,
    List<String> options,
    String? selected,
    void Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: options.map((opt) {
            return ChoiceChip(
              label: Text(opt, style: GoogleFonts.manrope(fontSize: 11)),
              selected: selected == opt,
              selectedColor: AppTheme.primaryContainer,
              onSelected: widget.isReadOnly
                  ? null
                  : (v) {
                      setState(() => onChanged(v ? opt : null));
                      _notifyExtras();
                    },
            );
          }).toList(),
        ),
      ],
    );
  }
}
