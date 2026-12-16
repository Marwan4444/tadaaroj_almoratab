import '../../../../models/employee.dart';
import '../../../../models/bonus_rule.dart';
import '../../../../services/database_service.dart';
import '../../../../services/calculation_engine.dart';

abstract class ISalaryRepository {
  Future<Employee?> getEmployeeBySap(int sapId);
  Future<List<Employee>> searchEmployeesByName(String query, {int limit = 20});
  Future<List<BonusRule>> getBonusRules();
  Future<int> getEmployeeCount();
  Future<void> updateEmployeeHireDate(int sapId, String newHireDate);
  Future<void> addBonusRule(BonusRule rule);
  Future<void> deleteBonusRule(int year, [String? bonusType]);
  Future<void> resetBonusRulesToDefaults();
}

class SalaryRepository implements ISalaryRepository {
  final DatabaseService _dbService;

  SalaryRepository({DatabaseService? dbService})
      : _dbService = dbService ?? DatabaseService();

  @override
  Future<Employee?> getEmployeeBySap(int sapId) =>
      _dbService.getEmployeeBySap(sapId);

  @override
  Future<List<Employee>> searchEmployeesByName(String query, {int limit = 20}) =>
      _dbService.searchEmployeesByName(query, limit: limit);

  @override
  Future<List<BonusRule>> getBonusRules() async {
    final dbRules = await _dbService.getBonusRules();
    final rules = dbRules.isNotEmpty ? dbRules : Form134Calculator.getDefaultBonusRules();
    return Form134Calculator.normalizeRules(rules);
  }

  @override
  Future<int> getEmployeeCount() => _dbService.getEmployeeCount();

  @override
  Future<void> updateEmployeeHireDate(int sapId, String newHireDate) =>
      _dbService.updateEmployeeHireDate(sapId, newHireDate);

  @override
  Future<void> addBonusRule(BonusRule rule) =>
      _dbService.addBonusRule(rule);

  @override
  Future<void> deleteBonusRule(int year, [String? bonusType]) =>
      _dbService.deleteBonusRule(year, bonusType);

  @override
  Future<void> resetBonusRulesToDefaults() =>
      _dbService.resetBonusRulesToDefaults();
}
