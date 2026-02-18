import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../mediator/i_mediator.dart';
import '../home/home_controller.dart';

part 'dashboard_view.dart';

class DashboardController extends GetxController {
  final IMediator _mediator;

  DashboardController(this._mediator);

  // Observable state
  final Rx<DateTime> focusedMonth = DateTime.now().obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final RxList<Map<String, dynamic>> recentEvents =
      <Map<String, dynamic>>[].obs;
  final RxBool hasMoreEvents = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadRecentEvents();
    // Listen to changes in mediator data
    ever(_mediator.data.agendaItems, (_) => _loadRecentEvents());
  }

  void _loadRecentEvents() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Get all events
    final allEvents = List<Map<String, dynamic>>.from(
      _mediator.data.agendaItems,
    );

    // Sort by chronological order
    allEvents.sort((a, b) {
      final dA = DateTime.parse(a['dateTime'] as String);
      final dB = DateTime.parse(b['dateTime'] as String);
      return dA.compareTo(dB);
    });

    // Strategy: Show 3 events that are "around" today.
    // If we have upcoming events, prioritize those.
    // If not, show the most recent past ones.

    // Find index of first upcoming/today event
    int firstUpcomingIndex = allEvents.indexWhere((item) {
      final dt = DateTime.parse(item['dateTime'] as String);
      return dt.isAfter(today) ||
          (dt.year == today.year &&
              dt.month == today.month &&
              dt.day == today.day);
    });

    List<Map<String, dynamic>> selected;
    if (firstUpcomingIndex == -1) {
      // All events are in the past, take the last 3
      selected = allEvents.length > 3
          ? allEvents.sublist(allEvents.length - 3)
          : allEvents;
    } else {
      // Start from the first upcoming event, but maybe include 1 past event if available for context
      int startIndex = firstUpcomingIndex > 0 ? firstUpcomingIndex - 1 : 0;
      selected = allEvents.skip(startIndex).take(3).toList();
    }

    recentEvents.assignAll(selected);
    hasMoreEvents.value = allEvents.length > 3;
  }

  // Calendar logic
  void nextMonth() {
    focusedMonth.value = DateTime(
      focusedMonth.value.year,
      focusedMonth.value.month + 1,
      1,
    );
  }

  void previousMonth() {
    focusedMonth.value = DateTime(
      focusedMonth.value.year,
      focusedMonth.value.month - 1,
      1,
    );
  }

  bool hasEvent(DateTime day) {
    final dayStr = DateFormat('yyyy-MM-dd').format(day);
    return _mediator.data.agendaItems.any((item) {
      final dt = DateTime.parse(item['dateTime'] as String);
      return DateFormat('yyyy-MM-dd').format(dt) == dayStr;
    });
  }

  void selectDate(DateTime date) {
    selectedDate.value = date;
    if (hasEvent(date)) {
      showDayEvents(date);
    }
  }

  void showDayEvents(DateTime day) {
    final dayStr = DateFormat('yyyy-MM-dd').format(day);
    final events = _mediator.data.agendaItems.where((item) {
      final dt = DateTime.parse(item['dateTime'] as String);
      return DateFormat('yyyy-MM-dd').format(dt) == dayStr;
    }).toList();

    if (events.isEmpty) return;

    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFFF0F0F5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormat('EEEE, MMMM dd').format(day),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: Icon(
                      Icons.close,
                      color: Colors.grey.shade400,
                      size: 24,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Events List
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: events
                        .map(
                          (e) => Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF026789),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.calendar_month_outlined,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    e['title'] as String,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void goToEventsTab() {
    Get.find<HomeController>().changeTab(1);
  }

  String getMonthName() {
    return DateFormat('MMMM').format(focusedMonth.value);
  }

  List<DateTime> getCalendarDays() {
    final firstDayOfMonth = DateTime(
      focusedMonth.value.year,
      focusedMonth.value.month,
      1,
    );
    final lastDayOfMonth = DateTime(
      focusedMonth.value.year,
      focusedMonth.value.month + 1,
      0,
    );

    final days = <DateTime>[];

    // Add days from previous month to fill the first week
    final weekdayOfFirst = firstDayOfMonth.weekday % 7; // 0 for Sunday
    for (int i = weekdayOfFirst; i > 0; i--) {
      days.add(firstDayOfMonth.subtract(Duration(days: i)));
    }

    // Add all days of current month
    for (int i = 0; i < lastDayOfMonth.day; i++) {
      days.add(firstDayOfMonth.add(Duration(days: i)));
    }

    // Add days from next month to fill the last week
    final remainingDays = (7 - (days.length % 7)) % 7;
    for (int i = 1; i <= remainingDays; i++) {
      days.add(lastDayOfMonth.add(Duration(days: i)));
    }

    return days;
  }

  String getRemainingTime(String isoDate) {
    final date = DateTime.parse(isoDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);

    if (targetDate.isAtSameMomentAs(today)) {
      return 'Today';
    } else if (targetDate.isAfter(today)) {
      final diff = targetDate.difference(today).inDays;
      return '$diff days left';
    } else {
      return 'Completed';
    }
  }

  static Widget build() => _DashboardView();
}
