import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../providers/task_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/quick_actions.dart';
import '../widgets/suggestions_widget.dart';
import 'add_task_screen.dart';
import 'calendar_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'smart_tasks_screen.dart';
import 'smart_chat_screen.dart';
import 'analytics_screen.dart';
import 'advanced_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    // تحميل البيانات عند بدء التطبيق
    if (mounted) {
      await context.read<TaskProvider>().loadTasks();
      await context.read<UserProvider>().loadUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTodayTab(),
                  _buildWeekTab(),
                  _buildMonthTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildHeader() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final user = userProvider.currentUser;
        if (user == null) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade400, Colors.blue.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مرحباً، ${user.name}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'مستوى ${user.level} • ${user.totalPoints} نقطة',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: user.profileImage != null
                        ? NetworkImage(user.profileImage!)
                        : null,
                    child: user.profileImage == null
                        ? const Icon(Icons.person, size: 30, color: Colors.white)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildProgressBar(user),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(User user) {
    final progress = (user.totalPoints % 1000) / 1000.0;
    final pointsToNext = 1000 - (user.totalPoints % 1000);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'التقدم للمستوى التالي',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            Text(
              '$pointsToNext نقطة متبقية',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.white24,
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.blue.shade600,
        unselectedLabelColor: Colors.grey,
        indicatorColor: Colors.blue.shade600,
        tabs: const [
          Tab(text: 'اليوم', icon: Icon(Icons.today)),
          Tab(text: 'الأسبوع', icon: Icon(Icons.date_range)),
          Tab(text: 'الشهر', icon: Icon(Icons.calendar_month)),
        ],
      ),
    );
  }

  Widget _buildTodayTab() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final todayTasks = taskProvider.getTodayTasks();
        final completedTasks = todayTasks.where((task) => task.status == TaskStatus.completed).length;
        final totalTasks = todayTasks.length;

        return RefreshIndicator(
          onRefresh: _loadData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildStatsRow(completedTasks, totalTasks),
              const SizedBox(height: 16),
              _buildQuickActions(),
              const SizedBox(height: 16),
              _buildSuggestionsWidget(),
              const SizedBox(height: 16),
              _buildTasksSection('مهام اليوم', todayTasks),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeekTab() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final weekTasks = taskProvider.getWeekTasks();
        
        return RefreshIndicator(
          onRefresh: _loadData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildWeekStats(weekTasks),
              const SizedBox(height: 16),
              _buildTasksSection('مهام الأسبوع', weekTasks),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMonthTab() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final monthTasks = taskProvider.getMonthTasks();
        
        return RefreshIndicator(
          onRefresh: _loadData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildMonthStats(monthTasks),
              const SizedBox(height: 16),
              _buildTasksSection('مهام الشهر', monthTasks),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsRow(int completed, int total) {
    return Row(
      children: [
        Expanded(
          child: StatsCard(
            title: 'مكتملة',
            value: completed.toString(),
            icon: FontAwesomeIcons.checkCircle,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: StatsCard(
            title: 'متبقية',
            value: (total - completed).toString(),
            icon: FontAwesomeIcons.clock,
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: StatsCard(
            title: 'معدل الإنجاز',
            value: total > 0 ? '${((completed / total) * 100).toInt()}%' : '0%',
            icon: FontAwesomeIcons.chartLine,
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildWeekStats(List<Task> tasks) {
    final completed = tasks.where((task) => task.status == TaskStatus.completed).length;
    final overdue = tasks.where((task) => task.isOverdue).length;
    
    return Row(
      children: [
        Expanded(
          child: StatsCard(
            title: 'مكتملة',
            value: completed.toString(),
            icon: FontAwesomeIcons.checkCircle,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: StatsCard(
            title: 'متأخرة',
            value: overdue.toString(),
            icon: FontAwesomeIcons.exclamationTriangle,
            color: Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthStats(List<Task> tasks) {
    final completed = tasks.where((task) => task.status == TaskStatus.completed).length;
    final categories = tasks.map((task) => task.category).toSet().length;
    
    return Row(
      children: [
        Expanded(
          child: StatsCard(
            title: 'مكتملة',
            value: completed.toString(),
            icon: FontAwesomeIcons.checkCircle,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: StatsCard(
            title: 'فئات',
            value: categories.toString(),
            icon: FontAwesomeIcons.tags,
            color: Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return QuickActions(
      onAddTask: () => _navigateToAddTask(),
      onViewCalendar: () => _navigateToCalendar(),
      onViewProfile: () => _navigateToProfile(),
      onViewSettings: () => _navigateToSettings(),
      onSmartTasks: () => _navigateToSmartTasks(),
      onSmartChat: () => _navigateToSmartChat(),
      onAnalytics: () => _navigateToAnalytics(),
      onAdvancedSettings: () => _navigateToAdvancedSettings(),
    );
  }

  Widget _buildSuggestionsWidget() {
    return const SuggestionsWidget();
  }

  Widget _buildTasksSection(String title, List<Task> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (tasks.isEmpty)
          _buildEmptyState()
        else
          ...tasks.map((task) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TaskCard(
              task: task,
              onTap: () => _navigateToTaskDetails(task),
              onComplete: () => _completeTask(task),
              onEdit: () => _editTask(task),
              onDelete: () => _deleteTask(task),
            ),
          )),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            FontAwesomeIcons.tasks,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد مهام',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'اضغط على + لإضافة مهمة جديدة',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.blue.shade600,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'الرئيسية',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today),
          label: 'التقويم',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.analytics),
          label: 'الإحصائيات',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'الملف الشخصي',
        ),
      ],
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: _navigateToAddTask,
      backgroundColor: Colors.blue.shade600,
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

  // Navigation methods
  void _navigateToAddTask() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );
  }

  void _navigateToCalendar() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CalendarScreen()),
    );
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  }

  void _navigateToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  void _navigateToSmartTasks() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SmartTasksScreen()),
    );
  }

  void _navigateToSmartChat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SmartChatScreen()),
    );
  }

  void _navigateToAnalytics() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
    );
  }

  void _navigateToAdvancedSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdvancedSettingsScreen()),
    );
  }

  void _navigateToTaskDetails(Task task) {
    // TODO: Navigate to task details screen
  }

  void _completeTask(Task task) {
    context.read<TaskProvider>().completeTask(task);
  }

  void _editTask(Task task) {
    // TODO: Navigate to edit task screen
  }

  void _deleteTask(Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المهمة'),
        content: const Text('هل أنت متأكد من حذف هذه المهمة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              context.read<TaskProvider>().deleteTask(task);
              Navigator.pop(context);
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
