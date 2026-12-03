import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';
import '../survey_screen.dart';

class SurveyReviewWidget extends StatelessWidget {
  final List<SurveyQuestion> questions;
  final Map<String, dynamic> answers;
  final ValueChanged<int>? onEditQuestion;
  final bool isReadOnly;

  /// Ordered list of all active sections from survey_sections, each entry:
  /// { 'id': String, 'title': String, 'code': String, 'displayOrder': int }
  /// Used to position [pestWidget] at its correct display_order slot.
  final List<Map<String, dynamic>> orderedSections;

  /// The Section E structured widget (PestDiseaseSectionWidget).
  /// Rendered at the position of the section with section_code == 'E'.
  final Widget? pestWidget;

  /// The Section F structured widget (LivestockPestDiseaseSectionWidget).
  /// Rendered at the position of the section with section_code == 'SEC-F'.
  final Widget? livestockWidget;

  /// The Section O combined widget (SchemeMatrixSectionWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'O' or 'SEC-O'.
  final Widget? schemeMatrixWidget;

  /// The Section P combined widget (P2TrainingNeedsSectionWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'P' or 'SEC-P'.
  final Widget? p2TrainingNeedsWidget;

  /// The Section R combined widget (GenderDecisionMakingReviewWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'R' or 'SEC-R'.
  final Widget? genderDecisionMakingWidget;

  /// The Section S combined widget (HouseholdExpenditureReviewWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'S' or 'SEC-S'.
  final Widget? householdExpenditureWidget;

  /// The Section T combined widget (GenderWorkDistributionReviewWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'T' or 'SEC-T'.
  final Widget? genderWorkDistributionWidget;

  /// The Section X combined widget (BorderSpecificConstraintsReviewWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'X'.
  final Widget? borderSpecificConstraintsWidget;

  /// The Section Y combined widget (HouseholdPriorityNeedsReviewWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'Y'.
  final Widget? householdPriorityNeedsWidget;

  /// The Section Z combined widget (EnumeratorObservationReviewWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'Z'.
  final Widget? enumeratorObservationWidget;

  /// The Section A structured widget (RespondentDetailsSectionWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'A' or 'SEC-A'.
  final Widget? respondentDetailsWidget;

  /// The Section B structured widget (HouseholdProfileSectionWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'B' or 'SEC-B'.
  final Widget? householdProfileWidget;

  /// The Section C structured widget (HouseholdAssetsSectionWidget in read-only mode).
  /// Rendered at the position of the section with section_code == 'C' or 'SEC-C'.
  final Widget? householdAssetsWidget;
  final Widget? agriculturalInfoWidget;
  final Widget? climateChangeWidget;
  final Widget? organicFarmingWidget;
  final Widget? itkSectionWidget;
  final Widget? processingSectionWidget;
  final Widget? seasonalityWidget;
  final Widget? householdIncomeWidget;
  final Widget? produceMarketingWidget;
  final Widget? extensionServicesWidget;
  final Widget? financialInclusionWidget;
  final Widget? operationalGapWidget;
  final Widget? genderParticipationWidget;
  final Widget? foodSecurityWidget;

