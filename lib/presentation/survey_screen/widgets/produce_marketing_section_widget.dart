import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_theme.dart';

/// Storage key for Section L in surveys.responses
const String kProduceMarketingKey = 'L-PRODUCE-MARKETING';

class ProduceRecordItem {
  String id;
  String category;
  String specificProduce;
  List<String> sellingChannels;

  ProduceRecordItem({
    required this.id,
    this.category = 'Cereals',
    this.specificProduce = '',
    List<String>? sellingChannels,
  }) : sellingChannels = sellingChannels ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category,
    'specific_produce': specificProduce,
    'selling_channels': sellingChannels,
  };

  factory ProduceRecordItem.fromJson(Map<String, dynamic> json) {
    return ProduceRecordItem(
      id: json['id'] as String? ?? UniqueKey().toString(),
      category: json['category'] as String? ?? 'Cereals',
      specificProduce: json['specific_produce'] as String? ?? '',
      sellingChannels: (json['selling_channels'] as List?)?.cast<String>() ?? [],
    );
  }
}

const List<String> _kProduceCategories = [
  'Cereals',
  'Millets',
  'Pulses',
  'Oilseeds',
  'Vegetables',
  'Fruits',
  'Spices',
  'Livestock products',
  'Fishery products',
  'NTFP',
  'Other',
];

const List<String> _kSellingChannels = [
  'Local trader',
  'Village market (haat)',
  'Nearby wholesale market / mandi',
  'Distant wholesale market / mandi',
  'Direct to consumer',
  'FPO / Cooperative',
  'Government department / agency',
  'Indian Army',
  'Online portal',
  'Other',
];

const List<String> _kNoSaleReasons = [
  'Own consumption',
  'Low production',
  'No market access',
  'Other',
];

const List<String> _kMarketDistances = [
  'Less than 5 km',
  '5–10 km',
  '10–20 km',
  'More than 20 km',
];

const List<String> _kTransportModes = [
  'Own vehicle',
  'Hired vehicle',
  'On foot',
  'Animal transport',
  'Other',
];

const List<String> _kPriceDeciders = [
  'Farmer',
  'Trader',
  'Negotiated',
  'Prevailing market rate',
];

const List<String> _kPriceSatisfactions = [
  'Yes',
  'No',
  'Not always',
];

const List<String> _kStorageTypes = [
  'Traditional storage',
  'Warehouse',
  'Other',
];

const List<String> _kPriceInfoSources = [
  'Traders',
  'Fellow farmers',
  'Mobile / Internet',
  'Government extension',
  'Not aware',
];

const List<String> _kMarketingConstraints = [
  'Low price',
  'High transport cost',
  'Lack of storage',
  'Poor road connectivity',
  'Lack of market information',
  'Dependence on middlemen',
  'Price fluctuation',
  'Other',
];

const List<String> _kFpoTypes = [
  'FPO',
  'SHG',
  'Cooperative',
  'Other',
];

const List<String> _kDistressSaleReasons = [
  'Loan repayment',
  'No storage facility',
  'Immediate cash need',
  'Other',
];

class ProduceMarketingSectionWidget extends StatefulWidget {
  final dynamic answer;
  final ValueChanged<Map<String, dynamic>> onAnswer;
  final List<String> availableProduceNames;
  final bool isReadOnly;

  const ProduceMarketingSectionWidget({
    super.key,
    required this.answer,
    required this.onAnswer,
    this.availableProduceNames = const [],
    this.isReadOnly = false,
  });

  @override
  State<ProduceMarketingSectionWidget> createState() =>
      _ProduceMarketingSectionWidgetState();
}

