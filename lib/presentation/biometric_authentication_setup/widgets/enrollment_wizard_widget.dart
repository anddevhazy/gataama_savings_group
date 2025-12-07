import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../services/biometric_auth_service.dart';

class EnrollmentWizardWidget extends StatefulWidget {
  final String biometricType;

  const EnrollmentWizardWidget({super.key, required this.biometricType});

  @override
  State<EnrollmentWizardWidget> createState() => _EnrollmentWizardWidgetState();
}

class _EnrollmentWizardWidgetState extends State<EnrollmentWizardWidget> {
  final BiometricAuthService _biometricService = BiometricAuthService();
  int _currentStep = 0;
  double _sensitivityLevel = 5.0;
  bool _isEnrolling = false;

  List<String> get _steps {
    switch (widget.biometricType) {
      case 'fingerprint':
        return ['Prepare', 'Position Finger', 'Capture', 'Verify', 'Complete'];
      case 'face_id':
        return ['Prepare', 'Face Position', 'Capture', 'Adjust', 'Complete'];
      case 'voice':
        return ['Prepare', 'Voice Sample', 'Repeat', 'Calibrate', 'Complete'];
      case 'behavioral':
        return ['Prepare', 'Analysis', 'Learning', 'Validation', 'Complete'];
      default:
        return ['Start', 'Process', 'Complete'];
    }
  }

  String get _biometricTitle {
    switch (widget.biometricType) {
      case 'fingerprint':
        return 'Fingerprint Enrollment';
      case 'face_id':
        return 'Face ID Enrollment';
      case 'voice':
        return 'Voice Recognition Setup';
      case 'behavioral':
        return 'Behavioral Analysis Setup';
      default:
        return 'Biometric Enrollment';
    }
  }

  Future<void> _completeEnrollment() async {
    setState(() => _isEnrolling = true);

    try {
      // Step 1: Add the biometric method
      await _biometricService.addBiometricMethod(
        methodType: widget.biometricType,
      );

      // Step 2: Get the newly created setting ID
      final settings = await _biometricService.getBiometricSettings();
      final newSetting = settings.firstWhere(
        (s) =>
            s['method_type'] == widget.biometricType &&
            s['status'] == 'pending_setup',
        orElse: () => null,
      );

      if (newSetting != null) {
        final settingId = newSetting['id'];

        // Step 3: Update sensitivity level
        await _biometricService.updateSensitivity(
          settingId,
          _sensitivityLevel,
        );

        // Step 4: Complete enrollment
        await _biometricService.completeBiometricEnrollment(settingId);

        setState(() => _isEnrolling = false);

        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$_biometricTitle completed successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception('Failed to retrieve biometric setting');
      }
    } catch (error) {
      setState(() => _isEnrolling = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to complete enrollment: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.symmetric(vertical: 2.h),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _biometricTitle,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context, false),
                ),
              ],
            ),
          ),

          Divider(),

          // Progress indicator
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            child: Row(
              children: List.generate(
                _steps.length,
                (index) => Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 1.w),
                    height: 4,
                    decoration: BoxDecoration(
                      color: index <= _currentStep
                          ? Colors.blue
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Step content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: Column(
                children: [
                  Text(
                    'Step ${_currentStep + 1} of ${_steps.length}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    _steps[_currentStep],
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  _buildStepContent(),
                  if (_currentStep == _steps.length - 2) ...[
                    SizedBox(height: 3.h),
                    _buildSensitivitySlider(),
                  ],
                ],
              ),
            ),
          ),

          // Action buttons
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _currentStep--),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                if (_currentStep > 0) SizedBox(width: 3.w),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isEnrolling
                        ? null
                        : () {
                            if (_currentStep == _steps.length - 1) {
                              _completeEnrollment();
                            } else {
                              setState(() => _currentStep++);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      backgroundColor: Colors.blue,
                    ),
                    child: _isEnrolling
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : Text(
                            _currentStep == _steps.length - 1
                                ? 'Complete'
                                : 'Continue',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    final stepDescriptions = {
      'fingerprint': [
        'Place your device on a stable surface',
        'Place your finger on the sensor',
        'Hold steady while we capture your fingerprint',
        'Lift and place again to verify',
        'Enrollment complete!',
      ],
      'face_id': [
        'Find a well-lit area',
        'Position your face in the circle',
        'Move your head slowly in a circle',
        'Adjust position for better capture',
        'Face ID enrollment complete!',
      ],
      'voice': [
        'Find a quiet environment',
        'Speak the phrase shown',
        'Repeat the phrase 3 times',
        'Calibrating voice pattern',
        'Voice recognition setup complete!',
      ],
      'behavioral': [
        'We will analyze your usage patterns',
        'Use your device normally for 5 minutes',
        'Machine learning in progress',
        'Pattern validation complete',
        'Behavioral analysis setup complete!',
      ],
    };

    final descriptions = stepDescriptions[widget.biometricType] ??
        List.generate(_steps.length, (i) => 'Processing step ${i + 1}');

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            _getStepIcon(),
            size: 64.sp,
            color: Colors.blue,
          ),
          SizedBox(height: 2.h),
          Text(
            descriptions[_currentStep],
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _getStepIcon() {
    switch (widget.biometricType) {
      case 'fingerprint':
        return Icons.fingerprint;
      case 'face_id':
        return Icons.face;
      case 'voice':
        return Icons.mic;
      case 'behavioral':
        return Icons.psychology;
      default:
        return Icons.security;
    }
  }

  Widget _buildSensitivitySlider() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sensitivity Level',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Adjust how strictly the system verifies your biometric data',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 2.h),
          Slider(
            value: _sensitivityLevel,
            min: 1,
            max: 10,
            divisions: 9,
            label: _sensitivityLevel.round().toString(),
            onChanged: (value) => setState(() => _sensitivityLevel = value),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Less Strict', style: TextStyle(fontSize: 11.sp)),
              Text('More Strict', style: TextStyle(fontSize: 11.sp)),
            ],
          ),
        ],
      ),
    );
  }
}
