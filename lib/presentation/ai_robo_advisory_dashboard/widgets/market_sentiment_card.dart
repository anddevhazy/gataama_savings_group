import 'package:flutter/material.dart';

class MarketSentimentCard extends StatelessWidget {
  final Map<String, dynamic> sentiment;
  final VoidCallback onSpeak;

  const MarketSentimentCard({
    Key? key,
    required this.sentiment,
    required this.onSpeak,
  }) : super(key: key);

  Color _getSentimentColor(double score) {
    if (score >= 70) return Colors.green;
    if (score >= 50) return Colors.blue;
    if (score >= 30) return Colors.orange;
    return Colors.red;
  }

  IconData _getSentimentIcon(double score) {
    if (score >= 70) return Icons.trending_up;
    if (score >= 50) return Icons.show_chart;
    if (score >= 30) return Icons.trending_flat;
    return Icons.trending_down;
  }

  @override
  Widget build(BuildContext context) {
    final score = sentiment['sentiment_score'] ?? 50.0;
    final confidence = sentiment['confidence_level'] ?? 75.0;

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getSentimentColor(score).withAlpha(26),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getSentimentIcon(score),
                    color: _getSentimentColor(score),
                    size: 24,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sentiment['sector'] ?? 'Unknown Sector',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Sentiment Score: ${score.toStringAsFixed(1)} / 100',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.volume_up, color: Colors.blue),
                  onPressed: onSpeak,
                ),
              ],
            ),
            SizedBox(height: 12),
            LinearProgressIndicator(
              value: score / 100,
              backgroundColor: Colors.grey.shade200,
              valueColor:
                  AlwaysStoppedAnimation<Color>(_getSentimentColor(score)),
              minHeight: 6,
            ),
            SizedBox(height: 12),
            Text(
              sentiment['ai_insights'] ?? 'No insights available',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.verified, size: 14, color: Colors.blue),
                    SizedBox(width: 4),
                    Text(
                      'Confidence: ${confidence.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                if (sentiment['data_sources'] != null)
                  Text(
                    '${(sentiment['data_sources'] as List).length} Sources',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
