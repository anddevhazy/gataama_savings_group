import 'package:flutter/material.dart';

class VoiceAssistantWidget extends StatelessWidget {
  final Function(String) onVoiceCommand;
  final bool isListening;
  final String voiceText;

  const VoiceAssistantWidget({
    Key? key,
    required this.onVoiceCommand,
    required this.isListening,
    required this.voiceText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    isListening ? Icons.mic : Icons.mic_none,
                    size: 64,
                    color: isListening ? Colors.red : Colors.blue,
                  ),
                  SizedBox(height: 16),
                  Text(
                    isListening
                        ? 'Listening...'
                        : 'Tap to speak with AI Assistant',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (voiceText.isNotEmpty) ...[
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        voiceText,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Quick Commands',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          _buildQuickCommand(
            context,
            'Portfolio Health',
            'Ask about your portfolio health score',
            Icons.health_and_safety,
            () => onVoiceCommand('What is my portfolio health?'),
          ),
          _buildQuickCommand(
            context,
            'Recommendations',
            'Get AI investment recommendations',
            Icons.lightbulb_outline,
            () => onVoiceCommand('Show me my recommendations'),
          ),
          _buildQuickCommand(
            context,
            'Market Insights',
            'Get current market sentiment',
            Icons.trending_up,
            () => onVoiceCommand('What is the market sentiment?'),
          ),
          SizedBox(height: 24),
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        'Tips for Voice Commands',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '• Speak clearly and at a normal pace\n'
                    '• Ask about portfolio, recommendations, or market\n'
                    '• Use natural language questions\n'
                    '• Wait for response before next command',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickCommand(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(icon, color: Colors.blue.shade700),
        ),
        title: Text(title),
        subtitle: Text(description),
        trailing: Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
