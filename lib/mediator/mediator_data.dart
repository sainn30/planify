part of 'mediator.dart';

class MediatorData implements IMediatorData {
  final _agendaItems = <Map<String, dynamic>>[].obs;
  final _summaryItems = <Map<String, dynamic>>[].obs;

  MediatorData() {
    _agendaItems.assignAll(List<Map<String, dynamic>>.from(LiteStorage.read('agendas') ?? <Map<String, dynamic>>[]));
    _summaryItems.assignAll(List<Map<String, dynamic>>.from(LiteStorage.read('summaries') ?? <Map<String, dynamic>>[]));
  }

  @override
  RxList<Map<String, dynamic>> get agendaItems => _agendaItems;

  @override
  void addAgendaItem(Map<String, dynamic> item) {
    _agendaItems.add(item);
    LiteStorage.write('agendas', _agendaItems.toList());
  }

  @override
  void updateAgendaItem(Map<String, dynamic> item) {
    int index = _agendaItems.indexWhere((element) => element['id'] == item['id']);
    if (index != -1) {
      _agendaItems[index] = item;
      _agendaItems.refresh();
      LiteStorage.write('agendas', _agendaItems.toList());
    }
  }

  @override
  void removeAgendaItem(int id) {
    _agendaItems.removeWhere((item) => item['id'] == id);
    LiteStorage.write('agendas', _agendaItems.toList());
  }

  @override
  RxList<Map<String, dynamic>> get summaryItems => _summaryItems;

  @override
  void addSummaryItem(Map<String, dynamic> item) {
    _summaryItems.add(item);
    LiteStorage.write('summaries', _summaryItems.toList());
  }

  @override
  void updateSummaryItem(Map<String, dynamic> item) {
    int index = _summaryItems.indexWhere((element) => element['id'] == item['id']);
    if (index != -1) {
      _summaryItems[index] = item;
      _summaryItems.refresh();
      LiteStorage.write('summaries', _summaryItems.toList());
    }
  }
}