  const SurveyReviewWidget({
    super.key,
    required this.questions,
    required this.answers,
    this.onEditQuestion,
    this.isReadOnly = false,
    this.orderedSections = const [],
    this.pestWidget,
    this.livestockWidget,
    this.schemeMatrixWidget,
    this.p2TrainingNeedsWidget,
    this.genderDecisionMakingWidget,
    this.householdExpenditureWidget,
    this.genderWorkDistributionWidget,
    this.borderSpecificConstraintsWidget,
    this.householdPriorityNeedsWidget,
    this.enumeratorObservationWidget,
    this.respondentDetailsWidget,
    this.householdProfileWidget,
    this.householdAssetsWidget,
    this.agriculturalInfoWidget,
    this.climateChangeWidget,
    this.organicFarmingWidget,
    this.itkSectionWidget,
    this.processingSectionWidget,
    this.seasonalityWidget,
    this.householdIncomeWidget,
    this.produceMarketingWidget,
    this.extensionServicesWidget,
    this.financialInclusionWidget,
    this.operationalGapWidget,
    this.genderParticipationWidget,
    this.foodSecurityWidget,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Mirror the same conditional-visibility logic used in survey_screen.dart.
    bool isVisible(SurveyQuestion q) {
      final parentId = q.conditionalOnQuestionId;
      final requiredValue = q.conditionalOnValue;
      if (parentId == null || parentId.isEmpty) return true;
      if (requiredValue == null || requiredValue.isEmpty) return true;
      final parentAnswer = answers[parentId];
      if (parentAnswer == null) return false;
      final parentStr = parentAnswer.toString().trim().toLowerCase();
      return parentStr == requiredValue.trim().toLowerCase();
    }

    final visibleQuestions = questions.where(isVisible).toList();

    // Build a map: sectionTitle → questions (preserving section order from DB)
    // When schemeMatrixWidget is provided, exclude O-01 and O-02 from the
    // regular question map (they are rendered inside schemeMatrixWidget).
    final oQuestionIds = schemeMatrixWidget != null
        ? const {
            'cf094f24-5672-42be-8de1-9752cc08d93c',
            'd4f5d4b5-505d-4046-aacc-4ef39210da52',
          }
        : const <String>{};
    final sections = <String, List<SurveyQuestion>>{};
    for (final q in visibleQuestions) {
      if (oQuestionIds.contains(q.id)) continue;
      if (respondentDetailsWidget != null &&
          (q.sectionTitle.toLowerCase().contains('respondent') ||
           q.sectionTitle.startsWith('A:') ||
           q.sectionTitle.startsWith('A -') ||
           (q.questionCode != null && q.questionCode!.startsWith('A-')))) {
        continue;
      }
      if (householdProfileWidget != null &&
          (q.sectionTitle.toLowerCase().contains('household profile') ||
           q.sectionTitle.startsWith('B:') ||
           q.sectionTitle.startsWith('B -') ||
           (q.questionCode != null && q.questionCode!.startsWith('B-')) ||
           q.id.startsWith('B1_'))) {
        continue;
      }
      sections.putIfAbsent(q.sectionTitle, () => []).add(q);
    }

    final unansweredRequired = visibleQuestions.where((q) {
      if (!q.isRequired) return false;
      if (respondentDetailsWidget != null &&
          (q.sectionTitle.toLowerCase().contains('respondent') ||
           q.sectionTitle.startsWith('A:') ||
           q.sectionTitle.startsWith('A -') ||
           (q.questionCode != null && q.questionCode!.startsWith('A-')))) {
        return false;
      }
      if (householdProfileWidget != null &&
          (q.sectionTitle.toLowerCase().contains('household profile') ||
           q.sectionTitle.startsWith('B:') ||
           q.sectionTitle.startsWith('B -') ||
           (q.questionCode != null && q.questionCode!.startsWith('B-')) ||
           q.id.startsWith('B1_'))) {
        return false;
      }
      final ans = answers[q.id];
      if (ans == null) return true;
      if (ans is String) return ans.isEmpty;
      if (ans is List) return (ans).isEmpty;
      // Q-G-03 / Q-G-09 Map format: unanswered if selections is empty
      if (ans is Map && ans.containsKey('selections')) {
        return ((ans['selections'] as List?) ?? []).isEmpty;
      }
      return false;
    }).length;

    // Build the ordered list of section slivers, inserting pestWidget at the
    // correct position according to orderedSections display_order.
    //
    // Strategy:
    //   1. Walk orderedSections in display_order order.
    //   2. For each section:
    //      a. If section_code == 'E' and pestWidget != null → emit pestWidget sliver.
    //      b. Otherwise, if the section title exists in the questions map → emit
    //         the normal question-list sliver.
    //      c. Sections with no questions AND no special widget are skipped.
    //   3. Any section titles in `sections` that were NOT matched by orderedSections
    //      are appended at the end (safety fallback).

    final List<Widget> sectionSlivers = [];
    final handledTitles = <String>{};

    if (orderedSections.isNotEmpty) {
      for (final sec in orderedSections) {
        final code = (sec['code'] as String? ?? '').toUpperCase();
        final title = sec['title'] as String? ?? '';

        // Section A: render the combined respondent details widget
        if ((code == 'A' || code == 'SEC-A' || code.startsWith('A-')) &&
            respondentDetailsWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: respondentDetailsWidget!,
            ),
          );
          continue;
        }

        // Section B: render the combined household profile widget
        if ((code == 'B' || code == 'SEC-B' || code.startsWith('B-') || code == 'B1' || code == 'SEC-B1') &&
            householdProfileWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: householdProfileWidget!,
            ),
          );
          continue;
        }

