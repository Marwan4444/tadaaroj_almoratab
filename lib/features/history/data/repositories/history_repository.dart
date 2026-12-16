import '../../../../models/progression_history_item.dart';
import '../../../../services/database_service.dart';

abstract class IHistoryRepository {
  Future<List<ProgressionHistoryItem>> getHistory({int limit = 50});
  Future<void> addToHistory(ProgressionHistoryItem item);
  Future<void> deleteHistoryItem(int sapId);
  Future<void> clearHistory();
}

class HistoryRepository implements IHistoryRepository {
  final DatabaseService _dbService;

  HistoryRepository({DatabaseService? dbService})
      : _dbService = dbService ?? DatabaseService();

  @override
  Future<List<ProgressionHistoryItem>> getHistory({int limit = 50}) =>
      _dbService.getHistory(limit: limit);

  @override
  Future<void> addToHistory(ProgressionHistoryItem item) =>
      _dbService.insertOrUpdateHistory(item);

  @override
  Future<void> deleteHistoryItem(int sapId) =>
      _dbService.deleteHistoryItem(sapId);

  @override
  Future<void> clearHistory() => _dbService.clearHistory();
}
