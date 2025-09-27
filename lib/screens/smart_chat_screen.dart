import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/task.dart';
import '../services/web_ai_service.dart';

class SmartChatScreen extends StatefulWidget {
  const SmartChatScreen({Key? key}) : super(key: key);

  @override
  State<SmartChatScreen> createState() => _SmartChatScreenState();
}

class _SmartChatScreenState extends State<SmartChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final WebAIService _aiService = WebAIService();
  
  List<ChatMessage> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الدردشة الذكية'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(FontAwesomeIcons.robot),
            onPressed: _showAIOptions,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            CircleAvatar(
              backgroundColor: Colors.blue,
              child: Icon(
                FontAwesomeIcons.robot,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isUser ? Colors.blue : Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      color: message.isUser ? Colors.white : Colors.black87,
                    ),
                  ),
                  if (message.suggestions.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ...message.suggestions.map((suggestion) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: InkWell(
                        onTap: () => _selectSuggestion(suggestion),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: message.isUser ? Colors.white.withOpacity(0.2) : Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            suggestion,
                            style: TextStyle(
                              color: message.isUser ? Colors.white : Colors.blue,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    )),
                  ],
                ],
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: Colors.green,
              child: Icon(
                FontAwesomeIcons.user,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                hintText: 'اكتب رسالتك هنا...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(24)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              maxLines: null,
              onSubmitted: (value) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            onPressed: _isTyping ? null : _sendMessage,
            mini: true,
            backgroundColor: Colors.blue,
            child: _isTyping
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(FontAwesomeIcons.paperPlane, size: 16),
          ),
        ],
      ),
    );
  }

  void _addWelcomeMessage() {
    _messages.add(ChatMessage(
      text: 'مرحباً! أنا مساعدك الذكي لإدارة المهام. كيف يمكنني مساعدتك اليوم؟',
      isUser: false,
      suggestions: [
        'إنشاء مهمة جديدة',
        'تحليل مهامي',
        'اقتراحات ذكية',
        'مساعدة في التخطيط',
      ],
    ));
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _messageController.clear();
      _isTyping = true;
    });

    _scrollToBottom();

    // محاكاة استجابة الذكاء الاصطناعي
    Future.delayed(const Duration(seconds: 1), () {
      _processMessage(text);
    });
  }

  void _processMessage(String message) {
    final response = _generateResponse(message);
    
    setState(() {
      _messages.add(response);
      _isTyping = false;
    });

    _scrollToBottom();
  }

  ChatMessage _generateResponse(String message) {
    final lowerMessage = message.toLowerCase();
    
    if (lowerMessage.contains('مهمة') || lowerMessage.contains('إضافة')) {
      return ChatMessage(
        text: 'ممتاز! يمكنني مساعدتك في إنشاء مهمة جديدة. ما هي المهمة التي تريد إضافتها؟',
        isUser: false,
        suggestions: [
          'دراسة الرياضيات',
          'ممارسة الرياضة',
          'قراءة كتاب',
          'إنجاز مشروع عمل',
        ],
      );
    } else if (lowerMessage.contains('تحليل') || lowerMessage.contains('إحصائيات')) {
      return ChatMessage(
        text: 'يمكنني تحليل مهامك وإعطائك رؤى مفيدة. بناءً على أنماطك، أرى أنك تفضل العمل في الصباح. هل تريد اقتراحات لتحسين إنتاجيتك؟',
        isUser: false,
        suggestions: [
          'نعم، أريد اقتراحات',
          'عرض إحصائياتي',
          'تحليل أنماطي',
          'اقتراحات تحسين',
        ],
      );
    } else if (lowerMessage.contains('مساعدة') || lowerMessage.contains('مساعدة')) {
      return ChatMessage(
        text: 'أنا هنا لمساعدتك! يمكنني:\n• إنشاء مهام ذكية\n• تحليل أنماطك\n• اقتراح تحسينات\n• مساعدتك في التخطيط\n\nما الذي تريد المساعدة فيه؟',
        isUser: false,
        suggestions: [
          'إنشاء مهمة ذكية',
          'تحليل إنتاجيتي',
          'اقتراحات تحسين',
          'مساعدة في التخطيط',
        ],
      );
    } else if (lowerMessage.contains('تخطيط') || lowerMessage.contains('جدولة')) {
      return ChatMessage(
        text: 'يمكنني مساعدتك في تخطيط يومك. بناءً على مهامك الحالية، أقترح عليك:\n• البدء بالمهام الصعبة في الصباح\n• أخذ استراحات منتظمة\n• تخصيص وقت للمراجعة\n\nهل تريد جدولة تلقائية لمهامك؟',
        isUser: false,
        suggestions: [
          'نعم، جدولة تلقائية',
          'عرض اقتراحاتي',
          'تحليل أوقاتي',
          'مساعدة في الأولويات',
        ],
      );
    } else {
      return ChatMessage(
        text: 'أفهم أنك تريد المساعدة. يمكنني مساعدتك في إدارة مهامك وتحسين إنتاجيتك. ما الذي تريد التركيز عليه اليوم؟',
        isUser: false,
        suggestions: [
          'إنشاء مهام جديدة',
          'مراجعة مهامي',
          'تحليل إنتاجيتي',
          'اقتراحات تحسين',
        ],
      );
    }
  }

  void _selectSuggestion(String suggestion) {
    _messageController.text = suggestion;
    _sendMessage();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showAIOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'خيارات الذكاء الاصطناعي',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(FontAwesomeIcons.brain),
              title: const Text('تحليل ذكي'),
              subtitle: const Text('تحليل مهامك وأنماطك'),
              onTap: () {
                Navigator.pop(context);
                _sendAIMessage('تحليل ذكي لمهامي');
              },
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.lightbulb),
              title: const Text('اقتراحات ذكية'),
              subtitle: const Text('اقتراحات لتحسين إنتاجيتك'),
              onTap: () {
                Navigator.pop(context);
                _sendAIMessage('اقتراحات ذكية');
              },
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.chartLine),
              title: const Text('تحليل الإنتاجية'),
              subtitle: const Text('تحليل أدائك وإنتاجيتك'),
              onTap: () {
                Navigator.pop(context);
                _sendAIMessage('تحليل إنتاجيتي');
              },
            ),
            ListTile(
              leading: const Icon(FontAwesomeIcons.calendar),
              title: const Text('تخطيط ذكي'),
              subtitle: const Text('مساعدة في تخطيط يومك'),
              onTap: () {
                Navigator.pop(context);
                _sendAIMessage('تخطيط ذكي ليومي');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _sendAIMessage(String message) {
    _messageController.text = message;
    _sendMessage();
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final List<String> suggestions;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.suggestions = const [],
  });
}

