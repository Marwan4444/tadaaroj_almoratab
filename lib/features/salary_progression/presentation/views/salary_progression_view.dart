import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/calculation_models.dart';
import '../../../../models/employee.dart';
import '../../../form134_print/presentation/views/form134_view.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../../../history/presentation/widgets/history_section.dart';
import '../../../../models/progression_history_item.dart';
import '../cubit/salary_progression_cubit.dart';
import '../cubit/salary_progression_state.dart';
import '../widgets/employee_info_card.dart';
import '../widgets/salary_bottom_action_bar.dart';
import '../widgets/salary_progression_skeleton.dart';
import '../widgets/salary_progression_table.dart';
import '../widgets/search_and_header_bar.dart';
import '../widgets/special_events_section.dart';
import 'mobile_search_home_view.dart';

class SalaryProgressionView extends StatelessWidget {
  const SalaryProgressionView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => SalaryProgressionCubit()..loadInitialData(),
        ),
        BlocProvider(
          create: (context) => HistoryCubit()..loadHistory(),
        ),
      ],
      child: const _SalaryProgressionContent(),
    );
  }
}

class _SalaryProgressionContent extends StatefulWidget {
  const _SalaryProgressionContent();

  @override
  State<_SalaryProgressionContent> createState() =>
      _SalaryProgressionContentState();
}

class _SalaryProgressionContentState extends State<_SalaryProgressionContent> {
  final _sapController = TextEditingController();
  final _initialBasicController = TextEditingController(text: '40');
  final _sapFocusNode = FocusNode();

  @override
  void dispose() {
    _sapController.dispose();
    _initialBasicController.dispose();
    _sapFocusNode.dispose();
    super.dispose();
  }

  void _triggerPrint(
      BuildContext context, Employee? employee, CalculationResult? result) {
    if (employee == null || result == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Form134View(employee: employee, result: result),
      ),
    );
  }

  Future<void> _onSelectHistoryItem(ProgressionHistoryItem item) async {
    _sapController.text = item.sapId.toString();
    _initialBasicController.text = item.initialBasic.toStringAsFixed(0);
    final cubit = context.read<SalaryProgressionCubit>();
    await cubit.searchBySap(item.sapId.toString());

    if (mounted && cubit.state.employee != null) {
      cubit.loadEmployeeProgression(
        employee: cubit.state.employee!,
        workNatureCategory: item.workNatureCategory,
        initialBasic: item.initialBasic,
        initialGrossBasic: item.initialGrossBasic,
        specialEvents: item.specialEvents,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SalaryProgressionCubit, SalaryProgressionState>(
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          );
        }

        // Auto-save to History when calculation is loaded successfully on Desktop
        if (state.status == SalaryProgressionStatus.loaded &&
            state.employee != null &&
            state.calculationResult != null) {
          context.read<HistoryCubit>().recordProgression(
                employee: state.employee!,
                workNatureCategory: state.workNatureCategory,
                initialBasic: state.initialBasic,
                initialGrossBasic: state.initialGrossBasic,
                specialEvents: state.specialEvents,
              );
        }
      },
      builder: (context, state) {
        final employee = state.employee;
        final calcResult = state.calculationResult;

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyP, control: true): () =>
                _triggerPrint(context, employee, calcResult),
          },
          child: Focus(
            autofocus: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // If Screen width < 850 => Render Dedicated Mobile Search & Home Page
                if (constraints.maxWidth < 850) {
                  return const MobileSearchHomeView();
                }

                // If Screen width >= 850 => Render Desktop Layout (100% Preserved)
                return _buildDesktopScaffold(
                    context, state, employee, calcResult);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildDesktopScaffold(
    BuildContext context,
    SalaryProgressionState state,
    Employee? employee,
    CalculationResult? calcResult,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Search & Header Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: SearchAndHeaderBar(
                sapController: _sapController,
                sapFocusNode: _sapFocusNode,
              ),
            ),

            // Main Content Body
            Expanded(
              child: state.status == SalaryProgressionStatus.loading
                  // ── Loading: إظهار Skeleton أو مؤشر بسيط حسب الحالة ──
                  ? employee != null
                      // عند إعادة الحساب: skeleton يحاكي شكل الجدول
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Employee Card يظل ظاهراً أثناء إعادة الحساب
                              EmployeeInfoCard(
                                employee: employee,
                                initialBasicController: _initialBasicController,
                              ),
                              const SizedBox(height: 8),
                              const SpecialEventsSection(),
                              const SizedBox(height: 8),
                              // Skeleton بدلاً من الجدول
                              const Expanded(child: SalaryTableSkeleton()),
                            ],
                          ),
                        )
                      // عند التحميل الأولي (لا يوجد موظف بعد): مؤشر بسيط
                      : const Center(child: CircularProgressIndicator())
                  : employee == null
                      ? _buildEmptyState()
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Employee Card
                              EmployeeInfoCard(
                                employee: employee,
                                initialBasicController: _initialBasicController,
                              ),
                              const SizedBox(height: 8),

                              // Special Events Chips
                              const SpecialEventsSection(),
                              const SizedBox(height: 8),

                              // Progression Table
                              if (calcResult != null)
                                Expanded(
                                  child: SalaryProgressionTable(
                                      result: calcResult),
                                ),
                            ],
                          ),
                        ),
            ),

            // Bottom Action Bar when employee is loaded
            if (employee != null && calcResult != null)
              SalaryBottomActionBar(
                employee: employee,
                result: calcResult,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.search_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'قم بالبحث عن موظف برقم الساب أو الاسم',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'ادخل رقم الساب في الحقل بالأعلى أو اضغط "بحث بالاسم" لبدء استعراض تدرج المرتب، أو اختر من العمليات السابقة بالأسفل',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),

              // Recent Progression History Section on Desktop
              HistorySection(
                onSelectHistoryItem: _onSelectHistoryItem,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
