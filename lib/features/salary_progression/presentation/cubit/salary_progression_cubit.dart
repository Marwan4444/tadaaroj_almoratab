import 'dart:math' as math;
import 'package:flutter/foundation.dart'; // compute()
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../models/employee.dart';
import '../../../../models/bonus_rule.dart';
import '../../../../models/calculation_models.dart';
import '../../../../services/calculation_engine.dart';
import '../../data/repositories/salary_repository.dart';
import 'salary_progression_state.dart';

// =============================================================================
// Top-level: بيانات تُمرَّر للـ Isolate (يجب أن تكون خارج الكلاس)
// =============================================================================

class _CalcArgs {
  final List<BonusRule> bonusRules;
  final DateTime hireDate;
  final double initialBasic;
  final String? initialDegreeName;
  final double? initialGrossBasic;
  final DateTime? birthDate;
  final int workNatureCategory;
  final List<SpecialEvent> specialEvents;
  final int lastYear;

  const _CalcArgs({
    required this.bonusRules,
    required this.hireDate,
    required this.initialBasic,
    this.initialDegreeName,
    this.initialGrossBasic,
    this.birthDate,
    required this.workNatureCategory,
    required this.specialEvents,
    required this.lastYear,
  });
}

/// دالة top-level — تعمل في Isolate منفصل بعيداً عن الـ UI Thread
CalculationResult _runCalculationInIsolate(_CalcArgs args) {
  final engine = SalaryCalculationEngine(bonusRules: args.bonusRules);
  return engine.calculate(
    hireDate: args.hireDate,
    initialBasic: args.initialBasic,
    initialDegreeName: args.initialDegreeName,
    initialGrossBasic: args.initialGrossBasic,
    birthDate: args.birthDate,
    workNatureCategory: args.workNatureCategory,
    specialEvents: args.specialEvents,
    lastYear: args.lastYear,
  );
}

// =============================================================================
// Cubit
// =============================================================================

class SalaryProgressionCubit extends Cubit<SalaryProgressionState> {
  final ISalaryRepository _repository;

  SalaryProgressionCubit({ISalaryRepository? repository})
      : _repository = repository ?? SalaryRepository(),
        super(const SalaryProgressionState());

  Future<void> loadInitialData() async {
    try {
      emit(state.copyWith(status: SalaryProgressionStatus.loading));
      final rules = await _repository.getBonusRules();
      final count = await _repository.getEmployeeCount();
      emit(state.copyWith(
        status: SalaryProgressionStatus.initial,
        bonusRules: rules,
        totalEmployeesCount: count,
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SalaryProgressionStatus.error,
        errorMessage: 'فشل تحميل البيانات الأساسية: ${e.toString()}',
      ));
    }
  }

  /// تحديث قواعد العلاوات وإعادة احتساب الموظف المفتوح فوراً
  Future<void> refreshRulesAndRecalculate() async {
    try {
      final rules = await _repository.getBonusRules();
      final count = await _repository.getEmployeeCount();
      emit(state.copyWith(
        bonusRules: rules,
        totalEmployeesCount: count,
      ));
      if (state.employee != null) {
        await recalculate();
      }
    } catch (_) {}
  }

  Future<void> searchBySap(String sapText) async {
    final trimmed = sapText.trim();
    if (trimmed.isEmpty) return;

    final sapId = int.tryParse(trimmed);
    if (sapId == null) {
      emit(state.copyWith(
        status: SalaryProgressionStatus.error,
        errorMessage: 'رقم الساب غير صحيح، يرجى كتابة أرقام فقط',
      ));
      return;
    }

    emit(state.copyWith(status: SalaryProgressionStatus.loading, clearError: true));

    try {
      final emp = await _repository.getEmployeeBySap(sapId);
      if (emp == null) {
        emit(state.copyWith(
          status: SalaryProgressionStatus.error,
          clearEmployee: true,
          errorMessage: 'لا يوجد موظف مسجل برقم الساب ($sapId)',
        ));
        return;
      }

      selectEmployee(emp);
    } catch (e) {
      emit(state.copyWith(
        status: SalaryProgressionStatus.error,
        errorMessage: 'خطأ أثناء البحث عن الموظف: ${e.toString()}',
      ));
    }
  }

  void selectEmployee(Employee emp) {
    emit(state.copyWith(
      employee: emp,
      specialEvents: [],
      clearError: true,
    ));
    recalculate(); // fire & forget — Loading state يُصدَر داخل recalculate
  }

  void loadEmployeeProgression({
    required Employee employee,
    required int workNatureCategory,
    required double initialBasic,
    String? initialDegreeName,
    double? initialGrossBasic,
    List<SpecialEvent>? specialEvents,
  }) {
    emit(state.copyWith(
      employee: employee,
      workNatureCategory: workNatureCategory,
      initialBasic: initialBasic,
      initialDegreeName: initialDegreeName,
      clearInitialDegreeName: initialDegreeName == null,
      initialGrossBasic: initialGrossBasic,
      clearInitialGrossBasic: initialGrossBasic == null,
      specialEvents: specialEvents ?? [],
      clearError: true,
    ));
    recalculate();
  }

