import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lite_storage/lite_storage.dart';

import '../mediator/i_mediator.dart';

part 'profile_view.dart';

class ProfileController extends GetxController {
  final IMediator _mediator;

  ProfileController(this._mediator);

  // Theme mode observable
  static final Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  // Stats
  final RxInt totalAgendas = 0.obs;
  final RxInt upcomingAgendas = 0.obs;
  final RxInt pastAgendas = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadThemePreference();
    _loadStats();
  }

  void _loadThemePreference() {
    final savedTheme = LiteStorage.read('theme_mode');
    if (savedTheme != null) {
      switch (savedTheme) {
        case 'light':
          themeMode.value = ThemeMode.light;
          break;
        case 'dark':
          themeMode.value = ThemeMode.dark;
          break;
        default:
          themeMode.value = ThemeMode.system;
      }
    }
  }

  void _loadStats() {
    // Listen to changes in agenda items to update stats reactively
    ever(_mediator.data.agendaItems, (items) {
      totalAgendas.value = items.length;

      final now = DateTime.now();
      upcomingAgendas.value = items.where((a) {
        final dateTime = DateTime.parse(a['dateTime'] as String);
        return dateTime.isAfter(now);
      }).length;

      pastAgendas.value = totalAgendas.value - upcomingAgendas.value;
    });

    // Initial load
    final items = _mediator.data.agendaItems;
    totalAgendas.value = items.length;
    final now = DateTime.now();
    upcomingAgendas.value = items.where((a) {
      final dateTime = DateTime.parse(a['dateTime'] as String);
      return dateTime.isAfter(now);
    }).length;
    pastAgendas.value = totalAgendas.value - upcomingAgendas.value;
  }

  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    Get.changeThemeMode(mode);

    // Save preference
    String themeName;
    switch (mode) {
      case ThemeMode.light:
        themeName = 'light';
        break;
      case ThemeMode.dark:
        themeName = 'dark';
        break;
      default:
        themeName = 'system';
    }
    LiteStorage.write('theme_mode', themeName);
  }

  void showStorageInfo() {
    final theme = Theme.of(Get.context!);
    final agendaCount = _mediator.data.agendaItems.length;
    final summaryCount = _mediator.data.summaryItems.length;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Storage Information',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D3142)),
              ),
              const SizedBox(height: 20),
              _buildStorageItem(Icons.calendar_today_rounded, 'Agendas', '$agendaCount items'),
              const SizedBox(height: 12),
              _buildStorageItem(Icons.summarize_rounded, 'Summaries', '$summaryCount items'),
              const SizedBox(height: 20),
              Text(
                'Note: All data is stored locally on this device and is not synchronized with any server.',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontStyle: FontStyle.italic, height: 1.4),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: const Text(
                    'Close',
                    style: TextStyle(color: Color(0xFF026789), fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStorageItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF026789)),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: Color(0xFF2D3142)),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  void clearAllData() {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text('Are you sure you want to clear all agendas and summaries? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              // Clear agendas
              final agendas = List<Map<String, dynamic>>.from(_mediator.data.agendaItems);
              for (final agenda in agendas) {
                _mediator.data.removeAgendaItem(agenda['id'] as int);
              }

              // Clear from storage
              LiteStorage.write('agendas', <Map<String, dynamic>>[]);
              LiteStorage.write('summaries', <Map<String, dynamic>>[]);

              _loadStats();
              Get.back();
              Get.snackbar(
                'Data Cleared',
                'All agendas and summaries have been removed',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green.withValues(alpha: 0.8),
                colorText: Colors.white,
              );
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  static Widget build() => _ProfileView();
  static Bindings bindings(IMediator mediator) => BindingsBuilder(() => Get.lazyPut(() => ProfileController(mediator)));
}