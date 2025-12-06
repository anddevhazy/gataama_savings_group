import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../services/security_service.dart';

class AiAssistantSection extends StatefulWidget {
  final String userId;

  const AiAssistantSection({
    Key? key,
    required this.userId,
  }) : super(key: key);

  @override
  State<AiAssistantSection> createState() => _AiAssistantSectionState();
}

class _AiAssistantSectionState extends State<AiAssistantSection> {
  final SecurityService _securityService = SecurityService();
  final TextEditingController _messageController = TextEditingController();
  String? _conversationId;
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _startConversation() async {
    try {
      setState(() => _isLoading = true);
      _conversationId = await _securityService.createAIConversation(
        widget.userId,
        'Security Assistant ${DateTime.now().toString()}',
      );
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    if (_conversationId == null) {
      await _startConversation();
      if (_conversationId == null) return;
    }

    final userMessage = _messageController.text.trim();
    _messageController.clear();

    try {
      setState(() {
        _messages.add({
          'is_user_message': true,
          'message_text': userMessage,
          'timestamp': DateTime.now().toIso8601String(),
        });
        _isLoading = true;
      });

      await _securityService.sendAIMessage(
        conversationId: _conversationId!,
        messageText: userMessage,
        isUserMessage: true,
      );

      // Simulate AI response (replace with actual AI service call)
      await Future.delayed(const Duration(seconds: 1));

      final aiResponse = _generateAIResponse(userMessage);

      await _securityService.sendAIMessage(
        conversationId: _conversationId!,
        messageText: aiResponse,
        isUserMessage: false,
      );

      setState(() {
        _messages.add({
          'is_user_message': false,
          'message_text': aiResponse,
          'timestamp': DateTime.now().toIso8601String(),
        });
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  String _generateAIResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();

    if (lowerMessage.contains('balance') || lowerMessage.contains('wallet')) {
      return 'Your total wallet balance across all connected blockchain wallets is currently \$0.00. Would you like to add a wallet or check transaction history?';
    } else if (lowerMessage.contains('security') ||
        lowerMessage.contains('authentication')) {
      return 'I can help you with security settings. Currently, you can enable biometric authentication (Face ID/Fingerprint) and multi-factor authentication. Would you like to enable any of these features?';
    } else if (lowerMessage.contains('compliance') ||
        lowerMessage.contains('gdpr')) {
      return 'Your compliance status shows varying levels across different standards. I recommend reviewing and updating your GDPR consents and enabling additional security measures to improve your compliance score.';
    } else if (lowerMessage.contains('transaction')) {
      return 'I can help you track blockchain transactions. Please specify which wallet you\'d like to check, or I can show you recent transactions across all wallets.';
    } else {
      return 'I\'m your AI security assistant. I can help you with:\n• Security settings and authentication\n• Wallet management and transactions\n• Compliance status and reports\n• Privacy controls\n\nWhat would you like to know?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 300.h,
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12.w),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Expanded(
                child: _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.smart_toy,
                              size: 64.w,
                              color: Colors.grey.shade300,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Ask me anything about security',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.all(12.w),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final isUser = message['is_user_message'] as bool;
                          return _buildMessageBubble(
                            message['message_text'] as String,
                            isUser,
                          );
                        },
                      ),
              ),
              if (_isLoading)
                Padding(
                  padding: EdgeInsets.all(12.w),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 20.w,
                        height: 20.h,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'AI is typing...',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Type your message...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24.w),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    IconButton(
                      onPressed: _sendMessage,
                      icon: Icon(
                        Icons.send,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isUser ? Theme.of(context).primaryColor : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16.w),
        ),
        constraints: BoxConstraints(maxWidth: 250.w),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13.sp,
            color: isUser ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}