import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../models/employee.dart';
import '../../../../models/progression_history_item.dart';
import '../../../../models/special_event.dart';
import '../../data/repositories/history_repository.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final IHistoryRepository _repository;

  HistoryCubit({IHistoryRepository? repository})
      : _repository = repository ?? HistoryRepository(),
        super(const HistoryState());

  Future<void> loadHistory() async {
    emit(state.copyWith(status: HistoryStatus.loading));
    try {
      final items = await _repository.getHistory();
      emit(state.copyWith(
        status: HistoryStatus.loaded,
        items: items,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HistoryStatus.error,
        errorMessage: 'تعذر تحميل سجل التدرجات: $e',
      ));
    }
  }

  Future<void> recordProgression({
    required Employee employee,
    required int workNatureCategory,
    double initialBasic = 40.0,
    double? initialGrossBasic,
    List<SpecialEvent> specialEvents = const [],
  }) async {
    try {
      final item = ProgressionHistoryItem(
        sapId: employee.sapId,
        employeeName: employee.name,
        jobTitle: employee.jobTitle,
        workNatureCategory: workNatureCategory,
        initialBasic: initialBasic,
        initialGrossBasic: initialGrossBasic,
        specialEvents: specialEvents,
        timestamp: DateTime.now(),
      );

      await _repository.addToHistory(item);
      // Reload history list so the UI reflects the new order immediately
      await loadHistory();
    } catch (e) {
      // Non-blocking error for history logging
    }
  }

  Future<void> deleteItem(int sapId) async {
    try {
      await _repository.deleteHistoryItem(sapId);
      final updatedList = state.items.where((item) => item.sapId != sapId).toList();
      emit(state.copyWith(items: updatedList));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'تعذر حذف العنصر من السجل',
      ));
    }
  }

  Future<void> clearAll() async {
    try {
      await _repository.clearHistory();
      emit(state.copyWith(items: const []));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'تعذر مسح السجل',
      ));
    }
  }
}