class _ProduceMarketingSectionWidgetState
    extends State<ProduceMarketingSectionWidget> {
  bool? _sellsProduce;
  final Set<String> _noSaleReasons = {};
  List<ProduceRecordItem> _produceRecords = [];

  String? _nearestDistance;
  final Set<String> _transportModes = {};
  String? _priceDecider;
  String? _priceSatisfaction;
  bool? _storesProduce;
  String? _storageType;
  final TextEditingController _storageDurationCtrl = TextEditingController();
  final Set<String> _valueAddition = {};

  final Set<String> _priceInfoSources = {};
  final Set<String> _marketingConstraints = {};
  bool? _isFpoMember;
  final Set<String> _fpoTypes = {};
  String? _fpoImprovedAccess;

  bool? _distressSale;
  final Set<String> _distressReasons = {};

  String? _inputPurchasePlace;
  String? _incomeSpendingPlace;
  bool? _moneyStaysInVillage;
  final Set<String> _outsideSpendingReasons = {};
  bool? _localShopsAvailable;
  bool? _localMarketImprovesEconomy;
  bool? _collectivePurchasing;
  String? _collectivePurchasingInterest;
  bool? _groupDecisionMaking;
  String? _communityInterventionsImproveIncome;
  bool? _willingToAggregateProduce;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(ProduceMarketingSectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.answer != widget.answer) {
      _loadInitialData();
    }
  }

  @override
  void dispose() {
    _storageDurationCtrl.dispose();
    super.dispose();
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

    _sellsProduce = raw['sells_produce'] as bool?;
    _noSaleReasons.clear();
    if (raw['no_sale_reasons'] is List) {
      _noSaleReasons.addAll((raw['no_sale_reasons'] as List).map((e) => e.toString()));
    }

    _produceRecords = [];
    if (raw['produce_records'] is List) {
      for (final item in raw['produce_records']) {
        if (item is Map) {
          _produceRecords.add(ProduceRecordItem.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    if (_produceRecords.isEmpty && _sellsProduce == true) {
      _produceRecords.add(ProduceRecordItem(id: UniqueKey().toString(), category: 'Cereals'));
    }

    _nearestDistance = raw['nearest_market_distance'] as String?;
    _transportModes.clear();
    if (raw['transport_modes'] is List) {
      _transportModes.addAll((raw['transport_modes'] as List).map((e) => e.toString()));
    }

    _priceDecider = raw['price_decider'] as String?;
    _priceSatisfaction = raw['price_satisfaction'] as String?;
    _storesProduce = raw['stores_produce'] as bool?;
    _storageType = raw['storage_type'] as String?;
    _storageDurationCtrl.text = raw['storage_duration'] as String? ?? '';
    _valueAddition.clear();
    if (raw['value_addition'] is List) {
      _valueAddition.addAll((raw['value_addition'] as List).map((e) => e.toString()));
    }

    _priceInfoSources.clear();
    if (raw['price_info_sources'] is List) {
      _priceInfoSources.addAll((raw['price_info_sources'] as List).map((e) => e.toString()));
    }

    _marketingConstraints.clear();
    if (raw['marketing_constraints'] is List) {
      _marketingConstraints.addAll((raw['marketing_constraints'] as List).map((e) => e.toString()));
    }

    _isFpoMember = raw['is_fpo_member'] as bool?;
    _fpoTypes.clear();
    if (raw['fpo_types'] is List) {
      _fpoTypes.addAll((raw['fpo_types'] as List).map((e) => e.toString()));
    }
    _fpoImprovedAccess = raw['fpo_improved_access'] as String?;

    _distressSale = raw['distress_sale'] as bool?;
    _distressReasons.clear();
    if (raw['distress_reasons'] is List) {
      _distressReasons.addAll((raw['distress_reasons'] as List).map((e) => e.toString()));
    }

    _inputPurchasePlace = raw['input_purchase_place'] as String?;
    _incomeSpendingPlace = raw['income_spending_place'] as String?;
    _moneyStaysInVillage = raw['money_stays_in_village'] as bool?;
    _outsideSpendingReasons.clear();
    if (raw['outside_spending_reasons'] is List) {
      _outsideSpendingReasons.addAll((raw['outside_spending_reasons'] as List).map((e) => e.toString()));
    }

    _localShopsAvailable = raw['local_shops_available'] as bool?;
    _localMarketImprovesEconomy = raw['local_market_improves_economy'] as bool?;
    _collectivePurchasing = raw['collective_purchasing'] as bool?;
    _collectivePurchasingInterest = raw['collective_purchasing_interest'] as String?;
    _groupDecisionMaking = raw['group_decision_making'] as bool?;
    _communityInterventionsImproveIncome = raw['community_interventions_improve_income'] as String?;
    _willingToAggregateProduce = raw['willing_to_aggregate_produce'] as bool?;
  }

  void _notifyChange() {
    if (widget.isReadOnly) return;
    final payload = {
      'sells_produce': _sellsProduce,
      'no_sale_reasons': _noSaleReasons.toList(),
      'produce_records': _produceRecords.map((r) => r.toJson()).toList(),
      'nearest_market_distance': _nearestDistance,
      'transport_modes': _transportModes.toList(),
      'price_decider': _priceDecider,
      'price_satisfaction': _priceSatisfaction,
      'stores_produce': _storesProduce,
      'storage_type': _storageType,
      'storage_duration': _storageDurationCtrl.text.trim(),
      'value_addition': _valueAddition.toList(),
      'price_info_sources': _priceInfoSources.toList(),
      'marketing_constraints': _marketingConstraints.toList(),
      'is_fpo_member': _isFpoMember,
      'fpo_types': _fpoTypes.toList(),
      'fpo_improved_access': _fpoImprovedAccess,
      'distress_sale': _distressSale,
      'distress_reasons': _distressReasons.toList(),
      'input_purchase_place': _inputPurchasePlace,
      'income_spending_place': _incomeSpendingPlace,
      'money_stays_in_village': _moneyStaysInVillage,
      'outside_spending_reasons': _outsideSpendingReasons.toList(),
      'local_shops_available': _localShopsAvailable,
      'local_market_improves_economy': _localMarketImprovesEconomy,
      'collective_purchasing': _collectivePurchasing,
      'collective_purchasing_interest': _collectivePurchasingInterest,
      'group_decision_making': _groupDecisionMaking,
      'community_interventions_improve_income': _communityInterventionsImproveIncome,
      'willing_to_aggregate_produce': _willingToAggregateProduce,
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
              const Icon(Icons.store, color: AppTheme.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'L. Marketing of Farm Produce',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Record produce sold, marketing channels, constraints, and aggregation willingness.',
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

        // L1: Sells Produce?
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
                  'L1. Do you sell farm produce in the market?',
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Yes')),
                        selected: _sellsProduce == true,
                        selectedColor: AppTheme.primaryContainer,
                        onSelected: widget.isReadOnly
                            ? null
                            : (val) {
                                setState(() {
                                  _sellsProduce = true;
                                  if (_produceRecords.isEmpty) {
                                    _produceRecords.add(ProduceRecordItem(
                                        id: UniqueKey().toString(), category: 'Cereals'));
                                  }
                                  _notifyChange();
                                });
                              },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('No')),
                        selected: _sellsProduce == false,
                        selectedColor: AppTheme.primaryContainer,
                        onSelected: widget.isReadOnly
                            ? null
                            : (val) {
                                setState(() {
                                  _sellsProduce = false;
                                  _notifyChange();
                                });
                              },
                      ),
                    ),
                  ],
                ),

                if (_sellsProduce == false) ...[
                  const SizedBox(height: 16),
                  Text(
                    'L1.1. If No, why does your household not sell produce?',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _kNoSaleReasons.map((rsn) {
                      final isSel = _noSaleReasons.contains(rsn);
                      return FilterChip(
                        label: Text(rsn),
                        selected: isSel,
                        selectedColor: AppTheme.primaryContainer,
                        onSelected: widget.isReadOnly
                            ? null
                            : (val) {
                                setState(() {
                                  if (val) {
                                    _noSaleReasons.add(rsn);
                                  } else {
                                    _noSaleReasons.remove(rsn);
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

        // L2: Repeatable Produce Records (Only if Yes)
        if (_sellsProduce == true) ...[
          const SizedBox(height: 16),
          Text(
            'L2. Produce-wise Marketing Details',
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Select a produce category, specific produce name, and selling channels for each produce.',
            style: GoogleFonts.manrope(
              fontSize: 12,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),

          ..._produceRecords.asMap().entries.map((entry) {
            final idx = entry.key;
            final record = entry.value;
            return _buildProduceRecordCard(idx, record);
          }),

          const SizedBox(height: 8),
          if (!widget.isReadOnly)
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _produceRecords.add(
                    ProduceRecordItem(
                      id: UniqueKey().toString(),
                      category: 'Vegetables',
                    ),
                  );
                  _notifyChange();
                });
              },
              icon: const Icon(Icons.add, color: AppTheme.primary),
              label: Text(
                'Add Another Produce',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                side: const BorderSide(color: AppTheme.primary),
              ),
            ),
        ],

        const SizedBox(height: 24),
        // General Market Access Cards (L4–L26)
        _buildGeneralMarketingCards(),
      ],
    );
  }

  Widget _buildProduceRecordCard(int index, ProduceRecordItem record) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.primary.withAlpha(100), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Produce Record ${index + 1}',
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
                if (_produceRecords.length > 1 && !widget.isReadOnly)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    tooltip: 'Remove',
                    onPressed: () {
                      setState(() {
                        _produceRecords.removeAt(index);
                        _notifyChange();
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // 1. Produce Category
            Text(
              '1. Produce category',
              style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _kProduceCategories.contains(record.category) ? record.category : _kProduceCategories.first,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              items: _kProduceCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: widget.isReadOnly
                  ? null
                  : (val) {
                      if (val != null) {
                        setState(() {
                          record.category = val;
                          _notifyChange();
                        });
                      }
                    },
            ),

            const SizedBox(height: 12),
            // 2. Specific Produce Name
            Text(
              '2. Specific produce name',
              style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            if (widget.availableProduceNames.isNotEmpty && !widget.isReadOnly) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: widget.availableProduceNames.map((name) {
                  return ActionChip(
                    label: Text(name, style: GoogleFonts.manrope(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      setState(() => record.specificProduce = name);
                      _notifyChange();
                    },
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 6),
            TextFormField(
              key: ValueKey('produce_name_${index}_${record.specificProduce}'),
              initialValue: record.specificProduce,
              enabled: !widget.isReadOnly,
              decoration: InputDecoration(
                hintText: 'e.g. Rice, Ginger, Orange, Cardamom, Pig',
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onChanged: (val) {
                record.specificProduce = val.trim();
                _notifyChange();
              },
            ),

            const SizedBox(height: 14),
            // 3. Selling Channels
            Text(
              '3. Where do you mainly sell this produce? (Select all applicable)',
              style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _kSellingChannels.map((channel) {
                final isSel = record.sellingChannels.contains(channel);
                return FilterChip(
                  label: Text(channel),
                  selected: isSel,
                  labelStyle: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: isSel ? FontWeight.w600 : FontWeight.w500,
                  ),
                  selectedColor: AppTheme.primaryContainer,
                  checkmarkColor: AppTheme.primary,
                  onSelected: widget.isReadOnly
                      ? null
                      : (val) {
                          setState(() {
                            if (val) {
                              record.sellingChannels.add(channel);
                            } else {
                              record.sellingChannels.remove(channel);
                            }
                            _notifyChange();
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

  Widget _buildGeneralMarketingCards() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // L4 Market distance
          Text(
            'L4. Distance to the market most frequently visited',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _kMarketDistances.map((d) {
              final isSel = _nearestDistance == d;
              return ChoiceChip(
                label: Text(d),
                selected: isSel,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _nearestDistance = val ? d : null;
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          // L5 Transport Mode
          Text(
            'L5. How do you transport your produce?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _kTransportModes.map((t) {
              final isSel = _transportModes.contains(t);
              return FilterChip(
                label: Text(t),
                selected: isSel,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          if (val) {
                            _transportModes.add(t);
                          } else {
                            _transportModes.remove(t);
                          }
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          // L6 Price Decider
          Text(
            'L6. Who decides the selling price?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _kPriceDeciders.map((pd) {
              final isSel = _priceDecider == pd;
              return ChoiceChip(
                label: Text(pd),
                selected: isSel,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _priceDecider = val ? pd : null;
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          // L7 Price Satisfaction
          Text(
            'L7. Are you satisfied with the price received?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _kPriceSatisfactions.map((sat) {
              final isSel = _priceSatisfaction == sat;
              return ChoiceChip(
                label: Text(sat),
                selected: isSel,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _priceSatisfaction = val ? sat : null;
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          // L9 Storage
          Text(
            'L9. Do you store produce before selling?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Yes'),
                selected: _storesProduce == true,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _storesProduce = true;
                          _notifyChange();
                        });
                      },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('No'),
                selected: _storesProduce == false,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _storesProduce = false;
                          _notifyChange();
                        });
                      },
              ),
            ],
          ),
          if (_storesProduce == true) ...[
            const SizedBox(height: 12),
            Text('Storage type:', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: _kStorageTypes.map((st) {
                final isSel = _storageType == st;
                return ChoiceChip(
                  label: Text(st),
                  selected: isSel,
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: widget.isReadOnly
                      ? null
                      : (val) {
                          setState(() {
                            _storageType = val ? st : null;
                            _notifyChange();
                          });
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _storageDurationCtrl,
              enabled: !widget.isReadOnly,
              decoration: InputDecoration(
                hintText: 'Approximate storage duration (e.g. 15 days, 2 months)',
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onChanged: (_) => _notifyChange(),
            ),
          ],

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          // Value addition (L10 in spec)
          Text(
            'Do you do any value addition?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: ['Cleaning', 'Grading', 'Packaging', 'Processing', 'None'].map((opt) {
              final isSel = _valueAddition.contains(opt);
              return FilterChip(
                label: Text(opt),
                selected: isSel,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          if (val) {
                            if (opt == 'None') {
                              _valueAddition
                                ..clear()
                                ..add('None');
                            } else {
                              _valueAddition.remove('None');
                              _valueAddition.add(opt);
                            }
                          } else {
                            _valueAddition.remove(opt);
                          }
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          // L10 Price info sources
          Text(
            'L10. How do you get market price information?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _kPriceInfoSources.map((src) {
              final isSel = _priceInfoSources.contains(src);
              return FilterChip(
                label: Text(src),
                selected: isSel,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          if (val) {
                            _priceInfoSources.add(src);
                          } else {
                            _priceInfoSources.remove(src);
                          }
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          // L12 Marketing constraints
          Text(
            'L12. What are the major marketing constraints?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _kMarketingConstraints.map((con) {
              final isSel = _marketingConstraints.contains(con);
              return FilterChip(
                label: Text(con),
                selected: isSel,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          if (val) {
                            _marketingConstraints.add(con);
                          } else {
                            _marketingConstraints.remove(con);
                          }
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          // L13 FPO / SHG / Coop Membership
          Text(
            'L13. Are you a member of FPO / SHG / Cooperative?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Yes'),
                selected: _isFpoMember == true,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _isFpoMember = true;
                          _notifyChange();
                        });
                      },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('No'),
                selected: _isFpoMember == false,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _isFpoMember = false;
                          _notifyChange();
                        });
                      },
              ),
            ],
          ),
          if (_isFpoMember == true) ...[
            const SizedBox(height: 10),
            Text('Membership type(s):', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: _kFpoTypes.map((t) {
                final isSel = _fpoTypes.contains(t);
                return FilterChip(
                  label: Text(t),
                  selected: isSel,
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: widget.isReadOnly
                      ? null
                      : (val) {
                          setState(() {
                            if (val) {
                              _fpoTypes.add(t);
                            } else {
                              _fpoTypes.remove(t);
                            }
                            _notifyChange();
                          });
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text(
              'Has membership improved your market and other access?',
              style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: ['Yes', 'No', 'Not sure'].map((ans) {
                final isSel = _fpoImprovedAccess == ans;
                return ChoiceChip(
                  label: Text(ans),
                  selected: isSel,
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: widget.isReadOnly
                      ? null
                      : (val) {
                          setState(() {
                            _fpoImprovedAccess = val ? ans : null;
                            _notifyChange();
                          });
                        },
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          // L14 Distress Sale
          Text(
            'L14. Have you ever sold produce at a low price due to urgent need (distress sale)?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Yes'),
                selected: _distressSale == true,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _distressSale = true;
                          _notifyChange();
                        });
                      },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('No'),
                selected: _distressSale == false,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _distressSale = false;
                          _notifyChange();
                        });
                      },
              ),
            ],
          ),
          if (_distressSale == true) ...[
            const SizedBox(height: 10),
            Text('Reasons for distress sale:', style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: _kDistressSaleReasons.map((r) {
                final isSel = _distressReasons.contains(r);
                return FilterChip(
                  label: Text(r),
                  selected: isSel,
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: widget.isReadOnly
                      ? null
                      : (val) {
                          setState(() {
                            if (val) {
                              _distressReasons.add(r);
                            } else {
                              _distressReasons.remove(r);
                            }
                            _notifyChange();
                          });
                        },
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          // L15–L25: Village Economic Retention & Collective Action
          Text(
            'L15. Where do you mainly purchase agricultural inputs?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: ['Within village', 'Outside village', 'Both', 'Other'].map((p) {
              return ChoiceChip(
                label: Text(p),
                selected: _inputPurchasePlace == p,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _inputPurchasePlace = val ? p : null;
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 16),
          Text(
            'L16. Where is most of your household income spent?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: ['Mostly within village', 'Equal inside & outside', 'Mostly outside village'].map((p) {
              return ChoiceChip(
                label: Text(p),
                selected: _incomeSpendingPlace == p,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _incomeSpendingPlace = val ? p : null;
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 16),
          Text(
            'L17. Reasons for spending outside the village (select all that apply):',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: ['Better prices', 'Better quality', 'Lack of local availability', 'Limited market', 'Other'].map((r) {
              final isSel = _outsideSpendingReasons.contains(r);
              return FilterChip(
                label: Text(r),
                selected: isSel,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          if (val) {
                            _outsideSpendingReasons.add(r);
                          } else {
                            _outsideSpendingReasons.remove(r);
                          }
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 16),
          _buildYesNoQuestion(
            'L18. Do you think most money spent stays within the village economy?',
            _moneyStaysInVillage,
            (val) => _moneyStaysInVillage = val,
          ),
          const SizedBox(height: 14),
          _buildYesNoQuestion(
            'L19. Are local shops / haats adequately available in your village?',
            _localShopsAvailable,
            (val) => _localShopsAvailable = val,
          ),
          const SizedBox(height: 14),
          _buildYesNoQuestion(
            'L20. Would promoting local village markets improve the local economy?',
            _localMarketImprovesEconomy,
            (val) => _localMarketImprovesEconomy = val,
          ),
          const SizedBox(height: 14),
          _buildYesNoQuestion(
            'L21. Does your household currently participate in collective input purchasing?',
            _collectivePurchasing,
            (val) => _collectivePurchasing = val,
          ),
          const SizedBox(height: 14),
          Text(
            'L22. Interest in collective input purchasing (seeds, fertilizers, tools):',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: ['High', 'Moderate', 'Low', 'Not interested'].map((lvl) {
              return ChoiceChip(
                label: Text(lvl),
                selected: _collectivePurchasingInterest == lvl,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _collectivePurchasingInterest = val ? lvl : null;
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          _buildYesNoQuestion(
            'L23. Do you participate in farmer group / FPO decision-making?',
            _groupDecisionMaking,
            (val) => _groupDecisionMaking = val,
          ),
          const SizedBox(height: 14),
          Text(
            'L24–L25. Community-level interventions (aggregation, local markets) can improve farm income:',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: ['Strongly agree', 'Agree', 'Neutral', 'Disagree', 'Strongly disagree'].map((lvl) {
              return ChoiceChip(
                label: Text(lvl),
                selected: _communityInterventionsImproveIncome == lvl,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _communityInterventionsImproveIncome = val ? lvl : null;
                          _notifyChange();
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          // L26 Aggregation Willingness
          Text(
            'L26. Are you willing to aggregate produce with other farmers to obtain a better price?',
            style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Yes'),
                selected: _willingToAggregateProduce == true,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _willingToAggregateProduce = true;
                          _notifyChange();
                        });
                      },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('No'),
                selected: _willingToAggregateProduce == false,
                selectedColor: AppTheme.primaryContainer,
                onSelected: widget.isReadOnly
                    ? null
                    : (val) {
                        setState(() {
                          _willingToAggregateProduce = false;
                          _notifyChange();
                        });
                      },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildYesNoQuestion(
    String question,
    bool? value,
    void Function(bool) onUpdate,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ChoiceChip(
              label: const Text('Yes'),
              selected: value == true,
              selectedColor: AppTheme.primaryContainer,
              onSelected: widget.isReadOnly
                  ? null
                  : (_) {
                      setState(() {
                        onUpdate(true);
                        _notifyChange();
                      });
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
                      setState(() {
                        onUpdate(false);
                        _notifyChange();
                      });
                    },
            ),
          ],
        ),
      ],
    );
  }
}
