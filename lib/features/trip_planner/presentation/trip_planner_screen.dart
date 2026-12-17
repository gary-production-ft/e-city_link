import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_radius.dart';
import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/models/models.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/providers/transit_providers.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/map/transit_map_view.dart';
import '../../../shared/widgets/widgets.dart';

class TripPlannerScreen extends ConsumerStatefulWidget {
  const TripPlannerScreen({super.key});

  @override
  ConsumerState<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends ConsumerState<TripPlannerScreen> {
  final TextEditingController _originController =
      TextEditingController(text: 'CBS');
  final TextEditingController _destController =
      TextEditingController(text: 'College Road');

  bool _leaveNow = true;
  TimeOfDay _departTime = TimeOfDay.now();
  bool _isLoading = false;
  String? _errorMessage;
  List<JourneyPlan> _plans = const <JourneyPlan>[];
  int _selectedPlanIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  @override
  void dispose() {
    _originController.dispose();
    _destController.dispose();
    super.dispose();
  }

  void _swap() {
    final String temp = _originController.text;
    _originController.text = _destController.text;
    _destController.text = temp;
    _search();
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _departTime,
    );
    if (picked != null) {
      setState(() {
        _leaveNow = false;
        _departTime = picked;
      });
      await _search();
    }
  }

  Future<void> _search() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final DateTime now = DateTime.now();
      final DateTime departAt = _leaveNow
          ? now
          : DateTime(
              now.year,
              now.month,
              now.day,
              _departTime.hour,
              _departTime.minute,
            );
      final List<JourneyPlan> results =
          await ref.read(journeyRepositoryProvider).planJourney(
                originName: _originController.text,
                destinationName: _destController.text,
                departAt: departAt,
              );
      if (!mounted) return;
      setState(() {
        _plans = results;
        _selectedPlanIndex = 0;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = context.l10n.errorGenericMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPlan)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: <Widget>[
          AppCard(
            child: Column(
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: AppTextField(
                        label: l10n.plannerOriginLabel,
                        controller: _originController,
                        hintText: l10n.plannerOriginHint,
                        prefixIcon: const Icon(LucideIcons.circleDot, size: 18),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    SizedBox(
                      width: AppSpacing.touchTargetMin,
                      height: AppSpacing.touchTargetMin,
                      child: IconButton(
                        tooltip: l10n.plannerSwap,
                        icon: const Icon(LucideIcons.arrowUpDown),
                        onPressed: _swap,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: l10n.plannerDestLabel,
                  controller: _destController,
                  hintText: l10n.plannerDestHint,
                  prefixIcon: const Icon(LucideIcons.mapPin, size: 18),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    ChoiceChip(
                      label: Text(l10n.plannerLeaveNow),
                      selected: _leaveNow,
                      onSelected: (_) {
                        setState(() => _leaveNow = true);
                        _search();
                      },
                    ),
                    ChoiceChip(
                      label: Text(
                        '${l10n.plannerDepartAt} (${_departTime.format(context)})',
                      ),
                      selected: !_leaveNow,
                      onSelected: (_) => _pickTime(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: l10n.plannerFindRoutes,
                  icon: LucideIcons.search,
                  isLoading: _isLoading,
                  expand: true,
                  onPressed: _search,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          if (_isLoading)
            const Column(
              children: <Widget>[
                SkeletonLoader(height: 110),
                SizedBox(height: AppSpacing.sm),
                SkeletonLoader(height: 110),
              ],
            )
          else if (_errorMessage != null)
            ErrorState(
              title: l10n.errorGenericTitle,
              message: _errorMessage!,
              retryLabel: l10n.actionRetry,
              onRetry: _search,
            )
          else if (_plans.isEmpty)
            EmptyState(
              title: l10n.plannerEmptyTitle,
              message: l10n.plannerEmptyMessage,
              icon: LucideIcons.navigation,
            )
          else ...<Widget>[
            SectionHeader(title: l10n.plannerItineraries),
            const SizedBox(height: AppSpacing.sm),
            ...List<Widget>.generate(_plans.length, (index) {
              final JourneyPlan plan = _plans[index];
              final bool selected = index == _selectedPlanIndex;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  onTap: () => setState(() => _selectedPlanIndex = index),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            l10n.plannerTotalDuration(plan.totalDurationMinutes),
                            style: AppTypography.tabularNumeric(
                              theme.textTheme.titleLarge,
                              color: selected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${plan.departureTimeLabel} → ${plan.arrivalTimeLabel}',
                            style: AppTypography.tabularNumeric(
                              theme.textTheme.labelLarge,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          for (final JourneySegment seg in plan.segments)
                            if (seg.mode == JourneySegmentMode.bus &&
                                seg.routeNumber != null)
                              RouteNumberBadge(
                                routeNumber: seg.routeNumber!,
                                compact: true,
                              ),
                          Text(
                            plan.transfers == 0
                                ? l10n.plannerTransfersNone
                                : l10n.plannerTransfersCount(plan.transfers),
                            style: theme.textTheme.bodySmall,
                          ),
                          Text(
                            '• ${l10n.plannerWalkDuration(plan.walkingMinutes)}',
                            style: theme.textTheme.bodySmall,
                          ),
                          Text(
                            '• ₹${plan.totalFareInr}',
                            style: AppTypography.tabularNumeric(
                              theme.textTheme.labelLarge,
                            ),
                          ),
                        ],
                      ),
                      if (selected) ...<Widget>[
                        const Divider(height: AppSpacing.lg),
                        ...plan.segments.map((seg) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xs,
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  seg.mode == JourneySegmentMode.walk
                                      ? LucideIcons.footprints
                                      : LucideIcons.bus,
                                  size: 16,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    seg.instruction,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                                Text(
                                  l10n.etaMinutes(seg.durationMinutes),
                                  style: AppTypography.tabularNumeric(
                                    theme.textTheme.labelMedium,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              );
            }),

            // Map preview for selected itinerary
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: AppRadius.cardBorder,
              child: SizedBox(
                height: 200,
                child: _buildPlanMapPreview(_plans[_selectedPlanIndex]),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlanMapPreview(JourneyPlan plan) {
    final List<TransitMapPolyline> polylines = plan.segments
        .where((s) => s.polyline.length >= 2)
        .map(
          (s) => TransitMapPolyline(
            points: s.polyline,
            isDashed: s.mode == JourneySegmentMode.walk,
          ),
        )
        .toList(growable: false);

    final GeoPoint center = polylines.isNotEmpty
        ? polylines.first.points[polylines.first.points.length ~/ 2]
        : const GeoPoint(19.9975, 73.7898);

    return TransitMapView.standard(
      center: center,
      zoom: 12.4,
      polylines: polylines,
      interactive: false,
    );
  }
}
