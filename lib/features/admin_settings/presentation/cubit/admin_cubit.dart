import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../models/bonus_rule.dart';
import '../../../salary_progression/data/repositories/salary_repository.dart';
import 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  final ISalaryRepository _repository;

  AdminCubit({ISalaryRepository? repository})
      : _repository = repository ?? SalaryRepository(),
        super(const AdminState());

  Future<void> loadRules() async {
    emit(state.copyWith(status: AdminStatus.loading, clearMessages: true));
    try {
      final rules = await _repository.getBonusRules();
      emit(state.copyWith(
        status: AdminStatus.loaded,
        bonusRules: rules,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AdminStatus.error,
        errorMessage: 'فشل تحميل القواعد: ${e.toString()}',
      ));
    }
  }

  Future<void> saveRule(BonusRule rule) async {
    try {
      await _repository.addBonusRule(rule);
      await loadRules();
      emit(state.copyWith(successMessage: 'تم حفظ العلاوة بنجاح'));
    } catch (e) {
      emit(state.copyWith(
        status: AdminStatus.error,
        errorMessage: 'فشل حفظ العلاوة: ${e.toString()}',
      ));
    }
  }

  Future<void> deleteRule(int year, [String? bonusType]) async {
    try {
      await _repository.deleteBonusRule(year, bonusType);
      await loadRules();
      final typeText = bonusType != null && bonusType.isNotEmpty ? ' ($bonusType)' : '';
      emit(state.copyWith(successMessage: 'تم حذف علاوة سنة $year$typeText بنجاح'));
    } catch (e) {
      emit(state.copyWith(
        status: AdminStatus.error,
        errorMessage: 'فشل حذف العلاوة: ${e.toString()}',
      ));
    }
  }

  Future<void> resetToDefaults() async {
    emit(state.copyWith(status: AdminStatus.loading, clearMessages: true));
    try {
      await _repository.resetBonusRulesToDefaults();
      await loadRules();
      emit(state.copyWith(successMessage: 'تم استعادة القواعد الافتراضية بنجاح'));
    } catch (e) {
      emit(state.copyWith(
        status: AdminStatus.error,
        errorMessage: 'فشل استعادة القواعد الافتراضية: ${e.toString()}',
      ));
    }
  }
}
