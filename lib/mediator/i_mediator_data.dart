import 'package:get/get.dart';

abstract class IMediatorData {
  RxList<Map<String, dynamic>> get agendaItems;
  void addAgendaItem(Map<String, dynamic> item);
  void removeAgendaItem(int id);
  void updateAgendaItem(Map<String, dynamic> item);
  
  RxList<Map<String, dynamic>> get summaryItems;
  void addSummaryItem(Map<String, dynamic> item);
  void updateSummaryItem(Map<String, dynamic> item);
}