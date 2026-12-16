import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../models/employee.dart';
import '../../../../models/progression_history_item.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../../../history/presentation/widgets/history_section.dart';
import '../cubit/salary_progression_cubit.dart';
import '../cubit/salary_progression_state.dart';
import '../widgets/mobile/employee_search_result_card.dart';
import '../widgets/mobile/mobile_developer_footer.dart';
import '../widgets/mobile/mobile_home_header.dart';
import 'mobile_progression_detail_view.dart';

class MobileSearchHomeView extends StatefulWidget {
  const MobileSearchHomeView({super.key});

  @override
  State<MobileSearchHomeView> createState() => _MobileSearchHomeViewState();
}

class _MobileSearchHomeViewState extends State<MobileSearchHomeView> {
  final _sapController = TextEditingController();
  final _nameController = TextEditingController();
  final _sapFocusNode = FocusNode();
  final _nameFocusNode = FocusNode();

  int _searchModeIndex = 0; // 0: By SAP, 1: By Name
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _sapController.dispose();
    _nameController.dispose();
    _sapFocusNode.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _onNameChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<SalaryProgressionCubit>().searchEmployeesByName(query);
      }
    });
  }

  Future<void> _performSapSearch() async {
    final sapText = _sapController.text.trim();
    if (sapText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('يرجى إدخال رقم الساب أولاً'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final cubit = context.read<SalaryProgressionCubit>();
    await cubit.searchBySap(sapText);

    if (mounted && cubit.state.employee != null) {
      context.read<HistoryCubit>().recordProgression(
            employee: cubit.state.employee!,
            workNatureCategory: cubit.state.workNatureCategory,
            initialBasic: cubit.state.initialBasic,
            initialGrossBasic: cubit.state.initialGrossBasic,
            specialEvents: cubit.state.specialEvents,
          );
      _navigateToDetail();
    }
  }

  void _onSelectEmployee(Employee emp) {
    final cubit = context.read<SalaryProgressionCubit>();
    cubit.selectEmployee(emp);
    context.read<HistoryCubit>().recordProgression(
          employee: emp,
          workNatureCategory: cubit.state.workNatureCategory,
          initialBasic: cubit.state.initialBasic,
          initialGrossBasic: cubit.state.initialGrossBasic,
          specialEvents: cubit.state.specialEvents,
        );
    _navigateToDetail();
  }

  Future<void> _onSelectHistoryItem(ProgressionHistoryItem item) async {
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

      context.read<HistoryCubit>().recordProgression(
            employee: cubit.state.employee!,
            workNatureCategory: item.workNatureCategory,
            initialBasic: item.initialBasic,
            initialGrossBasic: item.initialGrossBasic,
            specialEvents: item.specialEvents,
          );
      _navigateToDetail();
    }
  }

  void _navigateToDetail() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<SalaryProgressionCubit>()),
            BlocProvider.value(value: context.read<HistoryCubit>()),
          ],
          child: const MobileProgressionDetailView(),
        ),
      ),
    );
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: SafeArea(
            child: Column(
              children: [
                // Top Header Card & Actions
                MobileHomeHeader(state: state),

                // Search Mode Switcher Tabs
                _buildSearchModeSwitcher(),

                // Search Body
                Expanded(
                  child: _searchModeIndex == 0
                      ? _buildSapSearchSection(state)
                      : _buildNameSearchSection(state),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchModeSwitcher() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              title: 'البحث برقم الساب',
              icon: Icons.pin_rounded,
              isSelected: _searchModeIndex == 0,
              onTap: () {
                setState(() => _searchModeIndex = 0);
              },
            ),
          ),
          Expanded(
            child: _buildTabButton(
              title: 'البحث بالاسم',
              icon: Icons.person_search_rounded,
              isSelected: _searchModeIndex == 1,
              onTap: () {
                setState(() => _searchModeIndex = 1);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- TAB 1: SEARCH BY SAP ID ---
  Widget _buildSapSearchSection(SalaryProgressionState state) {
    final isLoading = state.status == SalaryProgressionStatus.loading;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search Input Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'أدخل رقم الساب للموظف:',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                // SAP Input Field
                TextField(
                  controller: _sapController,
                  focusNode: _sapFocusNode,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                    color: AppColors.primary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'مثال: 10245',
                    hintStyle: const TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      letterSpacing: 0,
                      color: AppColors.textMuted,
                    ),
                    prefixIcon: const Icon(
                      Icons.tag_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    suffixIcon: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _sapController,
                      builder: (context, val, _) {
                        return val.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 20),
                                onPressed: () => _sapController.clear(),
                              )
                            : const SizedBox.shrink();
                      },
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                  ),
                  onSubmitted: (_) => _performSapSearch(),
                ),

                const SizedBox(height: 14),

                // Nature of Work Selector
                const Text(
                  'فئة طبيعة العمل:',
                  style: TextStyle(
                    fontFamily: 'Segoe UI',
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: state.workNatureCategory,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 1,
                      child: Text(
                        'فئة 1: مهندسين (90% طبيعة / 40% وقاية)',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: 'Segoe UI', fontSize: 12.5),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 2,
                      child: Text(
                        'فئة 2: إداريين (75% طبيعة / 40% وقاية)',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: 'Segoe UI', fontSize: 12.5),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 3,
                      child: Text(
                        'فئة 3: عمال (70% طبيعة / 40% وقاية)',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: 'Segoe UI', fontSize: 12.5),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 4,
                      child: Text(
                        'فئة 4: تشغيل (90% طبيعة / 50% وقاية)',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: 'Segoe UI', fontSize: 12.5),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 5,
                      child: Text(
                        'فئة 5: سائقين (110% طبيعة / 60% وقاية)',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamily: 'Segoe UI', fontSize: 12.5),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      context
                          .read<SalaryProgressionCubit>()
                          .updateWorkNatureCategory(val);
                    }
                  },
                ),

                const SizedBox(height: 16),

                // Submit Search Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : _performSapSearch,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.search_rounded, size: 20),
                    label: Text(
                      isLoading ? 'جاري البحث...' : 'بحث واستعراض التدرج المالي',
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Database Statistics & Features Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryLight.withValues(alpha: 0.6),
                  const Color(0xFFEFF6FF),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.storage_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.totalEmployeesCount > 0
                            ? 'قاعدة بيانات تضم ${state.totalEmployeesCount} موظفاً'
                            : 'قاعدة بيانات الموظفين جاهزة ومفهرسة',
                        style: const TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'احتساب فوري للعلاوات الدورية والمضمومة واستمارة 134 والسنوات التأمينية والمعاش.',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Progression History Section
          HistorySection(
            onSelectHistoryItem: _onSelectHistoryItem,
          ),

          const SizedBox(height: 16),

          // Developer Branding Footer
          const MobileDeveloperFooter(),
        ],
      ),
    );
  }

  // --- TAB 2: LIVE SEARCH BY NAME ---
  Widget _buildNameSearchSection(SalaryProgressionState state) {
    return Column(
      children: [
        // Name Search Input Field
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _nameController,
            focusNode: _nameFocusNode,
            autofocus: false,
            style: const TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'اكتب اسم الموظف (مثال: محمد، أحمد، محمود)...',
              hintStyle: const TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 13,
                color: AppColors.textMuted,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              suffixIcon: _nameController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _nameController.clear();
                        context.read<SalaryProgressionCubit>().clearSearchResults();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
            ),
            onChanged: (text) {
              setState(() {});
              _onNameChanged(text);
            },
          ),
        ),

        // Results List / Status
        Expanded(
          child: state.isSearchingByName
              ? const Center(child: CircularProgressIndicator())
              : state.searchResults.isEmpty
                  ? _buildNameSearchEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: state.searchResults.length,
                      separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final emp = state.searchResults[index];
                        return EmployeeSearchResultCard(
                          employee: emp,
                          onSelect: _onSelectEmployee,
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildNameSearchEmptyState() {
    final hasQuery = _nameController.text.trim().isNotEmpty;

    if (!hasQuery) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          children: [
            HistorySection(
              onSelectHistoryItem: _onSelectHistoryItem,
            ),
            const SizedBox(height: 16),
            const MobileDeveloperFooter(),
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
            const SizedBox(height: 12),
            const Text(
              'لم يتم العثور على موظف بهذا الاسم',
              style: TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'تأكد من كتابة الاسم بشكل صحيح أو جرب البحث برقم الساب',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