  Future<void> searchEmployeesByName(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(searchResults: [], isSearchingByName: false));
      return;
    }

    emit(state.copyWith(isSearchingByName: true));
    try {
      final results = await _repository.searchEmployeesByName(trimmed, limit: 30);
      emit(state.copyWith(searchResults: results, isSearchingByName: false));
    } catch (e) {
      emit(state.copyWith(
        searchResults: [],
        isSearchingByName: false,
        errorMessage: 'خطأ أثناء البحث بالاسم',
      ));
    }
  }

  void clearSearchResults() {
    emit(state.copyWith(searchResults: [], isSearchingByName: false));
  }

  void updateInitialBasic(double basic) {
    emit(state.copyWith(initialBasic: basic));
    recalculate();
  }

  void updateInitialDegree(String degreeName) {
    emit(state.copyWith(initialDegreeName: degreeName));
    recalculate();
  }

  void updateInitialBasicAndDegree(double basic, String degreeName) {
    emit(state.copyWith(initialBasic: basic, initialDegreeName: degreeName));
    recalculate();
  }

  void updateInitialGrossBasic(double? gross) {
    emit(state.copyWith(initialGrossBasic: gross, clearInitialGrossBasic: gross == null));
    recalculate();
  }

  void updateWorkNatureCategory(int category) {
    emit(state.copyWith(workNatureCategory: category));
    recalculate();
  }

  Future<void> updateHireDate(String newHireDate, {bool persistInDatabase = true}) async {
    if (state.employee == null) return;
    final updatedEmployee = state.employee!.copyWith(hireDate: newHireDate);
    emit(state.copyWith(employee: updatedEmployee));

    if (persistInDatabase) {
      try {
        await _repository.updateEmployeeHireDate(state.employee!.sapId, newHireDate);
      } catch (_) {}
    }

    await recalculate();
  }

  void addSpecialEvent(SpecialEvent event) {
    final updatedList = List<SpecialEvent>.from(state.specialEvents)..add(event);
    emit(state.copyWith(specialEvents: updatedList));
    recalculate();
  }

  void updateSpecialEvent(int index, SpecialEvent updatedEvent) {
    if (index < 0 || index >= state.specialEvents.length) return;
    final updatedList = List<SpecialEvent>.from(state.specialEvents);
    updatedList[index] = updatedEvent;
    emit(state.copyWith(specialEvents: updatedList));
    recalculate();
  }

  void removeSpecialEvent(int index) {
    if (index < 0 || index >= state.specialEvents.length) return;
    final updatedList = List<SpecialEvent>.from(state.specialEvents)..removeAt(index);
    emit(state.copyWith(specialEvents: updatedList));
    recalculate();
  }

  void clearSpecialEvents() {
    emit(state.copyWith(specialEvents: []));
    recalculate();
  }

  /// ═══════════════════════════════════════════════════════════════════
  /// الحساب الرئيسي — يعمل في Background Isolate منفصل عن الـ UI Thread
  /// بهذا الشكل لا يحدث أي تجميد للشاشة حتى على الأجهزة الضعيفة
  /// ═══════════════════════════════════════════════════════════════════
  Future<void> recalculate() async {
    if (state.employee == null) return;

    // إصدار حالة loading لإظهار الـ Skeleton
    emit(state.copyWith(
      status: SalaryProgressionStatus.loading,
      clearError: true,
    ));

    try {
      final employee = state.employee!;

      // دمج وتطبيع قواعد العلاوات عبر محرك الحسابات
      final completeRules = Form134Calculator.completeAndNormalizeRules(state.bonusRules);

      // استخراج تواريخ الموظف المحللة
      final hireDate = employee.parsedHireDate ?? DateTime(2000, 1, 1);
      final birthDate = employee.parsedBirthDate;

      final lastYear = completeRules.isNotEmpty
          ? math.max(2026, completeRules.map((r) => r.year).reduce(math.max))
          : 2026;

      // ═══════════════════════════════════════════
      // الحساب الثقيل يعمل في Background Isolate
      // ═══════════════════════════════════════════
      final result = await compute<_CalcArgs, CalculationResult>(
        _runCalculationInIsolate,
        _CalcArgs(
          bonusRules: completeRules,
          hireDate: hireDate,
          initialBasic: state.initialBasic,
          initialDegreeName: state.initialDegreeName,
          initialGrossBasic: state.initialGrossBasic,
          birthDate: birthDate,
          workNatureCategory: state.workNatureCategory,
          specialEvents: state.specialEvents,
          lastYear: lastYear,
        ),
      );

      // التحقق من أن الـ Cubit لم يُغلق قبل إصدار النتيجة
      if (!isClosed) {
        emit(state.copyWith(
          status: SalaryProgressionStatus.loaded,
          calculationResult: result,
          clearError: true,
        ));
      }
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(
          status: SalaryProgressionStatus.error,
          errorMessage: 'خطأ أثناء احتساب المرتب: ${e.toString()}',
        ));
      }
    }
  }
}
