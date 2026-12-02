import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/utils/media_capture_helper.dart';
import '../../../theme/app_theme.dart';

// ─── Response key ─────────────────────────────────────────────────────────────

const String kEnumeratorObservationKey = 'Z-ENUMERATOR-OBSERVATION';

// ─── Main Widget ──────────────────────────────────────────────────────────────

class EnumeratorObservationSectionWidget extends StatefulWidget {
  final dynamic answer;
  final ValueChanged<Map<String, dynamic>> onAnswer;
  final bool isReadOnly;

  const EnumeratorObservationSectionWidget({
    super.key,
    required this.answer,
    required this.onAnswer,
    this.isReadOnly = false,
  });

  @override
  State<EnumeratorObservationSectionWidget> createState() =>
      _EnumeratorObservationSectionWidgetState();
}

class _EnumeratorObservationSectionWidgetState
    extends State<EnumeratorObservationSectionWidget> {
  late TextEditingController _rank1Controller;
  late TextEditingController _rank2Controller;
  late TextEditingController _rank3Controller;
  late TextEditingController _remarksController;

  bool _respondentDeclaration = false;
  bool _enumeratorDeclaration = false;
  String _completionStatus = 'Completed';
  late TextEditingController _gpsLatController;
  late TextEditingController _gpsLngController;
  late TextEditingController _gpsAccuracyController;
  String _gpsCapturedAt = '';
  bool _photoConsent = false;
  String _photoRef = '';
  bool _isCapturingGps = false;

  @override
  void initState() {
    super.initState();
    final data = _parseData(widget.answer);
    _rank1Controller = TextEditingController(
      text: data['rank1'] as String? ?? '',
    );
    _rank2Controller = TextEditingController(
      text: data['rank2'] as String? ?? '',
    );
    _rank3Controller = TextEditingController(
      text: data['rank3'] as String? ?? '',
    );
    _remarksController = TextEditingController(
      text: data['remarks'] as String? ?? '',
    );
    _respondentDeclaration = data['respondent_declaration'] as bool? ?? false;
    _enumeratorDeclaration = data['enumerator_declaration'] as bool? ?? false;
    _completionStatus = data['completion_status'] as String? ?? 'Completed';
    _gpsLatController = TextEditingController(
      text: data['gps_latitude']?.toString() ?? '',
    );
    _gpsLngController = TextEditingController(
      text: data['gps_longitude']?.toString() ?? '',
    );
    _gpsAccuracyController = TextEditingController(
      text: data['gps_accuracy']?.toString() ?? '',
    );
    _gpsCapturedAt = data['gps_captured_at']?.toString() ?? '';
    _photoConsent = data['photo_consent'] as bool? ?? false;
    _photoRef = data['photo_ref']?.toString() ?? '';
  }

  @override
  void didUpdateWidget(EnumeratorObservationSectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.answer != widget.answer) {
      final data = _parseData(widget.answer);
      final r1 = data['rank1'] as String? ?? '';
      final r2 = data['rank2'] as String? ?? '';
      final r3 = data['rank3'] as String? ?? '';
      if (_rank1Controller.text != r1) _rank1Controller.text = r1;
      if (_rank2Controller.text != r2) _rank2Controller.text = r2;
      if (_rank3Controller.text != r3) _rank3Controller.text = r3;
    }
  }

  @override
  void dispose() {
    _rank1Controller.dispose();
    _rank2Controller.dispose();
    _rank3Controller.dispose();
    _remarksController.dispose();
    _gpsLatController.dispose();
    _gpsLngController.dispose();
    _gpsAccuracyController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _parseData(dynamic raw) {
    if (raw == null) return {};
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return {};
  }

  void _emitAnswer() {
    widget.onAnswer({
      'rank1': _rank1Controller.text,
      'rank2': _rank2Controller.text,
      'rank3': _rank3Controller.text,
      'gps_latitude': _gpsLatController.text,
      'gps_longitude': _gpsLngController.text,
      'gps_accuracy': _gpsAccuracyController.text,
      'gps_captured_at': _gpsCapturedAt,
      'photo_consent': _photoConsent,
      'photo_ref': _photoRef,
      'respondent_declaration': _respondentDeclaration,
      'enumerator_declaration': _enumeratorDeclaration,
      'completion_status': _completionStatus,
      'remarks': _remarksController.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primary.withAlpha(15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.primary.withAlpha(40)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.assignment_outlined,
                  color: AppTheme.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Section X',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                    Text(
                      'Enumerator Observation & Survey Closure',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Instruction card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F0FE),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFF1A73E8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.info_outline,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Instruction',
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A73E8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'To be filled by the enumerator based on field observation',
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Rank 1
        _buildRankField(
          theme: theme,
          rank: 1,
          controller: _rank1Controller,
          hint: 'Enter first observation',
        ),
        const SizedBox(height: 16),

        // Rank 2
        _buildRankField(
          theme: theme,
          rank: 2,
          controller: _rank2Controller,
          hint: 'Enter second observation',
        ),
        const SizedBox(height: 16),

        // Rank 3
        _buildRankField(
          theme: theme,
          rank: 3,
          controller: _rank3Controller,
          hint: 'Enter third observation',
        ),
        const SizedBox(height: 16),

        // X2–X3: GPS Coordinates & Household Photograph (Optional)
        Container(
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
                  Expanded(
                    child: Text(
                      'X2. GPS Coordinates (Optional)',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  if (!widget.isReadOnly)
                    OutlinedButton.icon(
                      onPressed: _isCapturingGps
                          ? null
                          : () async {
                              setState(() => _isCapturingGps = true);
                              final pos = await MediaCaptureHelper.captureCurrentGps(
                                context,
                              );
                              if (!mounted) return;
                              setState(() {
                                _isCapturingGps = false;
                                if (pos != null) {
                                  _gpsLatController.text =
                                      pos.latitude.toStringAsFixed(6);
                                  _gpsLngController.text =
                                      pos.longitude.toStringAsFixed(6);
                                  _gpsAccuracyController.text =
                                      pos.accuracy.toStringAsFixed(1);
                                  _gpsCapturedAt =
                                      DateTime.now().toIso8601String();
                                }
                              });
                              if (pos != null) _emitAnswer();
                            },
                      icon: _isCapturingGps
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location_outlined, size: 16),
                      label: Text(
                        _isCapturingGps ? 'Capturing...' : 'Capture GPS',
                        style: GoogleFonts.manrope(fontSize: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _gpsLatController,
                      readOnly: widget.isReadOnly,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Latitude',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) {
                        _gpsCapturedAt = DateTime.now().toIso8601String();
                        _emitAnswer();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _gpsLngController,
                      readOnly: widget.isReadOnly,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Longitude',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) {
                        _gpsCapturedAt = DateTime.now().toIso8601String();
                        _emitAnswer();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _gpsAccuracyController,
                      readOnly: widget.isReadOnly,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Accuracy (m)',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => _emitAnswer(),
                    ),
                  ),
                ],
              ),
              if (_gpsCapturedAt.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Recorded at: $_gpsCapturedAt',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
              const Divider(height: 22),
              Text(
                'X3. Household Photograph with Respondent (Optional)',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
              Material(
                color: Colors.transparent,
                child: CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: _photoConsent,
                  onChanged: widget.isReadOnly
                      ? null
                      : (val) {
                          setState(() => _photoConsent = val ?? false);
                          _emitAnswer();
                        },
                  title: Text(
                    'Respondent has been informed and consents to the household photograph.',
                    style: GoogleFonts.manrope(fontSize: 12),
                  ),
                ),
              ),
              if (_photoConsent && !widget.isReadOnly)
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        final path = await MediaCaptureHelper.pickImagePath(
                          context,
                          fallbackPrefix: 'hh_photo',
                        );
                        if (!mounted || path == null) return;
                        setState(() => _photoRef = path);
                        _emitAnswer();
                      },
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: Text(
                        _photoRef.isEmpty
                            ? 'Capture Household Photo'
                            : 'Retake / Change Photo',
                      ),
                    ),
                    if (_photoRef.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _photoRef.split(RegExp(r'[/\\]')).last,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // X4–X5: Declarations
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'X4–X5. Declarations & Consent',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Material(
                color: Colors.transparent,
                child: Column(
                  children: [
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: _respondentDeclaration,
                      onChanged: widget.isReadOnly
                          ? null
                          : (val) {
                              setState(() => _respondentDeclaration = val ?? false);
                              _emitAnswer();
                            },
                      title: Text(
                        'Respondent Declaration: Information provided is true to the best of my knowledge and consent is given for APG survey use.',
                        style: GoogleFonts.manrope(fontSize: 12),
                      ),
                    ),
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: _enumeratorDeclaration,
                      onChanged: widget.isReadOnly
                          ? null
                          : (val) {
                              setState(() => _enumeratorDeclaration = val ?? false);
                              _emitAnswer();
                            },
                      title: Text(
                        'Enumerator Verification: I have personally interviewed the household and verified responses.',
                        style: GoogleFonts.manrope(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // X6–X8: Survey Completion Status & Remarks
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'X6–X8. Survey Completion Status & Remarks',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: ['Completed', 'Partially completed', 'Requires revisit', 'Unavailable'].map((st) {
                  return ChoiceChip(
                    label: Text(st, style: GoogleFonts.manrope(fontSize: 12)),
                    selected: _completionStatus == st,
                    selectedColor: AppTheme.primaryContainer,
                    onSelected: widget.isReadOnly
                        ? null
                        : (v) {
                            if (v) {
                              setState(() => _completionStatus = st);
                              _emitAnswer();
                            }
                          },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _remarksController,
                readOnly: widget.isReadOnly,
                maxLines: 3,
                style: GoogleFonts.manrope(fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'Enumerator Remarks / Follow-up Notes',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onChanged: (_) => _emitAnswer(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildRankField({
    required ThemeData theme,
    required int rank,
    required TextEditingController controller,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$rank.',
              style: GoogleFonts.manrope(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '*',
              style: GoogleFonts.manrope(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: widget.isReadOnly,
          maxLength: 200,
          maxLines: 2,
          minLines: 1,
          onChanged: (_) => _emitAnswer(),
          style: GoogleFonts.manrope(
            fontSize: 14,
            color: theme.colorScheme.onSurface,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.manrope(
              fontSize: 14,
              color: theme.colorScheme.onSurfaceVariant.withAlpha(150),
            ),
            filled: true,
            fillColor: theme.colorScheme.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppTheme.primary, width: 1.5),
            ),
            counterStyle: GoogleFonts.manrope(
              fontSize: 11,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Review Widget ────────────────────────────────────────────────────────────

class EnumeratorObservationReviewWidget extends StatelessWidget {
  final dynamic answer;

  const EnumeratorObservationReviewWidget({super.key, required this.answer});

  Map<String, dynamic> _parseData(dynamic raw) {
    if (raw == null) return {};
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return {};
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = _parseData(answer);
    final rank1 = (data['rank1'] as String?) ?? '';
    final rank2 = (data['rank2'] as String?) ?? '';
    final rank3 = (data['rank3'] as String?) ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Enumerator Observation',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildReviewRow(theme, 'Rank 1', rank1, false),
                _buildReviewRow(theme, 'Rank 2', rank2, false),
                _buildReviewRow(theme, 'Rank 3', rank3, true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewRow(
    ThemeData theme,
    String label,
    String value,
    bool isLast,
  ) {
    final isAnswered = value.isNotEmpty;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isAnswered
                      ? AppTheme.success
                      : theme.colorScheme.outline,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    isAnswered
                        ? Text(
                            value,
                            style: GoogleFonts.manrope(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          )
                        : Text(
                            'Not answered',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.outline,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            indent: 32,
            color: theme.colorScheme.outlineVariant,
          ),
      ],
    );
  }
}
