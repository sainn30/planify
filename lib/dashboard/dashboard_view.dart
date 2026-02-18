part of 'dashboard_controller.dart';

class _DashboardView extends GetView<DashboardController> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const primaryTeal = Color(0xFF026789);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // Notification Area Header (If not in AppBar)
            // But we'll use HomeView's AppBar for the notification icon later.
            // For now, let's focus on the content.

            // Calendar Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Calendar',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildCalendarCard(theme, primaryTeal),

            const SizedBox(height: 28),

            // Recent Event Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Recent Event',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 12),

            Obx(() => _buildRecentEventsList(theme, primaryTeal)),

            const SizedBox(height: 24),

            // See More Button
            Obx(
              () => controller.hasMoreEvents.value
                  ? Center(
                      child: ElevatedButton(
                        onPressed: controller.goToEventsTab,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryTeal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'See More',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarCard(ThemeData theme, Color primaryColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: controller.previousMonth,
              ),
              Obx(
                () => Text(
                  controller.getMonthName(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: controller.nextMonth,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Days of week
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _WeekdayLabel('SUN'),
              _WeekdayLabel('MON'),
              _WeekdayLabel('TUE'),
              _WeekdayLabel('WED'),
              _WeekdayLabel('THU'),
              _WeekdayLabel('FRI'),
              _WeekdayLabel('SAT'),
            ],
          ),
          const Divider(height: 24),

          // Calendar Grid
          Obx(() {
            final days = controller.getCalendarDays();
            final focused = controller.focusedMonth.value;
            final selected = controller.selectedDate.value;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: days.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                final day = days[index];
                final isCurrentMonth = day.month == focused.month;
                final isSelected =
                    day.year == selected.year &&
                    day.month == selected.month &&
                    day.day == selected.day;
                final isToday =
                    day.year == DateTime.now().year &&
                    day.month == DateTime.now().month &&
                    day.day == DateTime.now().day;
                final hasEvent = controller.hasEvent(day);

                return _CalendarDay(
                  day: day,
                  isCurrentMonth: isCurrentMonth,
                  isSelected: isSelected,
                  isToday: isToday,
                  hasEvent: hasEvent,
                  primaryColor: primaryColor,
                  onTap: () => controller.selectDate(day),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRecentEventsList(ThemeData theme, Color primaryColor) {
    if (controller.recentEvents.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'No upcoming events',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.recentEvents.length,
      itemBuilder: (context, index) {
        final event = controller.recentEvents[index];
        return _EventListItem(
          event: event,
          primaryColor: primaryColor,
          remainingTime: controller.getRemainingTime(
            event['dateTime'] as String,
          ),
          onTap: controller.goToEventsTab,
        );
      },
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  final String label;
  const _WeekdayLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade400,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  final DateTime day;
  final bool isCurrentMonth;
  final bool isSelected;
  final bool isToday;
  final bool hasEvent;
  final Color primaryColor;
  final VoidCallback onTap;

  const _CalendarDay({
    required this.day,
    required this.isCurrentMonth,
    required this.isSelected,
    required this.isToday,
    required this.hasEvent,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor = isCurrentMonth ? Colors.black87 : Colors.grey.shade300;
    BoxDecoration? decoration;

    if (isSelected) {
      decoration = BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(8),
      );
      textColor = Colors.white;
    } else if (hasEvent) {
      decoration = BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
      );
    } else if (isToday) {
      decoration = BoxDecoration(
        border: Border.all(color: primaryColor, width: 1),
        borderRadius: BorderRadius.circular(8),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: decoration,
        alignment: Alignment.center,
        child: Text(
          day.day.toString(),
          style: TextStyle(
            color: textColor,
            fontWeight: isSelected || isToday
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _EventListItem extends StatelessWidget {
  final Map<String, dynamic> event;
  final Color primaryColor;
  final String remainingTime;
  final VoidCallback onTap;

  const _EventListItem({
    required this.event,
    required this.primaryColor,
    required this.remainingTime,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          hoverColor: Colors.grey.withValues(alpha: 0.05),
          splashColor: const Color(0xFF026789).withValues(alpha: 0.05),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: Colors.white,
            ),
          ),
          title: Text(
            event['title'] as String,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              remainingTime,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: Colors.grey.shade400,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