        // Section C: render the combined household assets / land / livestock widget
        if ((code == 'C' || code == 'SEC-C' || code.startsWith('C-') || code == 'C10' || code == 'SEC-C10') &&
            householdAssetsWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: householdAssetsWidget!,
            ),
          );
          continue;
        }

        // Section D: render the combined agricultural information / cropping widget
        if ((code == 'D' || code == 'SEC-D' || code.startsWith('D-')) &&
            agriculturalInfoWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: agriculturalInfoWidget!,
            ),
          );
          continue;
        }

        // Section E: render the Livestock Inventory & Management widget
        if ((code == 'E' || code == 'SEC-E' || title.contains('Livestock')) && livestockWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: livestockWidget!,
            ),
          );
          continue;
        }

        // Section F: render the Climate Change widget
        if ((code == 'F' || code == 'SEC-F' || title.contains('Climate Change')) &&
            climateChangeWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: climateChangeWidget!,
            ),
          );
          continue;
        }

        // Section G: render the Organic & Natural Farming widget
        if ((code == 'G' || code == 'SEC-G' || title.contains('Organic')) &&
            organicFarmingWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: organicFarmingWidget!,
            ),
          );
          continue;
        }

        // Section H: render the Indigenous Technical Knowledge (ITK) widget
        if ((code == 'H' || code == 'SEC-H' || title.contains('Indigenous Technical Knowledge') || title.contains('ITK')) &&
            itkSectionWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: itkSectionWidget!,
            ),
          );
          continue;
        }

        // Section I: render the Processing & Value Addition widget
        if ((code == 'I' || code == 'SEC-I' || title.contains('Processing') || title.contains('Value Addition')) &&
            processingSectionWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: processingSectionWidget!,
            ),
          );
          continue;
        }

        // Section J: render Household Income widget
        if ((code == 'J' || code == 'SEC-J' || title.contains('Income')) &&
            householdIncomeWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: householdIncomeWidget!,
            ),
          );
          continue;
        }

        // Section K: render Seasonality / Employment Calendar widget
        if ((code == 'K' || code == 'SEC-K' || title.contains('Seasonality') || title.contains('Employment Calendar')) &&
            seasonalityWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: seasonalityWidget!,
            ),
          );
          continue;
        }

        // Section L: render Produce Marketing widget
        if ((code == 'L' || code == 'SEC-L' || title.contains('Marketing') || title.contains('Farm Produce')) &&
            produceMarketingWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: produceMarketingWidget!,
            ),
          );
          continue;
        }

        // Section N / O: render the combined scheme matrix widget (Govt Schemes)
        if ((code == 'N' || code == 'SEC-N' || (code == 'O' && title.contains('Scheme')) || title.contains('Schemes')) && schemeMatrixWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: schemeMatrixWidget!,
            ),
          );
          continue;
        }

        // Section U: render the training needs widget
        if ((code == 'U' || code == 'SEC-U' || code == 'P2' || code == 'SEC-P2' || title.contains('Training') || title.contains('Need Assessment')) && p2TrainingNeedsWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: p2TrainingNeedsWidget!,
            ),
          );
          continue;
        }

        // Section Q: render unified gender participation widget (Q1, Q2, Q3)
        if ((code == 'Q' || code == 'SEC-Q' || title.contains('Gender') || title.contains('Women & Youth')) &&
            (genderParticipationWidget != null || genderDecisionMakingWidget != null || genderWorkDistributionWidget != null)) {
          handledTitles.add(title);
          if (genderParticipationWidget != null) {
            sectionSlivers.add(
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: genderParticipationWidget!,
              ),
            );
          } else {
            if (genderDecisionMakingWidget != null) {
              sectionSlivers.add(genderDecisionMakingWidget!);
            }
            if (genderWorkDistributionWidget != null) {
              sectionSlivers.add(genderWorkDistributionWidget!);
            }
          }
          continue;
        }

        // Section O (Extension Services): render read-only ExtensionServicesSectionWidget
        if ((code == 'O' || code == 'SEC-O') &&
            !title.toLowerCase().contains('scheme') &&
            extensionServicesWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: extensionServicesWidget!,
            ),
          );
          continue;
        }

        // Section P (Financial Inclusion): render read-only FinancialInclusionSectionWidget
        if ((code == 'P' || code == 'SEC-P') &&
            !title.toLowerCase().contains('training') &&
            !title.toLowerCase().contains('skill') &&
            financialInclusionWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: financialInclusionWidget!,
            ),
          );
          continue;
        }

        // Section S (Operational Gap): render read-only OperationalGapSectionWidget
        if ((code == 'S' || code == 'SEC-S') &&
            !title.toLowerCase().contains('expenditure') &&
            operationalGapWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: operationalGapWidget!,
            ),
          );
          continue;
        }

        // Section R (or legacy S Expenditure): render the household expenditure widget
        if ((code == 'R' || code == 'SEC-R' || title.contains('Expenditure')) &&
            householdExpenditureWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(householdExpenditureWidget!);
          continue;
        }

        // Section T: render Food Security & Nutrition widget
        if ((code == 'T' || code == 'SEC-T' || title.contains('Food Security')) && foodSecurityWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: foodSecurityWidget!,
            ),
          );
          continue;
        }

        // Section V: render the border-specific constraints widget
        if ((code == 'V' || code == 'SEC-V' || title.contains('Border')) && borderSpecificConstraintsWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(borderSpecificConstraintsWidget!);
          continue;
        }

        // Section W / Y: render the household priority needs widget
        if ((code == 'W' || code == 'SEC-W' || code == 'Y' || code == 'SEC-Y' || title.contains('Priority Needs')) && householdPriorityNeedsWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(householdPriorityNeedsWidget!);
          continue;
        }

        // Section X / Z: render the enumerator observation widget
        if ((code == 'X' || code == 'SEC-X' || code == 'Z' || code == 'SEC-Z' || title.contains('Enumerator Observation')) && enumeratorObservationWidget != null) {
          handledTitles.add(title);
          sectionSlivers.add(enumeratorObservationWidget!);
          continue;
        }

        if (sections.containsKey(title)) {
          // For Section O, filter out O-01 and O-02 if schemeMatrixWidget handles them
          final sectionQs = sections[title]!;
          final filteredQs =
              (code == 'O' || code == 'SEC-O') && schemeMatrixWidget != null
              ? sectionQs
                    .where(
                      (q) =>
                          q.id != 'cf094f24-5672-42be-8de1-9752cc08d93c' &&
                          q.id != 'd4f5d4b5-505d-4046-aacc-4ef39210da52',
                    )
                    .toList()
              : sectionQs;
          if (filteredQs.isNotEmpty) {
            handledTitles.add(title);
            sectionSlivers.add(
              _buildSectionSliver(
                context,
                theme,
                title,
                filteredQs,
                visibleQuestions,
              ),
            );
          } else {
            handledTitles.add(title);
          }
        }
      }

      // Fallback: emit any section titles not covered by orderedSections
      for (final entry in sections.entries) {
        if (!handledTitles.contains(entry.key)) {
          sectionSlivers.add(
            _buildSectionSliver(
              context,
              theme,
              entry.key,
              entry.value,
              visibleQuestions,
            ),
          );
        }
      }
    } else {
      // No orderedSections provided — fall back to original behaviour:
      // render question sections in the order they appear, then pestWidget last.
      for (final entry in sections.entries) {
        sectionSlivers.add(
          _buildSectionSliver(
            context,
            theme,
            entry.key,
            entry.value,
            visibleQuestions,
          ),
        );
      }
      if (pestWidget != null) {
        sectionSlivers.add(pestWidget!);
      }
      if (livestockWidget != null) {
        sectionSlivers.add(livestockWidget!);
      }
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isReadOnly)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: unansweredRequired > 0
                          ? AppTheme.warningContainer
                          : AppTheme.successContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          unansweredRequired > 0
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_rounded,
                          color: unansweredRequired > 0
                              ? AppTheme.warning
                              : AppTheme.success,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                unansweredRequired > 0
                                    ? '$unansweredRequired required question(s) unanswered'
                                    : 'All required questions answered',
                                style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: unansweredRequired > 0
                                      ? AppTheme.warning
                                      : AppTheme.success,
                                ),
                              ),
                              Text(
                                unansweredRequired > 0
                                    ? 'Please go back and complete the required fields'
                                    : 'Review your answers and submit when ready',
                                style: GoogleFonts.manrope(
                                  fontSize: 11,
                                  color: unansweredRequired > 0
                                      ? AppTheme.warning.withAlpha(204)
                                      : AppTheme.success.withAlpha(204),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (!isReadOnly) const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        ...sectionSlivers.map((w) => SliverToBoxAdapter(child: w)),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _buildSectionSliver(
    BuildContext context,
    ThemeData theme,
    String sectionTitle,
    List<SurveyQuestion> sectionQuestions,
    List<SurveyQuestion> visibleQuestions,
  ) {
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
                Text(
                  sectionTitle,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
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
              children: sectionQuestions.asMap().entries.map((e) {
                final idx = e.key;
                final q = e.value;
                final globalIndex = visibleQuestions.indexOf(q);
                final ans = answers[q.id];
                final isAnswered =
                    ans != null &&
                    (ans is! String || (ans).isNotEmpty) &&
                    (ans is! List || (ans).isNotEmpty);

                return Column(
                  children: [
                    InkWell(
                      onTap: onEditQuestion != null && !isReadOnly
                          ? () => onEditQuestion!(globalIndex)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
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
                                color: !isAnswered && q.isRequired
                                    ? AppTheme.error
                                    : isAnswered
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
                                    q.questionText,
                                    style: GoogleFonts.manrope(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  isAnswered
                                      ? Text(
                                          _formatAnswer(ans),
                                          style: GoogleFonts.manrope(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        )
                                      : Text(
                                          q.isRequired
                                              ? 'Not answered — Required'
                                              : 'Not answered',
                                          style: GoogleFonts.manrope(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: q.isRequired
                                                ? AppTheme.error
                                                : theme.colorScheme.outline,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (!isReadOnly)
                              Icon(
                                Icons.edit_rounded,
                                size: 14,
                                color: theme.colorScheme.outline,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (idx < sectionQuestions.length - 1)
                      Divider(
                        height: 1,
                        indent: 32,
                        color: theme.colorScheme.outlineVariant,
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _formatAnswer(dynamic ans) {
    if (ans is List) return (ans).join(', ');
    if (ans is Map) {
      // Q-G-03 / Q-G-09 specify answer format
      if (ans.containsKey('selections')) {
        final selections = (ans['selections'] as List?)?.cast<String>() ?? [];
        final specifyText = (ans['specifyText'] as String?) ?? '';
        final base = selections.join(', ');
        if (specifyText.isNotEmpty) return '$base (Specify: $specifyText)';
        return base;
      }
      // GPS answer format
      if (ans.containsKey('lat')) {
        return 'GPS: ${(ans['lat'] as double).toStringAsFixed(4)}, ${(ans['lng'] as double).toStringAsFixed(4)}';
      }
    }
    if (ans is String && ans.startsWith('photo_captured_')) {
      return 'Photo captured ✓';
    }
    return ans.toString();
  }
}
