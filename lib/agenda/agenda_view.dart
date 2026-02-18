part of 'agenda_controller.dart';

class _AgendaView extends GetView<AgendaController> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar Area for Search
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: _buildSearchBar(theme, isDark),
            ),
          ),

          Obx(() {
            final grouped = controller.groupedAgendas;
            if (controller.agendas.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(theme, isDark),
              );
            }

            if (grouped.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: _buildNoResultsState(theme, isDark),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate((context, groupIndex) {
                final dateKey = grouped.keys.elementAt(groupIndex);
                final items = grouped[dateKey]!;
                final date = DateTime.parse(dateKey);
                final isToday =
                    DateFormat('yyyy-MM-dd').format(DateTime.now()) == dateKey;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                      child: Row(
                        children: [
                          Text(
                            isToday
                                ? 'Today'
                                : DateFormat('EEEE, dd MMM').format(date),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isToday
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurface.withValues(
                                      alpha: 0.6,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Divider(
                              color: theme.dividerColor.withValues(alpha: 0.1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...items.map((agenda) {
                      final isUpcoming = controller.isUpcoming(
                        agenda['dateTime'],
                      );
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Dismissible(
                          key: Key(agenda['id'].toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade400,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.delete_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            controller.deleteAgenda(agenda['id']);
                            return false;
                          },
                          child: _AgendaCard(
                            agenda: agenda,
                            isUpcoming: isUpcoming,
                            isDark: isDark,
                            onTap: () =>
                                controller.showEditAgendaSheet(context, agenda),
                            onDelete: () =>
                                controller.deleteAgenda(agenda['id']),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              }, childCount: grouped.length),
            );
          }),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => controller.showAddAgendaSheet(context),
        backgroundColor: const Color(0xFF026789),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Event', style: TextStyle(color: Colors.white)),
        elevation: 4,
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search Events...',
          hintStyle: TextStyle(color: Colors.grey.shade500),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 22,
            color: Colors.grey.shade600,
          ),
          suffixIcon: Obx(
            () => controller.searchQuery.value.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: controller.clearSearch,
                  )
                : const SizedBox.shrink(),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildNoResultsState(ThemeData theme, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 80,
              color: theme.colorScheme.primary.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No matching agendas',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search query',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.calendar_today_rounded,
              size: 80,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Events yet',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the button below to add your first event',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade400,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AgendaCard extends StatelessWidget {
  final Map<String, dynamic> agenda;
  final bool isUpcoming;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _AgendaCard({
    required this.agenda,
    required this.isUpcoming,
    required this.isDark,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AgendaController>();
    Theme.of(context);

    // Color definitions based on state
    final backgroundColor = isUpcoming ? const Color(0xFF026789) : Colors.white;
    final borderColor = isUpcoming ? Colors.transparent : Colors.grey.shade200;

    final dateBoxColor = isUpcoming
        ? Colors.white.withValues(alpha: 0.15)
        : const Color(0xFF026789); // Teal for past date box

    final dateTextColor = isUpcoming ? Colors.white : Colors.white;
    final titleColor = isUpcoming ? Colors.white : Colors.black87;
    final subtitleColor = isUpcoming
        ? Colors.white.withValues(alpha: 0.8)
        : Colors.grey.shade600;

    final chipColor = isUpcoming
        ? Colors.white.withValues(alpha: 0.2)
        : Colors.grey.withValues(alpha: 0.1);

    final chipTextColor = isUpcoming ? Colors.white : Colors.grey.shade600;
    final chipText = isUpcoming ? 'Upcoming' : 'Past';

    final deleteIconColor = isUpcoming ? Colors.white : Colors.red.shade400;
    final deleteIconBg = isUpcoming
        ? Colors.white.withValues(alpha: 0.15)
        : Colors.red.withValues(alpha: 0.1);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: backgroundColor,
        elevation: isUpcoming ? 4 : 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isUpcoming ? BorderSide.none : BorderSide(color: borderColor),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Date badge
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: dateBoxColor, // Teal for past, Light for upcoming
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat(
                          'dd',
                        ).format(DateTime.parse(agenda['dateTime'])),
                        style: TextStyle(
                          color: dateTextColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        DateFormat(
                          'MMM',
                        ).format(DateTime.parse(agenda['dateTime'])),
                        style: TextStyle(
                          color: dateTextColor.withValues(alpha: 0.9),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16), // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        agenda['title'],
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if ((agenda['description'] as String?)?.isNotEmpty ==
                          true) ...[
                        const SizedBox(height: 4),
                        Text(
                          agenda['description'],
                          style: TextStyle(color: subtitleColor, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: subtitleColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            controller.formatTime(agenda['dateTime']),
                            style: TextStyle(
                              color: subtitleColor,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: chipColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              chipText,
                              style: TextStyle(
                                color: chipTextColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ), // Actions
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors
                        .transparent, // Using transparent as per simple icon look or use deleteIconBg if boxed
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: deleteIconColor,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AgendaFormSheet extends GetView<AgendaController> {
  final bool isEdit;

  const _AgendaFormSheet({required this.isEdit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottomPadding),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Title
            Text(
              isEdit ? 'Edit Event' : 'Add New Event',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 24),

            // Title Field
            _buildTextField(
              controller: controller.titleController,
              hint: 'Title',
              icon: Icons.text_fields_rounded,
            ),
            const SizedBox(height: 16),

            // Description Field
            _buildTextField(
              controller: controller.descriptionController,
              hint: 'Description (Opsional)',
              icon: Icons.description_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Date & Time Pickers
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => _DateTimeButton(
                      icon: Icons.calendar_today_outlined,
                      label: DateFormat(
                        'EEE, dd MMM',
                      ).format(controller.selectedDate.value),
                      onTap: () => controller.pickDate(context),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(
                    () => _DateTimeButton(
                      icon: Icons.access_time_outlined,
                      label: controller.selectedTime.value.format(context),
                      onTap: () => controller.pickTime(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: controller.saveAgenda,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF026789),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  isEdit ? 'Update Event' : 'Save Event',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          icon: Icon(icon, size: 20, color: Colors.grey.shade600),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
        textCapitalization: TextCapitalization.sentences,
      ),
    );
  }
}

class _DateTimeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DateTimeButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade800,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
