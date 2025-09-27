import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/task.dart';
import '../services/advanced_task_service.dart';
import '../services/web_ai_service.dart';
import '../widgets/task_card.dart';

class SmartTasksScreen extends StatefulWidget {
  const SmartTasksScreen({Key? key}) : super(key: key);

  @override
  State<SmartTasksScreen> createState() => _SmartTasksScreenState();
}

class _SmartTasksScreenState extends State<SmartTasksScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final AdvancedTaskService _taskService = AdvancedTaskService();
  final WebAIService _aiService = WebAIService();
  
  String _inputText = '';
  List<Task> _suggestedTasks = [];
  List<Task> _smartTasks = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadSmartTasks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المهام الذكية'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(FontAwesomeIcons.brain), text: 'إنشاء ذكي'),
            Tab(icon: Icon(FontAwesomeIcons.lightbulb), text: 'اقتراحات'),
            Tab(icon: Icon(FontAwesomeIcons.chartLine), text: 'تحليل'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSmartCreationTab(),
          _buildSuggestionsTab(),
          _buildAnalysisTab(),
        ],
      ),
    );
  }

  Widget _buildSmartCreationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إنشاء مهمة ذكية',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'اكتب وصف المهمة هنا...\nمثال: دراسة الرياضيات لمدة ساعتين غداً في الصباح',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() => _inputText = value),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _inputText.isEmpty ? null : _createSmartTask,
                          icon: const Icon(FontAwesomeIcons.magic),
                          label: const Text('إنشاء ذكي'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _inputText.isEmpty ? null : _analyzeText,
                        icon: const Icon(FontAwesomeIcons.search),
                        label: const Text('تحليل'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_smartTasks.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'المهام المنشأة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._smartTasks.map((task) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TaskCard(task: task),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildSuggestionsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'اقتراحات ذكية',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadSuggestedTasks,
                    icon: const Icon(FontAwesomeIcons.refresh),
                    label: const Text('تحديث الاقتراحات'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_suggestedTasks.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'المهام المقترحة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._suggestedTasks.map((task) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: Icon(_getCategoryIcon(task.category)),
                  title: Text(task.title),
                  subtitle: Text(task.description),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(FontAwesomeIcons.plus),
                        onPressed: () => _addSuggestedTask(task),
                        color: Colors.green,
                      ),
                      IconButton(
                        icon: const Icon(FontAwesomeIcons.times),
                        onPressed: () => _removeSuggestedTask(task),
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildAnalysisTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تحليل النص',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'اكتب النص لتحليله...',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() => _inputText = value),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _inputText.isEmpty ? null : _analyzeText,
                    icon: const Icon(FontAwesomeIcons.search),
                    label: const Text('تحليل النص'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }

  Future<void> _createSmartTask() async {
    if (_inputText.isEmpty) return;
    
    setState(() => _isLoading = true);
    
    try {
      final task = await _taskService.createSmartTask(_inputText);
      setState(() {
        _smartTasks.add(task);
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إنشاء المهمة الذكية بنجاح')),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في إنشاء المهمة: $e')),
      );
    }
  }

  Future<void> _analyzeText() async {
    if (_inputText.isEmpty) return;
    
    setState(() => _isLoading = true);
    
    try {
      final analysis = _aiService.analyzeText(_inputText);
      setState(() => _isLoading = false);
      
      _showAnalysisDialog(analysis);
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في تحليل النص: $e')),
      );
    }
  }

  Future<void> _loadSuggestedTasks() async {
    setState(() => _isLoading = true);
    
    try {
      final suggestions = await _taskService.suggestSmartTasks(1); // userId = 1
      setState(() {
        _suggestedTasks = suggestions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في تحميل الاقتراحات: $e')),
      );
    }
  }

  Future<void> _loadSmartTasks() async {
    // تحميل المهام الذكية الموجودة
    // هذا مؤقت - سيتم تطويره لاحقاً
  }

  void _addSuggestedTask(Task task) {
    setState(() {
      _smartTasks.add(task);
      _suggestedTasks.remove(task);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إضافة المهمة المقترحة')),
    );
  }

  void _removeSuggestedTask(Task task) {
    setState(() {
      _suggestedTasks.remove(task);
    });
  }

  void _showAnalysisDialog(Map<String, dynamic> analysis) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نتائج التحليل'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAnalysisItem('العنوان', analysis['title'] ?? 'غير محدد'),
              _buildAnalysisItem('الوصف', analysis['description'] ?? 'غير محدد'),
              _buildAnalysisItem('الأولوية', _getPriorityName(analysis['priority'])),
              _buildAnalysisItem('الفئة', _getCategoryName(analysis['category'])),
              _buildAnalysisItem('الصعوبة', '${analysis['difficulty'] ?? 'غير محدد'} من 5'),
              if (analysis['dateTime'] != null) ...[
                _buildAnalysisItem('التاريخ', analysis['dateTime']['date']?.toString() ?? 'غير محدد'),
                if (analysis['dateTime']['time'] != null)
                  _buildAnalysisItem('الوقت', analysis['dateTime']['time'].toString()),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _createTaskFromAnalysis(analysis);
            },
            child: const Text('إنشاء مهمة'),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _createTaskFromAnalysis(Map<String, dynamic> analysis) {
    // إنشاء مهمة من نتائج التحليل
    final task = Task(
      title: analysis['title'] ?? 'مهمة جديدة',
      description: analysis['description'] ?? '',
      startTime: analysis['dateTime']?['date'] ?? DateTime.now(),
      endTime: (analysis['dateTime']?['date'] ?? DateTime.now()).add(const Duration(hours: 1)),
      priority: analysis['priority'] ?? TaskPriority.medium,
      category: analysis['category'] ?? TaskCategory.personal,
      difficulty: analysis['difficulty'] ?? 2,
      userId: 1,
      status: TaskStatus.pending,
      points: 0,
      createdAt: DateTime.now(),
    );
    
    setState(() {
      _smartTasks.add(task);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إنشاء المهمة من التحليل')),
    );
  }

  IconData _getCategoryIcon(TaskCategory category) {
    switch (category) {
      case TaskCategory.work: return FontAwesomeIcons.briefcase;
      case TaskCategory.personal: return FontAwesomeIcons.user;
      case TaskCategory.health: return FontAwesomeIcons.heart;
      case TaskCategory.education: return FontAwesomeIcons.graduationCap;
      case TaskCategory.family: return FontAwesomeIcons.users;
      case TaskCategory.finance: return FontAwesomeIcons.moneyBill;
      case TaskCategory.shopping: return FontAwesomeIcons.shoppingCart;
      case TaskCategory.travel: return FontAwesomeIcons.plane;
      case TaskCategory.entertainment: return FontAwesomeIcons.gamepad;
      case TaskCategory.general: return FontAwesomeIcons.list;
    }
  }

  String _getPriorityName(TaskPriority? priority) {
    switch (priority) {
      case TaskPriority.high: return 'عالية';
      case TaskPriority.medium: return 'متوسطة';
      case TaskPriority.low: return 'منخفضة';
      default: return 'غير محدد';
    }
  }

  String _getCategoryName(TaskCategory? category) {
    switch (category) {
      case TaskCategory.work: return 'العمل';
      case TaskCategory.personal: return 'الشخصي';
      case TaskCategory.health: return 'الصحة';
      case TaskCategory.education: return 'التعليم';
      case TaskCategory.family: return 'العائلة';
      case TaskCategory.finance: return 'المال';
      case TaskCategory.shopping: return 'التسوق';
      case TaskCategory.travel: return 'السفر';
      case TaskCategory.entertainment: return 'الترفيه';
      case TaskCategory.general: return 'عام';
      default: return 'غير محدد';
    }
  }
}
