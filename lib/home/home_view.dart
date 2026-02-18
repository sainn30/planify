part of 'home_controller.dart';

class _HomeView extends GetView<HomeController> {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Obx(() => _buildAppBar(theme, isDark)),
      ),
      body: Obx(
        () => IndexedStack(
          index: controller.currentIndex.value,
          children: controller.pages,
        ),
      ),
      bottomNavigationBar: Obx(() => _buildBottomNavBar(theme, isDark)),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme, bool isDark) {
    final currentIndex = controller.currentIndex.value;
    final isTealTab =
        currentIndex == 1 || currentIndex == 2 || currentIndex == 3;
    const primaryTeal = Color(0xFF026789);

    return AppBar(
      titleSpacing: 20,
      title: Text(
        _getTitle(),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 24,
          color: currentIndex == 0 ? primaryTeal : Colors.white,
        ),
      ),
      centerTitle: currentIndex != 0,
      elevation: 0,
      backgroundColor: currentIndex == 0
          ? Colors.white
          : (isTealTab ? primaryTeal : Colors.transparent),
      flexibleSpace: (currentIndex != 0 && !isTealTab)
          ? Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [const Color(0xFF0D47A1), const Color(0xFF1565C0)]
                      : [const Color(0xFF1565C0), const Color(0xFF42A5F5)],
                ),
              ),
            )
          : null,
      actions: currentIndex == 0
          ? [
              IconButton(
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.black87,
                ),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ]
          : null,
      foregroundColor: currentIndex == 0 ? Colors.black87 : Colors.white,
    );
  }

  String _getTitle() {
    switch (controller.currentIndex.value) {
      case 0:
        return 'Planify';
      case 1:
        return 'Events';
      case 2:
        return 'AI Summary';
      case 3:
        return 'Profile';
      default:
        return 'Planify';
    }
  }

  Widget _buildBottomNavBar(ThemeData theme, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: theme.scaffoldBackgroundColor,
          selectedItemColor: const Color(0xFF026789),
          unselectedItemColor: theme.colorScheme.onSurface.withValues(
            alpha: 0.4,
          ),
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 12,
          ),
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.home_outlined, 0),
              activeIcon: _buildNavIcon(Icons.home_rounded, 0, isActive: true),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.calendar_month_outlined, 1),
              activeIcon: _buildNavIcon(
                Icons.calendar_month_rounded,
                1,
                isActive: true,
              ),
              label: 'Events',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.auto_awesome_outlined, 2),
              activeIcon: _buildNavIcon(
                Icons.auto_awesome_rounded,
                2,
                isActive: true,
              ),
              label: 'Summary',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.person_outline_rounded, 3),
              activeIcon: _buildNavIcon(
                Icons.person_rounded,
                3,
                isActive: true,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, int index, {bool isActive = false}) {
    final theme = Theme.of(Get.context!);
    final isDark = theme.brightness == Brightness.dark;

    final selectedColor = const Color(0xFF026789);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.all(isActive ? 10 : 8),
      child: Icon(icon, size: isActive ? 26 : 24),
    );
  }
}
