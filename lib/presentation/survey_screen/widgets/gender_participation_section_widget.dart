import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';
import './gender_work_distribution_section_widget.dart';
import './gender_decision_making_section_widget.dart';

/// Storage keys for Section Q in surveys.responses
const String kGenderParticipationKey = 'Q-GENDER-PARTICIPATION';
const String kGenderWomenYouthKey = 'Q3-WOMEN-YOUTH';

const List<String> _kPreferredActivities = [
  'Kitchen gardening / Vegetable cultivation',
  'Horticulture / Fruit processing',
  'Dairy / Livestock rearing',
  'Piggery / Goatry',
  'Poultry farming',
  'Fishery',
  'Beekeeping / Apiculture',
  'Mushroom cultivation',
  'Handloom / Weaving / Handicrafts',
  'Food processing / Value addition',
  'Tailoring / Beauty / Service enterprise',
  'Digital / E-commerce / Agri-services',
  'Other',
];

const List<String> _kSupportNeeded = [
  'Skill & technical training',
  'Seed / starter capital or micro-credit',
  'Equipment / machinery support',
  'Market linkage & branding',
  'SHG / FPO formation & handholding',
  'Childcare / time-saving drudgery tools',
  'Digital literacy & smartphone access',
  'Other',
];

const List<String> _kParticipationBarriers = [
  'Lack of capital / credit',
  'Lack of technical skills / training',
  'Household & childcare workload',
  'Limited mobility / transport issues',
  'Lack of market access',
  'Social / cultural restrictions',
  'Lack of land / collateral',
  'Other',
];

const List<String> _kMobilityLevels = [
  'Independently without restriction',
  'With family accompaniment',
  'Rarely / Only in emergencies',
  'Not permitted / Not able to travel',
];

class GenderParticipationSectionWidget extends StatefulWidget {
  final Map<String, dynamic> allAnswers;
  final void Function(String key, dynamic value) onSaveKey;
  final bool isReadOnly;
  final int initialPage;
  final ValueChanged<int>? onPageChanged;

  const GenderParticipationSectionWidget({
    super.key,
    required this.allAnswers,
    required this.onSaveKey,
    this.isReadOnly = false,
    this.initialPage = 0,
    this.onPageChanged,
  });

  @override
  State<GenderParticipationSectionWidget> createState() =>
      GenderParticipationSectionWidgetState();
}

