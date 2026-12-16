import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../models/bonus_rule.dart';
import '../cubit/admin_cubit.dart';
import '../cubit/admin_state.dart';

class AdminView extends StatelessWidget {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdminCubit()..loadRules(),
      child: const _AdminContent(),
    );
  }
}

class _AdminContent extends StatefulWidget {
  const _AdminContent();

  @override
  State<_AdminContent> createState() => _AdminContentState();
}

class _AdminContentState extends State<_AdminContent> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 750;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          AppStrings.adminScreenTitle,
          style: TextStyle(
            fontFamily: 'Segoe UI',
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<AdminCubit, AdminState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == AdminStatus.loading && state.bonusRules.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final allRules = state.bonusRules;
          final rules = _searchQuery.trim().isEmpty
              ? allRules
              : allRules.where((r) {
                  return r.year.toString().contains(_searchQuery) ||
                      r.name.contains(_searchQuery) ||
                      r.bonusType.contains(_searchQuery);
                }).toList();

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 12 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Header & Add Button
                  _buildHeaderCard(context, isMobile, allRules),

                  const SizedBox(height: 10),

                  // Search field if rules > 5
                  if (allRules.length > 5) ...[
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'البحث عن سنة أو اسم العلاوة...',
                        hintStyle: const TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: AppColors.primary,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onChanged: (val) {
                        setState(() => _searchQuery = val.trim());
                      },
                    ),
                    const SizedBox(height: 10),
                  ],

                  // Content (Cards on Mobile vs Full Table on Desktop)
                  Expanded(
                    child: rules.isEmpty
                        ? _buildEmptyState()
                        : (isMobile
                            ? _buildMobileRulesList(context, rules, allRules)
                            : _buildDesktopRulesTable(context, rules, allRules)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(
    BuildContext context,
    bool isMobile,
    List<BonusRule> allRules,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x050F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'قواعد ونسب العلاوات السنوية',
                            style: TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'إجمالي السنوات المسجلة: ${allRules.length} سنة',
                            style: const TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmResetDefaults(context),
                        icon: const Icon(Icons.restore_rounded, size: 16, color: Color(0xFFD97706)),
                        label: const Text(
                          'استعادة الافتراضي',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontWeight: FontWeight.bold,
                            fontSize: 11.5,
                            color: Color(0xFFD97706),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFDE68A)),
                          backgroundColor: const Color(0xFFFFFBEB),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _showAddEditRuleDialog(context, null, allRules),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text(
                          'إضافة سنة جديدة',
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'قواعد ونسب العلاوات السنوية',
                        style: TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'إجمالي السنوات المسجلة: ${allRules.length} سنة • يمكنك إضافة سنة جديدة أو تعديل النسب والحدود',
                        style: const TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _confirmResetDefaults(context),
                  icon: const Icon(Icons.restore_rounded, size: 18, color: Color(0xFFD97706)),
                  label: const Text(
                    'استعادة الافتراضي',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFDE68A)),
                    backgroundColor: const Color(0xFFFFFBEB),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () =>
                      _showAddEditRuleDialog(context, null, allRules),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text(
                    'إضافة سنة علاوة جديدة',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // --- MOBILE: CLEAN RESPONSIVE CARDS LIST ---
  Widget _buildMobileRulesList(
    BuildContext context,
    List<BonusRule> rules,
    List<BonusRule> allRules,
  ) {
    return ListView.separated(
      itemCount: rules.length,
      separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final rule = rules[index];
        final isTable = rule.bonusType == 'جدول' || (rule.percentage == 0 && rule.minAmount == 0);
        final percentText = isTable ? 'جدول' : '${(rule.percentage * 100).toStringAsFixed(0)}%';

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x040F172A),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card Header: Year badge + Name + Type + Actions
              Row(
                children: [
                  // Year Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      rule.year.toString(),
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Name
                  Expanded(
                    child: Text(
                      rule.name,
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Type badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Text(
                      rule.bonusType,
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),

                  const SizedBox(width: 4),

                  // Edit button
                  IconButton(
                    tooltip: 'تعديل',
                    icon: const Icon(
                      Icons.edit_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                    onPressed: () =>
                        _showAddEditRuleDialog(context, rule, allRules),
                  ),

                  const SizedBox(width: 4),

                  // Delete button
                  IconButton(
                    tooltip: 'حذف',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppColors.error,
                    ),
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(),
                    onPressed: () => _confirmDeleteRule(context, rule),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 8),

              // Metrics Row
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _buildMetricPill(
                    icon: Icons.percent_rounded,
                    label: 'النسبة: $percentText',
                    color: AppColors.primary,
                    bgColor: AppColors.primaryLight,
                  ),
                  _buildMetricPill(
                    icon: Icons.arrow_downward_rounded,
                    label: isTable
                        ? 'القيم: {200*190*180}'
                        : 'أدنى: ${rule.minAmount.toStringAsFixed(0)} ج',
                    color: const Color(0xFF0F766E),
                    bgColor: const Color(0xFFF0FDFA),
                  ),
                  if (!isTable)
                    _buildMetricPill(
                      icon: Icons.arrow_upward_rounded,
                      label: rule.maxAmount != null
                          ? 'أقصى: ${rule.maxAmount!.toStringAsFixed(0)} ج'
                          : 'أقصى: بلا أقصى',
                      color: const Color(0xFF475569),
                      bgColor: const Color(0xFFF8FAFC),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetricPill({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // --- DESKTOP: FULL TABLE ---
  Widget _buildDesktopRulesTable(
    BuildContext context,
    List<BonusRule> rules,
    List<BonusRule> allRules,
  ) {
    return Card(
      elevation: 0.5,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
              ),
            ),
            child: const Row(
              children: [
                _TableHeader('السنة', 2),
                _TableHeader('اسم العلاوة', 3),
                _TableHeader('النسبة %', 2),
                _TableHeader('الحد الأدنى', 2),
                _TableHeader('الحد الأقصى', 2),
                _TableHeader('نوع العلاوة', 2),
                _TableHeader('إجراءات', 2),
              ],
            ),
          ),

          // Table Rows
          Expanded(
            child: ListView.separated(
              itemCount: rules.length,
              separatorBuilder: (ctx, idx) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final rule = rules[index];
                final isEven = index.isEven;
                final isTable = rule.bonusType == 'جدول' || (rule.percentage == 0 && rule.minAmount == 0);

                return Container(
                  color: isEven ? Colors.white : const Color(0xFFF8FAFC),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          rule.year.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Segoe UI',
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          rule.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          isTable ? 'جدول' : '${(rule.percentage * 100).toStringAsFixed(0)}%',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Segoe UI',
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          isTable
                              ? '{200*190*180}'
                              : '${rule.minAmount.toStringAsFixed(0)} ج',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: isTable ? 11.5 : 12.5,
                            fontWeight: isTable ? FontWeight.bold : FontWeight.normal,
                            color: isTable ? const Color(0xFF0F766E) : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          isTable
                              ? '-'
                              : (rule.maxAmount != null
                                  ? '${rule.maxAmount!.toStringAsFixed(0)} ج'
                                  : 'بلا أقصى'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              rule.bonusType,
                              style: const TextStyle(
                                fontFamily: 'Segoe UI',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              tooltip: 'تعديل',
                              onPressed: () => _showAddEditRuleDialog(
                                  context, rule, allRules),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: AppColors.error,
                              ),
                              tooltip: 'حذف',
                              onPressed: () =>
                                  _confirmDeleteRule(context, rule),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 48, color: Color(0xFF94A3B8)),
            SizedBox(height: 12),
            Text(
              'لم يتم العثور على أي سنة علاوة مطابقة للبحث',
              style: TextStyle(
                fontFamily: 'Segoe UI',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- ADD / EDIT BONUS RULE DIALOG (100% RESPONSIVE) ---
  Future<void> _showAddEditRuleDialog(
    BuildContext context,
    BonusRule? existingRule,
    List<BonusRule> rules,
  ) async {
    final isEdit = existingRule != null;
    final yearController = TextEditingController(
      text: isEdit
          ? existingRule.year.toString()
          : (rules.isNotEmpty ? (rules.last.year + 1).toString() : '2027'),
    );
    final nameController = TextEditingController(
      text: isEdit ? existingRule.name : 'علاوة ${yearController.text}',
    );
    final percentageController = TextEditingController(
      text: isEdit ? (existingRule.percentage * 100).toStringAsFixed(0) : '15',
    );
    final minAmountController = TextEditingController(
      text: isEdit ? existingRule.minAmount.toStringAsFixed(0) : '150',
    );
    final maxAmountController = TextEditingController(
      text: isEdit && existingRule.maxAmount != null
          ? existingRule.maxAmount!.toStringAsFixed(0)
          : '',
    );
    String bonusType = isEdit ? existingRule.bonusType : 'خاصة';

    try {
      await showDialog(
        context: context,
        builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isEdit
                          ? 'تعديل علاوة ${existingRule.year}'
                          : 'إضافة سنة علاوة جديدة',
                      style: const TextStyle(
                        fontFamily: 'Segoe UI',
                        fontWeight: FontWeight.bold,
                        fontSize: 15.5,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Year & Percentage in one Row
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: yearController,
                              enabled: !isEdit,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                fontFamily: 'Segoe UI',
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                labelText: 'السنة',
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onChanged: (y) {
                                if (!isEdit && y.isNotEmpty) {
                                  nameController.text = 'علاوة $y';
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: percentageController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                fontFamily: 'Segoe UI',
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                labelText: 'النسبة (%)',
                                suffixText: '%',
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Name Field
                      TextField(
                        controller: nameController,
                        style: const TextStyle(
                          fontFamily: 'Segoe UI',
                          fontSize: 13,
                        ),
                        decoration: InputDecoration(
                          labelText: 'اسم وبيان العلاوة',
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Min & Max in one Row
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: minAmountController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                fontFamily: 'Segoe UI',
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                labelText: 'الحد الأدنى',
                                suffixText: 'ج',
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: maxAmountController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                fontFamily: 'Segoe UI',
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                labelText: 'الحد الأقصى (اختياري)',
                                suffixText: 'ج',
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Bonus Type Selector
                      DropdownButtonFormField<String>(
                        initialValue: ['خاصة', 'استثنائية', 'جدول', 'غلاء', 'أخرى'].contains(bonusType)
                            ? bonusType
                            : 'خاصة',
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'نوع وتصنيف العلاوة',
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'خاصة', child: Text('علاوة خاصة')),
                          DropdownMenuItem(value: 'استثنائية', child: Text('علاوة استثنائية')),
                          DropdownMenuItem(value: 'جدول', child: Text('علاوة جدول')),
                          DropdownMenuItem(value: 'غلاء', child: Text('علاوة غلاء معيشة')),
                          DropdownMenuItem(value: 'أخرى', child: Text('أخرى')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => bonusType = val);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    final year = int.tryParse(yearController.text.trim());
                    final name = nameController.text.trim();
                    final percent =
                        double.tryParse(percentageController.text.trim());
                    final minAmt =
                        double.tryParse(minAmountController.text.trim());
                    final maxAmtText = maxAmountController.text.trim();
                    final maxAmt = maxAmtText.isEmpty
                        ? null
                        : double.tryParse(maxAmtText);

                    if (year == null ||
                        name.isEmpty ||
                        percent == null ||
                        minAmt == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('يرجى ملء جميع الحقول المطلوبة بشكل صحيح'),
                          backgroundColor: AppColors.error,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                      return;
                    }

                    // معالجة ذكية للنسبة المئوية: إذا دخل المستخدم 15 أو 0.15 كلاهما يُحسب 0.15 (15%)
                    double normalizedPercent = percent;
                    if (normalizedPercent > 1.0) {
                      normalizedPercent = normalizedPercent / 100.0;
                    }

                    final rule = BonusRule(
                      year: year,
                      name: name,
                      percentage: normalizedPercent,
                      minAmount: minAmt,
                      maxAmount: maxAmt,
                      bonusType: bonusType,
                    );

                    context.read<AdminCubit>().saveRule(rule);
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    'حفظ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  } finally {
      yearController.dispose();
      nameController.dispose();
      percentageController.dispose();
      minAmountController.dispose();
      maxAmountController.dispose();
    }
  }

  void _confirmDeleteRule(BuildContext context, BonusRule rule) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 22),
              SizedBox(width: 8),
              Text(
                'تأكيد الحذف',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text(
            'هل أنت متأكد من حذف قاعدة علاوة ${rule.year} (${rule.name} - ${rule.bonusType})؟',
            style: const TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                context.read<AdminCubit>().deleteRule(rule.year, rule.bonusType);
                Navigator.pop(ctx);
              },
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  void _confirmResetDefaults(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.restore_rounded, color: Color(0xFFD97706), size: 22),
              SizedBox(width: 8),
              Text(
                'استعادة القواعد الافتراضية',
                style: TextStyle(
                  fontFamily: 'Segoe UI',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: const Text(
            'هل أنت متأكد من استعادة كافة قواعد ونسب العلاوات إلى القيم الافتراضية القياسية؟ سيتم التراجع عن أي تعديلات مخصصة تم إجراؤها.',
            style: TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                context.read<AdminCubit>().resetToDefaults();
                Navigator.pop(ctx);
              },
              child: const Text('استعادة الآن'),
            ),
          ],
        );
      },
    );
  }
}

class _TableHeader extends StatelessWidget {
  final String text;
  final int flex;

  const _TableHeader(this.text, this.flex);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Segoe UI',
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
