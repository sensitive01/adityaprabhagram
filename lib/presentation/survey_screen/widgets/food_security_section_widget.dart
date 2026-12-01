import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

/// Storage key for Section T in surveys.responses
const String kFoodSecurityKey = 'T-FOOD-SECURITY';

class _FoodCategoryDef {
  final String key;
  final String label;
  final String examples;

  const _FoodCategoryDef({
    required this.key,
    required this.label,
    required this.examples,
  });
}

const List<_FoodCategoryDef> _kFoodCategories = [
  _FoodCategoryDef(key: 'cereals', label: 'Cereals', examples: 'Rice, Maize, Millets, Wheat'),
  _FoodCategoryDef(key: 'pulses', label: 'Pulses', examples: 'Beans, Peas, Lentils, Rajma'),
  _FoodCategoryDef(key: 'oilseeds', label: 'Oilseeds / edible oils', examples: 'Mustard, Sesame, Edible oil'),
  _FoodCategoryDef(key: 'vegetables', label: 'Vegetables', examples: 'Leafy greens, Potato, Tomato, Cabbage'),
  _FoodCategoryDef(key: 'fruits', label: 'Fruits', examples: 'Banana, Orange, Apple, Wild fruits'),
  _FoodCategoryDef(key: 'meat', label: 'Meat', examples: 'Pork, Beef, Mutton, Chicken'),
  _FoodCategoryDef(key: 'fish', label: 'Fish', examples: 'Fresh fish, Dried fish, River catch'),
  _FoodCategoryDef(key: 'dairy', label: 'Milk & dairy products', examples: 'Fresh milk, Curd, Butter, Cheese'),
  _FoodCategoryDef(key: 'eggs', label: 'Eggs', examples: 'Poultry eggs, Duck eggs'),
];

const List<String> _kAcquisitionSources = [
  'Mainly own production',
  'Partly own production & partly purchased',
  'Mainly purchased',
  'Obtained from forest / natural resources',
  'Received through PDS / other sources',
  'Not available / insufficient',
];

const List<String> _kConsumptionFrequencies = [
  'Daily',
  '4–6 days/week',
  '1–3 days/week',
  'Rarely',
  'Never',
];

const List<String> _kKitchenGardenCrops = [
  'Vegetables',
  'Fruits',
  'Spices / Herbs',
  'Both vegetables & fruits',
  'Other',
];

const List<String> _kKitchenGardenConstraints = [
  'Lack of water',
  'Lack of space',
  'Lack of knowledge',
  'Time constraints',
  'Lack of inputs / seeds',
  'Wildlife / domestic animal damage',
  'Other',
];

class FoodSecuritySectionWidget extends StatefulWidget {
  final dynamic answer;
  final ValueChanged<Map<String, dynamic>> onAnswer;
  final bool isReadOnly;

  const FoodSecuritySectionWidget({
    super.key,
    required this.answer,
    required this.onAnswer,
    this.isReadOnly = false,
  });

  @override
  State<FoodSecuritySectionWidget> createState() =>
      _FoodSecuritySectionWidgetState();
}