class GenderParticipationSectionWidgetState
    extends State<GenderParticipationSectionWidget> {
  int _activeTab = 0; // 0: Q1 Work, 1: Q2 Decision & Mobility, 2: Q3 Women & Youth

  int get currentPage => _activeTab;

  void goToPage(int page) {
    setState(() => _activeTab = page.clamp(0, 2));
  }

  // Q2 extensions: mobility & resource control
  String? _marketMobility;
  String? _trainingMobility;
  String? _resourceControl;

  // Q3 Women & Youth state
  bool? _womenInterested;
  final Set<String> _womenActivities = {};
  final Set<String> _womenSupport = {};
  final Set<String> _womenBarriers = {};
  final Set<String> _womenMemberIds = {};

  bool? _youthInterested;
  final Set<String> _youthActivities = {};
  final Set<String> _youthSupport = {};
  final Set<String> _youthBarriers = {};
  final Set<String> _youthMemberIds = {};

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialPage.clamp(0, 2);
    _loadQ3Data();
  }

  void _loadQ3Data() {
    Map<String, dynamic> raw = {};
    final src = widget.allAnswers[kGenderParticipationKey] ??
        widget.allAnswers[kGenderWomenYouthKey];
    if (src is Map) {
      raw = Map<String, dynamic>.from(src);
    } else if (src is String && src.isNotEmpty) {
      try {
        final decoded = jsonDecode(src);
        if (decoded is Map) raw = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }

    _marketMobility = raw['women_market_mobility'] as String?;
    _trainingMobility = raw['women_training_mobility'] as String?;
    _resourceControl = raw['productive_resource_control'] as String?;

    _womenInterested = raw['women_interested'] as bool?;
    _loadSet(raw['women_activities'], _womenActivities);
    _loadSet(raw['women_support'], _womenSupport);
    _loadSet(raw['women_barriers'], _womenBarriers);
    _loadSet(raw['women_member_ids'], _womenMemberIds);

    _youthInterested = raw['youth_interested'] as bool?;
    _loadSet(raw['youth_activities'], _youthActivities);
    _loadSet(raw['youth_support'], _youthSupport);
    _loadSet(raw['youth_barriers'], _youthBarriers);
    _loadSet(raw['youth_member_ids'], _youthMemberIds);
  }

  void _loadSet(dynamic source, Set<String> target) {
    target.clear();
    if (source is List) {
      target.addAll(source.map((e) => e.toString()));
    }
  }

  void _notifyQ3Change() {
    if (widget.isReadOnly) return;
    final payload = {
      'women_market_mobility': _marketMobility,
      'women_training_mobility': _trainingMobility,
      'productive_resource_control': _resourceControl,
      'women_interested': _womenInterested,
      'women_activities': _womenActivities.toList(),
      'women_support': _womenSupport.toList(),
      'women_barriers': _womenBarriers.toList(),
      'women_member_ids': _womenMemberIds.toList(),
      'youth_interested': _youthInterested,
      'youth_activities': _youthActivities.toList(),
      'youth_support': _youthSupport.toList(),
      'youth_barriers': _youthBarriers.toList(),
      'youth_member_ids': _youthMemberIds.toList(),
    };
    widget.onSaveKey(kGenderParticipationKey, payload);
  }

  List<Map<String, String>> _getEligibleMembers({required bool isYouth}) {
    final raw = widget.allAnswers['b1_members'];
    final list = <Map<String, String>>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          final id = item['member_id']?.toString() ?? '';
          final name = item['member_name']?.toString() ?? '';
          final gender = (item['gender']?.toString() ?? '').toLowerCase();
          final age = int.tryParse(item['age']?.toString() ?? '') ?? 0;

          if (isYouth) {
            if (age >= 15 && age <= 35) {
              list.add({'id': id, 'label': '$id – $name (${age}y)'});
            }
          } else {
            if (gender.contains('female') || gender == 'f' || gender.isEmpty) {
              list.add({'id': id, 'label': '$id – $name'});
            }
          }
        }
      }
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Q Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer.withAlpha(60),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.primary.withAlpha(60)),
          ),
          child: Row(
            children: [
              const Icon(Icons.diversity_3, color: AppTheme.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Section Q: Gender, Women & Youth Participation',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Work distribution (Q1), Decision-making & mobility (Q2), Women & Youth livelihoods (Q3).',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3-Tab Sub-Navigation
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              _buildTabButton(0, 'Q1. Work'),
              const SizedBox(width: 6),
              _buildTabButton(1, 'Q2. Decisions'),
              const SizedBox(width: 6),
              _buildTabButton(2, 'Q3. Women & Youth'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (_activeTab == 0)
          GenderWorkDistributionSectionWidget(
            answer: widget.allAnswers[kGenderWorkDistributionKey],
            onAnswer: widget.isReadOnly
                ? (_) {}
                : (v) => widget.onSaveKey(kGenderWorkDistributionKey, v),
            isReadOnly: widget.isReadOnly,
          )
        else if (_activeTab == 1)
          Column(
            children: [
              GenderDecisionMakingSectionWidget(
                answer: widget.allAnswers['R-GENDER-DECISION-MAKING'],
                onAnswer: widget.isReadOnly
                    ? (_) {}
                    : (v) => widget.onSaveKey('R-GENDER-DECISION-MAKING', v),
                isReadOnly: widget.isReadOnly,
              ),
              const SizedBox(height: 16),
              _buildMobilityAndResourcesCard(),
            ],
          )
        else
          _buildQ3WomenYouthTab(),
      ],
    );
  }

  Widget _buildTabButton(int index, String label) {
    final isSel = _activeTab == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _activeTab = index);
          widget.onPageChanged?.call(index);
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: isSel ? AppTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSel ? Colors.white : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }

  bool get _hasAdultWoman {
    final raw = widget.allAnswers['b1_members'];
    if (raw is! List || raw.isEmpty) return true;
    for (final item in raw) {
      if (item is Map) {
        final gender = (item['gender']?.toString() ?? '').toLowerCase();
        final age = int.tryParse(item['age']?.toString() ?? '') ?? 18;
        if ((gender.contains('female') || gender == 'f') && age >= 18) {
          return true;
        }
      }
    }
    return false;
  }

  Widget _buildMobilityAndResourcesCard() {
    if (!_hasAdultWoman) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Q2.12–Q2.14 Women\'s Mobility & Resource Control: Not applicable (no adult woman recorded in Section B1).',
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: Colors.grey.shade700,
            ),
          ),
        ),
      );
    }
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Q2(b). Women\'s Independent Mobility & Resource Control',
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Can women travel to local markets / haats?',
              style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _kMobilityLevels.map((m) {
                return ChoiceChip(
                  label: Text(m, style: GoogleFonts.manrope(fontSize: 12)),
                  selected: _marketMobility == m,
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: widget.isReadOnly
                      ? null
                      : (v) {
                          setState(() {
                            _marketMobility = v ? m : null;
                            _notifyQ3Change();
                          });
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text(
              'Can women attend external trainings / exposure visits?',
              style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _kMobilityLevels.map((m) {
                return ChoiceChip(
                  label: Text(m, style: GoogleFonts.manrope(fontSize: 12)),
                  selected: _trainingMobility == m,
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: widget.isReadOnly
                      ? null
                      : (v) {
                          setState(() {
                            _trainingMobility = v ? m : null;
                            _notifyQ3Change();
                          });
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text(
              'Primary control over productive household resources (land, livestock, credit):',
              style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: ['Male members', 'Female members', 'Joint control'].map((c) {
                return ChoiceChip(
                  label: Text(c, style: GoogleFonts.manrope(fontSize: 12)),
                  selected: _resourceControl == c,
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: widget.isReadOnly
                      ? null
                      : (v) {
                          setState(() {
                            _resourceControl = v ? c : null;
                            _notifyQ3Change();
                          });
                        },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQ3WomenYouthTab() {
    final womenMembers = _getEligibleMembers(isYouth: false);
    final youthMembers = _getEligibleMembers(isYouth: true);

    return Column(
      children: [
        _buildGroupAspirationCard(
          title: 'Q3(a). Women\'s Livelihood Aspirations & Barriers',
          icon: Icons.woman_outlined,
          interestPrompt: 'Are women in the household interested in starting or expanding an enterprise?',
          interested: _womenInterested,
          onInterestedChanged: (val) => _womenInterested = val,
          members: womenMembers,
          selectedMembers: _womenMemberIds,
          activities: _womenActivities,
          support: _womenSupport,
          barriers: _womenBarriers,
        ),
        const SizedBox(height: 16),
        if (widget.allAnswers['D3b_enterprises'] is Map &&
            (widget.allAnswers['D3b_enterprises'] as Map).isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer.withAlpha(45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.primary.withAlpha(60)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Linked Household Enterprises (from Section D3b)',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: (widget.allAnswers['D3b_enterprises'] as Map)
                      .values
                      .whereType<Map>()
                      .map((e) => Chip(
                            label: Text(
                              '${e['enterprise'] ?? e['category']} (${e['status'] ?? ''})',
                              style: GoogleFonts.manrope(fontSize: 11),
                            ),
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        _buildGroupAspirationCard(
          title: 'Q3(b). Youth (15–35 yrs) Livelihood Aspirations & Barriers',
          icon: Icons.school_outlined,
          interestPrompt: 'Are youth in the household interested in starting or expanding an enterprise?',
          interested: _youthInterested,
          onInterestedChanged: (val) => _youthInterested = val,
          members: youthMembers,
          selectedMembers: _youthMemberIds,
          activities: _youthActivities,
          support: _youthSupport,
          barriers: _youthBarriers,
        ),
      ],
    );
  }

  Widget _buildGroupAspirationCard({
    required String title,
    required IconData icon,
    required String interestPrompt,
    required bool? interested,
    required void Function(bool) onInterestedChanged,
    required List<Map<String, String>> members,
    required Set<String> selectedMembers,
    required Set<String> activities,
    required Set<String> support,
    required Set<String> barriers,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
            Text(
              interestPrompt,
              style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Yes'),
                  selected: interested == true,
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: widget.isReadOnly
                      ? null
                      : (_) => setState(() {
                            onInterestedChanged(true);
                            _notifyQ3Change();
                          }),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('No'),
                  selected: interested == false,
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: widget.isReadOnly
                      ? null
                      : (_) => setState(() {
                            onInterestedChanged(false);
                            _notifyQ3Change();
                          }),
                ),
              ],
            ),
            if (members.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Link participating household members (from Section B1):',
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
                    selected: selectedMembers.contains(id),
                    selectedColor: AppTheme.primaryContainer,
                    onSelected: widget.isReadOnly
                        ? null
                        : (v) => setState(() {
                              if (v) {
                                selectedMembers.add(id);
                              } else {
                                selectedMembers.remove(id);
                              }
                              _notifyQ3Change();
                            }),
                  );
                }).toList(),
              ),
            ],
            if (interested == true) ...[
              const SizedBox(height: 14),
              _buildLimitedMultiChips(
                'Preferred livelihood / enterprise activities:',
                _kPreferredActivities,
                activities,
                maxCount: null,
              ),
              const SizedBox(height: 14),
              _buildLimitedMultiChips(
                'Support needed (select up to 3):',
                _kSupportNeeded,
                support,
                maxCount: 3,
              ),
            ],
            const SizedBox(height: 14),
            _buildLimitedMultiChips(
              'Key barriers to participation (select up to 3):',
              _kParticipationBarriers,
              barriers,
              maxCount: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLimitedMultiChips(
    String label,
    List<String> options,
    Set<String> target, {
    int? maxCount,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: options.map((opt) {
            final isSel = target.contains(opt);
            return FilterChip(
              label: Text(opt, style: GoogleFonts.manrope(fontSize: 11)),
              selected: isSel,
              selectedColor: AppTheme.primaryContainer,
              onSelected: widget.isReadOnly
                  ? null
                  : (val) {
                      setState(() {
                        if (val) {
                          if (maxCount == null || target.length < maxCount) {
                            target.add(opt);
                          }
                        } else {
                          target.remove(opt);
                        }
                        _notifyQ3Change();
                      });
                    },
            );
          }).toList(),
        ),
      ],
    );
  }
}
