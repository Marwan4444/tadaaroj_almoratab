import 'package:equatable/equatable.dart';
import '../../../../models/employee.dart';
import '../../../../models/bonus_rule.dart';
import '../../../../models/calculation_models.dart';
import '../../../../services/calculation_engine.dart';

enum SalaryProgressionStatus { initial, loading, loaded, error }

class SalaryProgressionState extends Equatable {
  final SalaryProgressionStatus status;
  final Employee? employee;
  final CalculationResult? calculationResult;
  final List<BonusRule> bonusRules;
  final List<SpecialEvent> specialEvents;
  final double initialBasic;
  final String? initialDegreeName;
  final double? initialGrossBasic;
  final int workNatureCategory;
  final int totalEmployeesCount;
  final String? errorMessage;
  final List<Employee> searchResults;
  final bool isSearchingByName;

  const SalaryProgressionState({
    this.status = SalaryProgressionStatus.initial,
    this.employee,
    this.calculationResult,
    this.bonusRules = const [],
    this.specialEvents = const [],
    this.initialBasic = 40.0,
    this.initialDegreeName,
    this.initialGrossBasic,
    this.workNatureCategory = 3,
    this.totalEmployeesCount = 0,
    this.errorMessage,
    this.searchResults = const [],
    this.isSearchingByName = false,
  });

  SalaryProgressionState copyWith({
    SalaryProgressionStatus? status,
    Employee? employee,
    CalculationResult? calculationResult,
    bool clearEmployee = false,
    List<BonusRule>? bonusRules,
    List<SpecialEvent>? specialEvents,
    double? initialBasic,
    String? initialDegreeName,
    bool clearInitialDegreeName = false,
    double? initialGrossBasic,
    bool clearInitialGrossBasic = false,
    int? workNatureCategory,
    int? totalEmployeesCount,
    String? errorMessage,
    bool clearError = false,
    List<Employee>? searchResults,
    bool? isSearchingByName,
  }) {
    return SalaryProgressionState(
      status: status ?? this.status,
      employee: clearEmployee ? null : (employee ?? this.employee),
      calculationResult: clearEmployee ? null : (calculationResult ?? this.calculationResult),
      bonusRules: bonusRules ?? this.bonusRules,
      specialEvents: specialEvents ?? this.specialEvents,
      initialBasic: initialBasic ?? this.initialBasic,
      initialDegreeName: clearInitialDegreeName ? null : (initialDegreeName ?? this.initialDegreeName),
      initialGrossBasic: clearInitialGrossBasic ? null : (initialGrossBasic ?? this.initialGrossBasic),
      workNatureCategory: workNatureCategory ?? this.workNatureCategory,
      totalEmployeesCount: totalEmployeesCount ?? this.totalEmployeesCount,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchResults: searchResults ?? this.searchResults,
      isSearchingByName: isSearchingByName ?? this.isSearchingByName,
    );
  }

  @override
  List<Object?> get props => [
        status,
        employee,
        calculationResult,
        bonusRules,
        specialEvents,
        initialBasic,
        initialDegreeName,
        initialGrossBasic,
        workNatureCategory,
        totalEmployeesCount,
        errorMessage,
        searchResults,
        isSearchingByName,
      ];
}
