import 'package:flutter/material.dart';
import 'package:gataama/presentation/financial_reports/financial_reports.dart';
import 'package:gataama/presentation/group_chat/group_chat.dart';
import 'package:gataama/presentation/onboarding_tutorial/onboarding_tutorial.dart';
import 'package:gataama/presentation/super_admin_dashboard/super_admin_dashboard.dart';

import '../presentation/ai_robo_advisory_dashboard/ai_robo_advisory_dashboard.dart';
import '../presentation/authentication_welcome/authentication_welcome.dart';
import '../presentation/biometric_authentication_setup/biometric_authentication_setup.dart';
import '../presentation/create_group/create_group.dart';
import '../presentation/dashboard_home/dashboard_home.dart';
import '../presentation/esg_investment_portfolio/esg_investment_portfolio.dart';
import '../presentation/financial_planning_center/financial_planning_center.dart';
import '../presentation/forgot_password/forgot_password.dart';
import '../presentation/group_details/group_details.dart';
import '../presentation/groups_list/groups_list_screen.dart';
import '../presentation/investment_portfolio_manager/investment_portfolio_manager.dart';
import '../presentation/make_payment/make_payment.dart';
import '../presentation/otp_verification/otp_verification_screen.dart';
import '../presentation/professional_dashboard_home/professional_dashboard_home.dart';
import '../presentation/security_compliance_hub/security_compliance_hub.dart';
import '../presentation/sign_in_flow/sign_in_flow.dart';
import '../presentation/sign_up_flow/sign_up_flow.dart';
import '../presentation/signin/signin.dart';
import '../presentation/signup/signup.dart';
import '../presentation/tax_optimization_center/tax_optimization_center.dart';
import '../presentation/unified_account_management_hub/unified_account_management_hub.dart';
import '../presentation/user_profile/user_profile.dart';

class AppRoutes {
  static const String initial = '/';
  static const String authenticationWelcome = '/authentication-welcome';
  static const String signInFlow = '/sign-in-flow';
  static const String signUpFlow = '/sign-up-flow';
  static const String signIn = '/signin';
  static const String signUp = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String makePayment = '/make-payment';
  static const String userProfile = '/user-profile';
  static const String groupDetails = '/group-details';
  static const String groups = '/groups';
  static const String createGroup = '/create-group';
  static const String dashboardHome = '/dashboard-home';
  static const String groupChat = '/group-chat';
  static const String financialReports = '/financial-reports';
  static const String onboardingTutorial = '/onboarding-tutorial';
  static const String superAdminDashboard = '/super-admin-dashboard';
  static const String otpVerification = '/otp-verification';
  static const String esgInvestmentPortfolio = '/esg-investment-portfolio';
  static const String taxOptimizationCenter = '/tax-optimization-center';
  static const String securityComplianceHub = '/security-compliance-hub';
  static const String biometricAuthenticationSetup =
      '/biometric-authentication-setup';
  static const String aiRoboAdvisoryDashboard = '/ai-robo-advisory-dashboard';
  static const String unifiedAccountManagementHub =
      '/unified-account-management-hub';
  static const String financialPlanningCenter = '/financial-planning-center';
  static const String professionalDashboardHome =
      '/professional-dashboard-home';
  static const String investmentPortfolioManager =
      '/investment-portfolio-manager';

  static Map<String, WidgetBuilder> get routes => {
        initial: (context) => const AuthenticationWelcome(),
        authenticationWelcome: (context) => const AuthenticationWelcome(),
        signInFlow: (context) => const SignInFlow(),
        signUpFlow: (context) => const SignUpFlow(),
        signIn: (context) => const SignIn(),
        signUp: (context) => const SignUp(),
        forgotPassword: (context) => const ForgotPassword(),
        makePayment: (context) => const MakePayment(),
        userProfile: (context) => const UserProfile(),
        groupDetails: (context) {
          print('🔍 [AppRoutes] Navigating to groupDetails route');
          final args = ModalRoute.of(context)!.settings.arguments;
          print('📋 [AppRoutes] Raw arguments: $args');
          print('📊 [AppRoutes] Arguments type: ${args.runtimeType}');

          final groupId = args as String?;
          print('🆔 [AppRoutes] Extracted groupId: "$groupId"');

          if (groupId == null || groupId.isEmpty) {
            print('❌ [AppRoutes] ERROR: GroupId is null or empty!');
            print('⚠️ [AppRoutes] This will cause UUID validation error');
            print(
                '🔙 [AppRoutes] Defaulting to empty string (will show error in GroupDetails)');
          }

          return GroupDetails(groupId: groupId ?? '');
        },
        groups: (context) => const GroupsListScreen(),
        createGroup: (context) => const CreateGroup(),
        dashboardHome: (context) => const DashboardHome(),
        groupChat: (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, String>;
          return GroupChatScreen(
            groupId: args['groupId']!,
            groupName: args['groupName']!,
          );
        },
        financialReports: (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, String>;
          return FinancialReportsScreen(
            groupId: args['groupId']!,
            groupName: args['groupName']!,
          );
        },
        onboardingTutorial: (context) => const OnboardingTutorialScreen(),
        superAdminDashboard: (context) => const SuperAdminDashboardScreen(),
        otpVerification: (context) {
          final args = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>;
          return OTPVerificationScreen(
            phoneNumber: args['phoneNumber'] as String,
            fullName: args['fullName'] as String,
            isSignUp: args['isSignUp'] as bool? ?? true,
          );
        },
        esgInvestmentPortfolio: (context) => const EsgInvestmentPortfolio(),
        taxOptimizationCenter: (context) => const TaxOptimizationCenter(),
        securityComplianceHub: (context) => const SecurityComplianceHub(),
        biometricAuthenticationSetup: (context) =>
            const BiometricAuthenticationSetup(),
        aiRoboAdvisoryDashboard: (context) => const AiRoboAdvisoryDashboard(),
        unifiedAccountManagementHub: (context) =>
            const UnifiedAccountManagementHub(),
        financialPlanningCenter: (context) => const FinancialPlanningCenter(),
        professionalDashboardHome: (context) =>
            const ProfessionalDashboardHome(),
        investmentPortfolioManager: (context) =>
            const InvestmentPortfolioManager(),
      };
}
