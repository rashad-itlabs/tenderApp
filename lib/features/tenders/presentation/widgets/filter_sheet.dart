import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/filter_section.dart';
import '../../../../core/widgets/misc.dart';
import '../../domain/entities/tender.dart';
import '../../domain/entities/tender_filter.dart';
import '../bloc/tender_filter/tender_filter_bloc.dart';
import '../tender_labels.dart';

/// Filtr pəncərəsini açır; "Göstər" basılarsa yeni filtri qaytarır.
Future<TenderFilter?> showTenderFilterSheet(BuildContext context, TenderFilter current) {
  return showModalBottomSheet<TenderFilter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => BlocProvider(
      create: (_) => sl<TenderFilterBloc>(param1: current)..add(const TenderFilterStarted()),
      child: const _FilterSheet(),
    ),
  );
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final bloc = context.read<TenderFilterBloc>();
    final bottom = MediaQuery.viewPaddingOf(context).bottom;

    return FractionallySizedBox(
      heightFactor: .94,
      child: BlocBuilder<TenderFilterBloc, TenderFilterState>(
        builder: (context, state) {
          final f = state.draft;
          final budget = RangeValues(f.budgetMin, f.budgetMax);
          return Column(
            children: [
              const SizedBox(height: 10),
              const SheetHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 14, AppSpacing.page, 4),
                child: Row(
                  children: [
                    Expanded(child: Text(l10n.filtersTitle, style: context.text.headlineSmall)),
                    AppLink(label: l10n.commonClear, fontSize: 14, onTap: () => bloc.add(const TenderFilterCleared())),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 24),
                  children: [
                    FilterSection(
                      title: l10n.filterCategory,
                      trailing: f.categories.isEmpty ? null : l10n.filterSelected(f.categories.length),
                      child: ChipWrap(
                        children: [
                          for (final c in state.visibleCategories)
                            AppChip(
                              label: c.code.label(l10n),
                              count: c.tenderCount,
                              style: AppChipStyle.soft,
                              selected: f.categories.contains(c.code),
                              onTap: () => bloc.add(TenderFilterCategoryToggled(c.code)),
                            ),
                          if (state.hiddenCategoryCount > 0)
                            AppChip(
                              label: l10n.moreCategories(state.hiddenCategoryCount),
                              style: AppChipStyle.soft,
                              onTap: () => bloc.add(const TenderFilterAllCategoriesShown()),
                            ),
                        ],
                      ),
                    ),
                    FilterSection(
                      title: l10n.filterPublished,
                      child: ChipWrap(
                        children: [
                          for (final v in PublishedPeriod.values)
                            AppChip(
                              label: v.label(l10n),
                              style: AppChipStyle.soft,
                              selected: f.period == v,
                              onTap: () => bloc.add(TenderFilterPeriodSelected(v)),
                            ),
                        ],
                      ),
                    ),
                    FilterSection(
                      title: l10n.filterStatus,
                      child: ChipWrap(
                        children: [
                          for (final v in DeadlineStatus.values)
                            AppChip(
                              label: v.label(l10n),
                              style: AppChipStyle.soft,
                              selected: f.status == v,
                              onTap: () => bloc.add(TenderFilterStatusSelected(v)),
                            ),
                        ],
                      ),
                    ),
                    FilterSection(
                      title: l10n.filterBudget,
                      trailing: _budgetLabel(budget),
                      child: Column(
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 4,
                              activeTrackColor: p.primary,
                              inactiveTrackColor: p.surfaceMuted,
                              thumbColor: AppColors.white,
                              overlayColor: p.primary.withValues(alpha: .12),
                              rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 11, elevation: 3),
                              showValueIndicator: ShowValueIndicator.never,
                            ),
                            child: RangeSlider(
                              values: budget,
                              max: AppConstants.budgetFilterMax,
                              divisions: 50,
                              onChanged: (v) => bloc.add(TenderFilterBudgetChanged(v.start, v.end)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              children: [
                                Text(Formatters.money(0), style: context.text.bodySmall),
                                const Spacer(),
                                Text('${Formatters.amount(AppConstants.budgetFilterMax)}+ ₼', style: context.text.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilterSection(
                      title: l10n.filterType,
                      child: ChipWrap(
                        children: [
                          for (final v in ProcurementType.values)
                            AppChip(
                              label: v.label(l10n),
                              style: AppChipStyle.soft,
                              selected: f.types.contains(v),
                              onTap: () => bloc.add(TenderFilterTypeToggled(v)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: p.surface,
                  border: Border(top: BorderSide(color: p.divider)),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(AppSpacing.page, 14, AppSpacing.page, bottom > 0 ? bottom : 16),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          label: l10n.commonReset,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).pop(f.clearSheet()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: AppButton(
                          label: state.count == null ? l10n.filtersTitle : l10n.showResults(state.count!),
                          loading: state.count == null && state.counting,
                          onPressed: () => Navigator.of(context).pop(f),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String? _budgetLabel(RangeValues v) {
    if (v.start <= 0 && v.end >= AppConstants.budgetFilterMax) return null;
    final end = v.end >= AppConstants.budgetFilterMax
        ? '${Formatters.amount(v.end)}+'
        : Formatters.amount(v.end);
    return '${Formatters.amount(v.start)} – $end ₼';
  }
}