class _FoodSecuritySectionWidgetState extends State<FoodSecuritySectionWidget> {
  bool? _yearRoundFoodSufficiency;
  String? _mealsPerDay;
  final Map<String, String> _acquisitionMatrix = {};
  String? _vegetableFrequency;
  String? _fruitFrequency;
  bool? _hasKitchenGarden;
  final Set<String> _kitchenGardenCrops = {};
  bool? _usesOrganicItkInGarden;
  final Set<String> _gardenConstraints = {};

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(FoodSecuritySectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.answer != widget.answer) {
      _loadInitialData();
    }
  }

  void _loadInitialData() {
    Map<String, dynamic> raw = {};
    if (widget.answer is Map) {
      raw = Map<String, dynamic>.from(widget.answer as Map);
    } else if (widget.answer is String && (widget.answer as String).isNotEmpty) {
      try {
        final decoded = jsonDecode(widget.answer as String);
        if (decoded is Map) raw = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }

    _yearRoundFoodSufficiency = raw['year_round_sufficiency'] as bool?;
    _mealsPerDay = raw['meals_per_day'] as String?;

    _acquisitionMatrix.clear();
    final matrixRaw = raw['acquisition_matrix'];
    if (matrixRaw is Map) {
      matrixRaw.forEach((k, v) {
        if (v != null) _acquisitionMatrix[k.toString()] = v.toString();
      });
    }

    _vegetableFrequency = raw['vegetable_frequency'] as String?;
    _fruitFrequency = raw['fruit_frequency'] as String?;
    _hasKitchenGarden = raw['has_kitchen_garden'] as bool?;

    _kitchenGardenCrops.clear();
    if (raw['kitchen_garden_crops'] is List) {
      _kitchenGardenCrops.addAll(
          (raw['kitchen_garden_crops'] as List).map((e) => e.toString()));
    }

    _usesOrganicItkInGarden = raw['uses_organic_itk'] as bool?;

    _gardenConstraints.clear();
    if (raw['garden_constraints'] is List) {
      _gardenConstraints.addAll(
          (raw['garden_constraints'] as List).map((e) => e.toString()));
    }
  }

  void _notifyChange() {
    if (widget.isReadOnly) return;
    final payload = {
      'year_round_sufficiency': _yearRoundFoodSufficiency,
      'meals_per_day': _mealsPerDay,
      'acquisition_matrix': _acquisitionMatrix,
      'vegetable_frequency': _vegetableFrequency,
      'fruit_frequency': _fruitFrequency,
      'has_kitchen_garden': _hasKitchenGarden,
      'kitchen_garden_crops': _kitchenGardenCrops.toList(),
      'uses_organic_itk': _usesOrganicItkInGarden,
      'garden_constraints': _gardenConstraints.toList(),
    };
    widget.onAnswer(payload);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer.withAlpha(50),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.primary.withAlpha(60)),
          ),
          child: Row(
            children: [
              const Icon(Icons.restaurant, color: AppTheme.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'T. Food Security and Nutrition',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Household food sufficiency, 9-category acquisition sources, and kitchen nutrition garden.',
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
        const SizedBox(height: 16),

        // T1 & T2 Sufficiency & Meals
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'T1. Do you have enough food for your household throughout the year?',
                  style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Yes'),
                      selected: _yearRoundFoodSufficiency == true,
                      selectedColor: AppTheme.primaryContainer,
                      onSelected: widget.isReadOnly
                          ? null
                          : (val) {
                              setState(() {
                                _yearRoundFoodSufficiency = true;
                                _notifyChange();
                              });
                            },
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('No'),
                      selected: _yearRoundFoodSufficiency == false,
                      selectedColor: AppTheme.primaryContainer,
                      onSelected: widget.isReadOnly
                          ? null
                          : (val) {
                              setState(() {
                                _yearRoundFoodSufficiency = false;
                                _notifyChange();
                              });
                            },
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                Text(
                  'T2. How many meals does your family take per day?',
                  style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: ['One', 'Two', 'Three'].map((m) {
                    final isSel = _mealsPerDay == m;
                    return ChoiceChip(
                      label: Text(m),
                      selected: isSel,
                      selectedColor: AppTheme.primaryContainer,
                      onSelected: widget.isReadOnly
                          ? null
                          : (val) {
                              setState(() {
                                _mealsPerDay = val ? m : null;
                                _notifyChange();
                              });
                            },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // T3 9-Category Acquisition Matrix
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'T3. How does your household meet food requirements for the following categories?',
                  style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Select the primary source of acquisition for each food category.',
                  style: GoogleFonts.manrope(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 14),

                ..._kFoodCategories.map((cat) => _buildFoodCategoryRow(cat)),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // T4 & T5 Consumption Frequencies
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'T4. Do you consume vegetables regularly?',
                  style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _kConsumptionFrequencies.map((f) {
                    final isSel = _vegetableFrequency == f;
                    return ChoiceChip(
                      label: Text(f),
                      selected: isSel,
                      selectedColor: AppTheme.primaryContainer,
                      onSelected: widget.isReadOnly
                          ? null
                          : (val) {
                              setState(() {
                                _vegetableFrequency = val ? f : null;
                                _notifyChange();
                              });
                            },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),
                Text(
                  'T5. Do you consume fruits regularly?',
                  style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _kConsumptionFrequencies.map((f) {
                    final isSel = _fruitFrequency == f;
                    return ChoiceChip(
                      label: Text(f),
                      selected: isSel,
                      selectedColor: AppTheme.primaryContainer,
                      onSelected: widget.isReadOnly
                          ? null
                          : (val) {
                              setState(() {
                                _fruitFrequency = val ? f : null;
                                _notifyChange();
                              });
                            },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // T6–T9 Kitchen Garden
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'T6. Do you have a kitchen / nutrition garden at home?',
                  style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Yes'),
                      selected: _hasKitchenGarden == true,
                      selectedColor: AppTheme.primaryContainer,
                      onSelected: widget.isReadOnly
                          ? null
                          : (val) {
                              setState(() {
                                _hasKitchenGarden = true;
                                _notifyChange();
                              });
                            },
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('No'),
                      selected: _hasKitchenGarden == false,
                      selectedColor: AppTheme.primaryContainer,
                      onSelected: widget.isReadOnly
                          ? null
                          : (val) {
                              setState(() {
                                _hasKitchenGarden = false;
                                _notifyChange();
                              });
                            },
                    ),
                  ],
                ),

                if (_hasKitchenGarden == true) ...[
                  const SizedBox(height: 16),
                  Text(
                    'T7. What crops do you grow in your kitchen garden?',
                    style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _kKitchenGardenCrops.map((c) {
                      final isSel = _kitchenGardenCrops.contains(c);
                      return FilterChip(
                        label: Text(c),
                        selected: isSel,
                        selectedColor: AppTheme.primaryContainer,
                        onSelected: widget.isReadOnly
                            ? null
                            : (val) {
                                setState(() {
                                  if (val) {
                                    _kitchenGardenCrops.add(c);
                                  } else {
                                    _kitchenGardenCrops.remove(c);
                                  }
                                  _notifyChange();
                                });
                              },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),
                  Text(
                    'T8. Do you use organic / traditional (ITK) practices in your kitchen garden?',
                    style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Yes'),
                        selected: _usesOrganicItkInGarden == true,
                        selectedColor: AppTheme.primaryContainer,
                        onSelected: widget.isReadOnly
                            ? null
                            : (val) {
                                setState(() {
                                  _usesOrganicItkInGarden = true;
                                  _notifyChange();
                                });
                              },
                      ),
                      const SizedBox(width: 10),
                      ChoiceChip(
                        label: const Text('No'),
                        selected: _usesOrganicItkInGarden == false,
                        selectedColor: AppTheme.primaryContainer,
                        onSelected: widget.isReadOnly
                            ? null
                            : (val) {
                                setState(() {
                                  _usesOrganicItkInGarden = false;
                                  _notifyChange();
                                });
                              },
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  Text(
                    'T9. Main constraints in maintaining your kitchen garden',
                    style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _kKitchenGardenConstraints.map((con) {
                      final isSel = _gardenConstraints.contains(con);
                      return FilterChip(
                        label: Text(con),
                        selected: isSel,
                        selectedColor: AppTheme.primaryContainer,
                        onSelected: widget.isReadOnly
                            ? null
                            : (val) {
                                setState(() {
                                  if (val) {
                                    _gardenConstraints.add(con);
                                  } else {
                                    _gardenConstraints.remove(con);
                                  }
                                  _notifyChange();
                                });
                              },
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFoodCategoryRow(_FoodCategoryDef cat) {
    final theme = Theme.of(context);
    final currentVal = _acquisitionMatrix[cat.key];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: currentVal != null
            ? AppTheme.primaryContainer.withAlpha(30)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: currentVal != null
              ? AppTheme.primary.withAlpha(100)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                cat.label,
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '(${cat.examples})',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: currentVal,
            hint: Text(
              'Select source of requirement',
              style: GoogleFonts.manrope(fontSize: 12),
            ),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
            ),
            items: _kAcquisitionSources.map((s) {
              return DropdownMenuItem(
                value: s,
                child: Text(
                  s,
                  style: GoogleFonts.manrope(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: widget.isReadOnly
                ? null
                : (val) {
                    setState(() {
                      if (val != null) {
                        _acquisitionMatrix[cat.key] = val;
                      } else {
                        _acquisitionMatrix.remove(cat.key);
                      }
                      _notifyChange();
                    });
                  },
          ),
        ],
      ),
    );
  }
}
