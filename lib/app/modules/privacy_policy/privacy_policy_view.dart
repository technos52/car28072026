import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../../../core/utils/ts.dart';
import '../../../core/utils/app_text.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColor.secondary,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: AppText(
          'Privacy Policy',
          style: Ts.semiBold18(color: AppColor.secondary),
        ),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              'Privacy Policy for Deal Matee App',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColor.secondary,
              ),
            ),
            SizedBox(height: 8),
            AppText(
              'Last Updated: 21/3/2026',
              style: TextStyle(
                fontSize: 14,
                color: AppColor.gray600,
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: 16),
            AppText(
              'Welcome to Deal Matee. Your privacy is important to us. This Privacy Policy explains how we collect, use, and protect your information when you use our mobile application (“App”).',
              style: TextStyle(
                fontSize: 14,
                color: AppColor.textcolor,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            _PolicySection(
              title: '1. Information We Collect',
              content:
                  'We collect the following types of information from users (car dealers):\n\n'
                  'a. Personal Information\n'
                  '• Full Name\n'
                  '• Mobile Number\n'
                  '• Email Address\n'
                  '• Business Name (if applicable)\n'
                  '• Location (State, City, Pincode)\n\n'
                  'b. Vehicle Information\n'
                  '• Car details (Brand, Model, Year, Fuel Type, Transmission, Color)\n'
                  '• Kilometers Driven\n'
                  '• Price and Description\n'
                  '• Car Images\n\n'
                  'c. Documents for Verification\n'
                  'To ensure trust and authenticity, we collect:\n'
                  '• ID Proof (Aadhar Card, PAN Card, etc.)\n'
                  '• Vehicle Documents (RC, Insurance, etc.)\n'
                  'These documents are reviewed and verified by our admin team.',
            ),
            _PolicySection(
              title: '2. How We Use Your Information',
              content:
                  'We use your data for the following purposes:\n'
                  '• To create and manage your account\n'
                  '• To verify dealer identity and vehicle authenticity\n'
                  '• To publish car listings on the platform\n'
                  '• To improve app functionality and user experience\n'
                  '• To communicate updates, approvals, or rejections\n'
                  '• To prevent fraud and ensure platform safety',
            ),
            _PolicySection(
              title: '3. Admin Verification',
              content:
                  'All dealer accounts and vehicle listings are subject to manual verification by our admin team.\n'
                  'We may approve, reject, or request additional documents for verification purposes.',
            ),
            _PolicySection(
              title: '4. Data Sharing',
              content:
                  'We do not sell your personal information. However, we may share:\n'
                  '• Public listing details (car info, dealer name, contact number) visible to users\n'
                  '• Information with legal authorities if required by law',
            ),
            _PolicySection(
              title: '5. Data Security',
              content:
                  'We implement appropriate security measures to protect your data, including:\n'
                  '• Secure servers and encrypted storage\n'
                  '• Restricted access to sensitive documents\n'
                  '• Regular monitoring for unauthorized access',
            ),
            _PolicySection(
              title: '6. Data Retention',
              content:
                  'We retain your information:\n'
                  '• As long as your account is active\n'
                  '• As required for legal or verification purposes\n'
                  'You can request account deletion anytime.',
            ),
            _PolicySection(
              title: '7. Your Rights',
              content:
                  'You have the right to:\n'
                  '• Access your personal data\n'
                  '• Update or correct your information\n'
                  '• Request deletion of your account\n'
                  '• Withdraw consent (may affect app usage)',
            ),
            _PolicySection(
              title: '8. Children’s Privacy',
              content:
                  'Deal Matee is not intended for users under the age of 18.\n'
                  'We do not knowingly collect data from minors.',
            ),
            _PolicySection(
              title: '9. Changes to This Policy',
              content:
                  'We may update this Privacy Policy from time to time.\n'
                  'Users will be notified of significant changes through the app.',
            ),
            _PolicySection(
              title: '10. Contact Us',
              content:
                  'If you have any questions or concerns, contact us:\n'
                  'Email: harshtuteja8800@gmail.com\n'
                  'Phone: 8448315995',
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String content;

  const _PolicySection({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColor.secondary,
            ),
          ),
          const SizedBox(height: 8),
          AppText(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: AppColor.textcolor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
