import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../bloc/status_stats_bloc.dart';
import '../../bloc/status_stats_event.dart';
import '../../data/dashboard_repository.dart';
import '../status_statistics_page.dart';

/// Shows a compact status summary and opens the full statistics screen.
class StatusCard extends StatelessWidget {
  const StatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 16,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: SizedBox(
          height: 50,
          child: Row(
            children: [
              Image.asset(
                'lib/assets/icons/purchase_order.png',
                width: 50,
                height: 50,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Status Statistics',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.cardTitle,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => BlocProvider(
                              create: (_) => StatusStatsBloc(
                                DashboardRepository(
                                  Dio(BaseOptions(baseUrl: baseUrl)),
                                ),
                              )..add(const StatusStatsRequested()),
                              child: const StatusStatisticsPage(),
                            ),
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.showDetails,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Show details',
                          style: AppTextStyles.showDetails,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
