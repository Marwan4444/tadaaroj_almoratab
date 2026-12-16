import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../admin_settings/presentation/views/admin_view.dart';
import '../../cubit/salary_progression_cubit.dart';
import '../../cubit/salary_progression_state.dart';
import '../about_developer_dialog.dart';

class MobileHomeHeader extends StatelessWidget {
  final SalaryProgressionState state;

  const MobileHomeHeader({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Row(
        children: [
          // Logo / Train Icon
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryGradientStart, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.train_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          // App Titles
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'منظومة تدرج المرتبات والأجور',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'سكك حديد مصر • منطقة طنطا',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Admin Settings Action
          IconButton(
            tooltip: 'إدارة العلاوات',
            icon: const Icon(Icons.tune_rounded, size: 21),
            color: AppColors.textSecondary,
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF1F5F9),
              padding: const EdgeInsets.all(8),
            ),
            onPressed: () {
              final cubit = context.read<SalaryProgressionCubit>();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminView()),
              ).then((_) {
                cubit.refreshRulesAndRecalculate();
              });
            },
          ),
          const SizedBox(width: 6),
          // About Developer Action
          IconButton(
            tooltip: 'عن المنظومة والمطور',
            icon: const Icon(Icons.info_outline_rounded, size: 21),
            color: AppColors.primary,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primaryLight,
              padding: const EdgeInsets.all(8),
            ),
            onPressed: () => showAboutDeveloperDialog(context),
          ),
        ],
      ),
    );
  }
}
