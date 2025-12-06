import 'package:flutter/material.dart';
import 'package:gataama/core/app_export.dart';
import 'package:gataama/presentation/onboarding_tutorial/widgets/progress_indicator_widget.dart';
import 'package:gataama/presentation/onboarding_tutorial/widgets/tutorial_step_widget.dart';
import 'package:gataama/widgets/custom_app_bar.dart';
import 'package:sizer/sizer.dart';

import '../../services/supabase_service.dart';

class OnboardingTutorialScreen extends StatefulWidget {
  const OnboardingTutorialScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingTutorialScreen> createState() =>
      _OnboardingTutorialScreenState();
}

class _OnboardingTutorialScreenState extends State<OnboardingTutorialScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _tutorialSteps = [
    {
      'title': 'Welcome to Gataama',
      'description':
          'Experience the power of traditional savings circles (ROSCA) modernized for the digital age. Save together, achieve more!',
      'image':
          'https://images.unsplash.com/photo-1495268511800-efd90c2b87ca',
      'semanticLabel':
          'Group of diverse people celebrating financial success together with raised hands',
      'action': 'Get Started',
    },
    {
      'title': 'Create Your Savings Group',
      'description':
          'Start a group with friends, family, or colleagues. Set contribution amounts, meeting schedules, and payout rotations.',
      'image':
          'https://images.unsplash.com/photo-1681164315051-add1906a9b07',
      'semanticLabel':
          'Young professionals collaborating around laptop planning financial goals',
      'action': 'Try Creating a Group',
    },
    {
      'title': 'Track Contributions',
      'description':
          'Make secure payments through mobile money or bank transfer. Track your contributions and see group progress in real-time.',
      'image':
          'https://images.unsplash.com/photo-1603899122361-e99b4f6fecf5',
      'semanticLabel':
          'Person using smartphone for mobile banking transaction with green checkmark',
      'action': 'Explore Payments',
    },
    {
      'title': 'Manage Meetings',
      'description':
          'Schedule group meetings, receive reminders, and participate in group decisions. Stay connected with group chat.',
      'image':
          'https://images.unsplash.com/flagged/photo-1559733404-9b79677fc959',
      'semanticLabel':
          'Business meeting with people discussing financial charts and graphs on laptop',
      'action': 'See Meeting Features',
    },
    {
      'title': 'Achieve Your Goals',
      'description':
          'Watch your savings grow! Receive your payout when it is your turn and achieve your financial dreams together.',
      'image':
          'https://images.unsplash.com/photo-1515799427772-332f0b7962cc',
      'semanticLabel':
          'Happy woman celebrating achievement with arms raised against blue sky',
      'action': 'Start Saving Now',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _tutorialSteps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeTutorial();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeTutorial() async {
    setState(() => _isLoading = true);

    try {
      final userId = SupabaseService.instance.client.auth.currentUser?.id;

      if (userId != null) {
        await SupabaseService.instance.client
            .from('onboarding_progress')
            .upsert({
          'user_id': userId,
          'completed_steps': List.generate(_tutorialSteps.length, (i) => i),
          'current_step': _tutorialSteps.length,
          'completed': true,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }

      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.dashboardHome);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save progress: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _skipTutorial() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Skip Tutorial?'),
        content: const Text(
            'You can always access this tutorial later from your profile settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _completeTutorial();
            },
            child: const Text('Skip'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        variant: CustomAppBarVariant.withBackButton,
        title: 'Getting Started',
        actions: [
          if (_currentStep < _tutorialSteps.length - 1)
            TextButton(
              onPressed: _skipTutorial,
              child: Text(
                'Skip',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primaryLight,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                ProgressIndicatorWidget(
                  currentStep: _currentStep,
                  totalSteps: _tutorialSteps.length,
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() => _currentStep = index);
                    },
                    itemCount: _tutorialSteps.length,
                    itemBuilder: (context, index) {
                      return TutorialStepWidget(
                        title: _tutorialSteps[index]['title'],
                        description: _tutorialSteps[index]['description'],
                        imageUrl: _tutorialSteps[index]['image'],
                        semanticLabel: _tutorialSteps[index]['semanticLabel'],
                        actionLabel: _tutorialSteps[index]['action'],
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(16.sp),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (_currentStep > 0)
                        ElevatedButton(
                          onPressed: _previousStep,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[200],
                            foregroundColor: Colors.black87,
                            padding: EdgeInsets.symmetric(
                                horizontal: 24.sp, vertical: 12.sp),
                          ),
                          child: const Text('Previous'),
                        )
                      else
                        const SizedBox(width: 100),
                      ElevatedButton(
                        onPressed: _nextStep,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryLight,
                          padding: EdgeInsets.symmetric(
                              horizontal: 24.sp, vertical: 12.sp),
                        ),
                        child: Text(
                          _currentStep == _tutorialSteps.length - 1
                              ? 'Get Started'
                              : 'Next',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}