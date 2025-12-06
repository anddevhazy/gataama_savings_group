import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../services/ai_robo_advisory_service.dart';
import '../../widgets/custom_app_bar.dart';
import './widgets/market_sentiment_card.dart';
import './widgets/portfolio_health_card.dart';
import './widgets/recommendation_card.dart';
import './widgets/voice_assistant_widget.dart';

class AiRoboAdvisoryDashboard extends StatefulWidget {
  const AiRoboAdvisoryDashboard({Key? key}) : super(key: key);

  @override
  State<AiRoboAdvisoryDashboard> createState() =>
      _AiRoboAdvisoryDashboardState();
}

class _AiRoboAdvisoryDashboardState extends State<AiRoboAdvisoryDashboard>
    with TickerProviderStateMixin {
  final AiRoboAdvisoryService _advisoryService = AiRoboAdvisoryService();
  final FlutterTts _flutterTts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  Map<String, dynamic>? _riskProfile;
  List<dynamic> _recommendations = [];
  List<dynamic> _marketSentiment = [];
  Map<String, dynamic>? _portfolioHealth;
  bool _isLoading = true;
  bool _isListening = false;
  String _voiceText = '';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializeTts();
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> _initializeTts() async {
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);
      final profile = await _advisoryService.getRiskProfile();
      final recommendations =
          await _advisoryService.getInvestmentRecommendations();
      final sentiment = await _advisoryService.getMarketSentiment();
      final health = await _advisoryService.calculatePortfolioHealth();

      setState(() {
        _riskProfile = profile;
        _recommendations = recommendations;
        _marketSentiment = sentiment;
        _portfolioHealth = health;
        _isLoading = false;
      });
    } catch (error) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $error')),
      );
    }
  }

  Future<void> _handleVoiceCommand(String command) async {
    final startTime = DateTime.now();
    String response = '';

    try {
      if (command.toLowerCase().contains('portfolio') ||
          command.toLowerCase().contains('health')) {
        response = _getPortfolioHealthResponse();
      } else if (command.toLowerCase().contains('recommendation')) {
        response = _getRecommendationsResponse();
      } else if (command.toLowerCase().contains('market')) {
        response = _getMarketSentimentResponse();
      } else {
        response =
            'I can help you with portfolio health, recommendations, or market insights. What would you like to know?';
      }

      await _flutterTts.speak(response);

      final executionTime = DateTime.now().difference(startTime).inMilliseconds;
      await _advisoryService.logVoiceCommand(
        commandText: command,
        commandType: 'query',
        responseText: response,
        success: true,
        executionTimeMs: executionTime,
      );
    } catch (error) {
      response = 'Sorry, I encountered an error processing your request.';
      await _flutterTts.speak(response);
    }
  }

  String _getPortfolioHealthResponse() {
    if (_portfolioHealth == null) {
      return 'Complete your risk assessment to get portfolio health insights.';
    }
    final score = _portfolioHealth!['score'];
    final status = _portfolioHealth!['status'];
    return 'Your portfolio health score is ${score.toInt()} out of 100, which is $status. ${_portfolioHealth!['message']}';
  }

  String _getRecommendationsResponse() {
    if (_recommendations.isEmpty) {
      return 'You currently have no active investment recommendations.';
    }
    final highPriority =
        _recommendations.where((r) => r['priority'] == 'high').length;
    return 'You have ${_recommendations.length} active recommendations, including $highPriority high priority items. Check your dashboard for details.';
  }

  String _getMarketSentimentResponse() {
    if (_marketSentiment.isEmpty) {
      return 'Market sentiment data is currently unavailable.';
    }
    final topSector = _marketSentiment.first;
    return 'The ${topSector['sector']} sector is showing a sentiment score of ${topSector['sentiment_score']} with ${topSector['confidence_level']}% confidence.';
  }

  Future<void> _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          setState(() => _voiceText = result.recognizedWords);
          if (result.finalResult) {
            _handleVoiceCommand(result.recognizedWords);
            _stopListening();
          }
        },
      );
    }
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'AI Robo-Advisory',
        variant: CustomAppBarVariant.withBackButton,
        actions: [
          IconButton(
            icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
            onPressed: _isListening ? _stopListening : _startListening,
            color: _isListening ? Colors.red : null,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_isListening)
                  Container(
                    padding: EdgeInsets.all(12),
                    color: Colors.red.shade50,
                    child: Row(
                      children: [
                        Icon(Icons.mic, color: Colors.red),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _voiceText.isEmpty
                                ? 'Listening...'
                                : 'You said: $_voiceText',
                            style: TextStyle(color: Colors.red.shade900),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_portfolioHealth != null) _buildPortfolioHealthHeader(),
                TabBar(
                  controller: _tabController,
                  labelColor: Colors.blue,
                  unselectedLabelColor: Colors.grey,
                  isScrollable: true,
                  tabs: [
                    Tab(text: 'Overview'),
                    Tab(text: 'Recommendations'),
                    Tab(text: 'Market Insights'),
                    Tab(text: 'Voice Assistant'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(),
                      _buildRecommendationsTab(),
                      _buildMarketInsightsTab(),
                      _buildVoiceAssistantTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildPortfolioHealthHeader() {
    return PortfolioHealthCard(
      portfolioHealth: _portfolioHealth!,
      onRefresh: _loadData,
    );
  }

  Widget _buildOverviewTab() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        _buildRiskProfileCard(),
        SizedBox(height: 16),
        Text(
          'Top Recommendations',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        ..._recommendations.take(3).map((rec) => RecommendationCard(
              recommendation: rec,
              onTap: () => _showRecommendationDetails(rec),
            )),
        SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => _tabController.animateTo(1),
          icon: Icon(Icons.arrow_forward),
          label: Text('View All Recommendations'),
        ),
      ],
    );
  }

  Widget _buildRiskProfileCard() {
    if (_riskProfile == null) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(Icons.assessment_outlined, size: 48, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'Complete Your Risk Assessment',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Get personalized investment recommendations based on your financial goals',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Risk assessment feature coming soon!')),
                  );
                },
                child: Text('Start Assessment'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Risk Profile',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Chip(
                  label: Text(
                      _riskProfile!['risk_tolerance'].toString().toUpperCase()),
                  backgroundColor: Colors.blue.shade100,
                ),
              ],
            ),
            SizedBox(height: 12),
            _buildProfileRow('Investment Horizon',
                '${_riskProfile!['investment_horizon_years']} years'),
            _buildProfileRow('Monthly Income',
                '\$${(_riskProfile!['monthly_income'] ?? 0).toStringAsFixed(0)}'),
            _buildProfileRow('Savings Goal',
                '\$${(_riskProfile!['savings_goal'] ?? 0).toStringAsFixed(0)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildRecommendationsTab() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        if (_recommendations.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'No active recommendations at this time',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
        ..._recommendations.map((rec) => RecommendationCard(
              recommendation: rec,
              onTap: () => _showRecommendationDetails(rec),
            )),
      ],
    );
  }

  Widget _buildMarketInsightsTab() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Text(
          'Market Sentiment Analysis',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        ..._marketSentiment.map((sentiment) => MarketSentimentCard(
              sentiment: sentiment,
              onSpeak: () => _speakMarketInsight(sentiment),
            )),
      ],
    );
  }

  Widget _buildVoiceAssistantTab() {
    return VoiceAssistantWidget(
      onVoiceCommand: _handleVoiceCommand,
      isListening: _isListening,
      voiceText: _voiceText,
    );
  }

  void _showRecommendationDetails(Map<String, dynamic> rec) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      rec['recommendation_type'],
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.volume_up),
                    onPressed: () => _flutterTts.speak(rec['reasoning']),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Chip(
                label: Text(rec['asset_category']),
                backgroundColor: Colors.blue.shade100,
              ),
              SizedBox(height: 16),
              Text(
                'Suggested Allocation',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${rec['suggested_allocation_percentage']}%',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Expected Return: ${rec['expected_return']}%'),
                      Text('Risk Score: ${rec['risk_score']}/10'),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 16),
              Text(
                'AI Analysis',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(rec['reasoning']),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Dismiss'),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(
                                  'Investment execution feature coming soon!')),
                        );
                      },
                      child: Text('Execute'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _speakMarketInsight(Map<String, dynamic> sentiment) async {
    final text =
        'The ${sentiment['sector']} sector has a sentiment score of ${sentiment['sentiment_score']} with ${sentiment['confidence_level']} percent confidence. ${sentiment['ai_insights']}';
    await _flutterTts.speak(text);
  }
}