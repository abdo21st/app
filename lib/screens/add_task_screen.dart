import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/input_method_selector.dart';
import '../widgets/priority_selector.dart';
import '../widgets/category_selector.dart';
import '../widgets/difficulty_selector.dart';
import '../widgets/date_time_picker.dart';
import '../widgets/voice_input_widget.dart';
import '../widgets/image_input_widget.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({Key? key}) : super(key: key);

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  TaskPriority _priority = TaskPriority.medium;
  TaskCategory _category = TaskCategory.general;
  int _difficulty = 3;
  DateTime _startTime = DateTime.now().add(const Duration(hours: 1));
  DateTime _endTime = DateTime.now().add(const Duration(hours: 2));
  bool _hasReminder = false;
  DateTime? _reminderTime;
  bool _isRecurring = false;
  RecurrenceType? _recurrenceType;
  int? _recurrenceInterval;
  List<String> _tags = [];
  String? _location;
  String? _imagePath;
  String? _voiceNotePath;
  String? _extractedText;
  
  InputMethod _selectedInputMethod = InputMethod.text;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة مهمة جديدة'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveTask,
            child: const Text(
              'حفظ',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInputMethodSelector(),
              const SizedBox(height: 20),
              _buildBasicInfoSection(),
              const SizedBox(height: 20),
              _buildDateTimeSection(),
              const SizedBox(height: 20),
              _buildPrioritySection(),
              const SizedBox(height: 20),
              _buildCategorySection(),
              const SizedBox(height: 20),
              _buildDifficultySection(),
              const SizedBox(height: 20),
              _buildReminderSection(),
              const SizedBox(height: 20),
              _buildRecurrenceSection(),
              const SizedBox(height: 20),
              _buildTagsSection(),
              const SizedBox(height: 20),
              _buildLocationSection(),
              const SizedBox(height: 20),
              _buildMediaSection(),
              const SizedBox(height: 20),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputMethodSelector() {
    return InputMethodSelector(
      selectedMethod: _selectedInputMethod,
      onMethodChanged: (method) {
        setState(() {
          _selectedInputMethod = method;
        });
      },
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المعلومات الأساسية',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان المهمة',
                hintText: 'أدخل عنوان المهمة',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى إدخال عنوان المهمة';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'وصف المهمة',
                hintText: 'أدخل وصف المهمة (اختياري)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'التوقيت',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            DateTimePicker(
              label: 'وقت البداية',
              selectedDateTime: _startTime,
              onDateTimeChanged: (dateTime) {
                setState(() {
                  _startTime = dateTime;
                  // تحديث وقت النهاية تلقائياً
                  if (_endTime.isBefore(_startTime)) {
                    _endTime = _startTime.add(const Duration(hours: 1));
                  }
                });
              },
            ),
            const SizedBox(height: 16),
            DateTimePicker(
              label: 'وقت النهاية',
              selectedDateTime: _endTime,
              onDateTimeChanged: (dateTime) {
                setState(() {
                  _endTime = dateTime;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrioritySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الأولوية',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            PrioritySelector(
              selectedPriority: _priority,
              onPriorityChanged: (priority) {
                setState(() {
                  _priority = priority;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الفئة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            CategorySelector(
              selectedCategory: _category,
              onCategoryChanged: (category) {
                setState(() {
                  _category = category;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الصعوبة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            DifficultySelector(
              selectedDifficulty: _difficulty,
              onDifficultyChanged: (difficulty) {
                setState(() {
                  _difficulty = difficulty;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'التذكير',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('تفعيل التذكير'),
              subtitle: const Text('تذكير قبل بداية المهمة'),
              value: _hasReminder,
              onChanged: (value) {
                setState(() {
                  _hasReminder = value;
                  if (value) {
                    _reminderTime = _startTime.subtract(const Duration(minutes: 15));
                  }
                });
              },
            ),
            if (_hasReminder) ...[
              const SizedBox(height: 16),
              DateTimePicker(
                label: 'وقت التذكير',
                selectedDateTime: _reminderTime ?? _startTime.subtract(const Duration(minutes: 15)),
                onDateTimeChanged: (dateTime) {
                  setState(() {
                    _reminderTime = dateTime;
                  });
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecurrenceSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'التكرار',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('مهمة متكررة'),
              subtitle: const Text('تكرار المهمة حسب جدول محدد'),
              value: _isRecurring,
              onChanged: (value) {
                setState(() {
                  _isRecurring = value;
                  if (value) {
                    _recurrenceType = RecurrenceType.daily;
                    _recurrenceInterval = 1;
                  }
                });
              },
            ),
            if (_isRecurring) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<RecurrenceType>(
                value: _recurrenceType,
                decoration: const InputDecoration(
                  labelText: 'نوع التكرار',
                  border: OutlineInputBorder(),
                ),
                items: RecurrenceType.values.map((type) {
                  String label;
                  switch (type) {
                    case RecurrenceType.daily:
                      label = 'يومي';
                      break;
                    case RecurrenceType.weekly:
                      label = 'أسبوعي';
                      break;
                    case RecurrenceType.monthly:
                      label = 'شهري';
                      break;
                    case RecurrenceType.yearly:
                      label = 'سنوي';
                      break;
                  }
                  return DropdownMenuItem(
                    value: type,
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _recurrenceType = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _recurrenceInterval?.toString() ?? '1',
                decoration: const InputDecoration(
                  labelText: 'فترة التكرار',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _recurrenceInterval = int.tryParse(value) ?? 1;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTagsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'العلامات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _tags.map((tag) => Chip(
                label: Text(tag),
                onDeleted: () {
                  setState(() {
                    _tags.remove(tag);
                  });
                },
              )).toList(),
            ),
            const SizedBox(height: 8),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'إضافة علامة جديدة',
                hintText: 'أدخل العلامة واضغط Enter',
                border: OutlineInputBorder(),
              ),
              onFieldSubmitted: (value) {
                if (value.isNotEmpty && !_tags.contains(value)) {
                  setState(() {
                    _tags.add(value);
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الموقع',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _location,
              decoration: const InputDecoration(
                labelText: 'موقع المهمة',
                hintText: 'أدخل موقع المهمة (اختياري)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
              onChanged: (value) {
                _location = value;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الوسائط',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (_selectedInputMethod == InputMethod.voice) ...[
              VoiceInputWidget(
                onVoiceRecorded: (path) {
                  setState(() {
                    _voiceNotePath = path;
                  });
                },
                onTextExtracted: (text) {
                  setState(() {
                    _extractedText = text;
                    _titleController.text = text;
                  });
                },
              ),
            ],
            if (_selectedInputMethod == InputMethod.image) ...[
              ImageInputWidget(
                onImageSelected: (path) {
                  setState(() {
                    _imagePath = path;
                  });
                },
                onTextExtracted: (text) {
                  setState(() {
                    _extractedText = text;
                    _titleController.text = text;
                  });
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveTask,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade600,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                'حفظ المهمة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final task = Task(
        title: _titleController.text,
        description: _descriptionController.text,
        startTime: _startTime,
        endTime: _endTime,
        priority: _priority,
        category: _category,
        difficulty: _difficulty,
        hasReminder: _hasReminder,
        reminderTime: _reminderTime,
        isRecurring: _isRecurring,
        recurrenceType: _recurrenceType,
        recurrenceInterval: _recurrenceInterval,
        tags: _tags,
        location: _location,
        imagePath: _imagePath,
        voiceNotePath: _voiceNotePath,
        extractedText: _extractedText,
        createdAt: DateTime.now(),
      );

      await context.read<TaskProvider>().addTask(task);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ المهمة بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في حفظ المهمة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

// أنواع طرق الإدخال
enum InputMethod {
  text,
  voice,
  image,
}

