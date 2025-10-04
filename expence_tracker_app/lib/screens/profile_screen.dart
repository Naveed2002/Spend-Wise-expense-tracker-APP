import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), centerTitle: true),
      body: Container(
        decoration: const BoxDecoration(color: Color(0xFF0F0B1A)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile Header
              Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Color(0xFF25213A),
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Color(0xFF6C63FF),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Sana Sana',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sana.Sana@gmail.com',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF25213A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Premium User',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Profile Options
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A162D),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildProfileOption(
                      context,
                      Icons.settings,
                      'Settings',
                      'Manage app preferences and settings',
                      () => _navigateToSettings(context),
                    ),
                    const Divider(
                      height: 1,
                      color: Color(0xFF25213A),
                      indent: 20,
                      endIndent: 20,
                    ),
                    _buildProfileOption(
                      context,
                      Icons.info,
                      'About App',
                      'Learn more about Spend Wise',
                      () => _showAboutDialog(context),
                    ),
                    const Divider(
                      height: 1,
                      color: Color(0xFF25213A),
                      indent: 20,
                      endIndent: 20,
                    ),
                    _buildProfileOption(
                      context,
                      Icons.help,
                      'Help & Support',
                      'Get help and contact support',
                      () => _showHelpDialog(context),
                    ),
                    const Divider(
                      height: 1,
                      color: Color(0xFF25213A),
                      indent: 20,
                      endIndent: 20,
                    ),
                    _buildProfileOption(
                      context,
                      Icons.account_circle,
                      'Manage Account',
                      'Update your account information',
                      () => _showAccountDialog(context),
                    ),
                    const Divider(
                      height: 1,
                      color: Color(0xFF25213A),
                      indent: 20,
                      endIndent: 20,
                    ),
                    _buildProfileOption(
                      context,
                      Icons.privacy_tip,
                      'Privacy Policy',
                      'Read our privacy policy',
                      () => _showPrivacyPolicy(context),
                    ),
                    const Divider(
                      height: 1,
                      color: Color(0xFF25213A),
                      indent: 20,
                      endIndent: 20,
                    ),
                    _buildProfileOption(
                      context,
                      Icons.logout,
                      'Logout',
                      'Sign out of your account',
                      () => _showLogoutDialog(context),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // App Version
              Center(
                child: Text(
                  'Spend Wise v1.0.0',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF25213A),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: const Color(0xFF6C63FF)),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Color(0xFFB5B0D0), fontSize: 14),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        color: Color(0xFFB5B0D0),
        size: 16,
      ),
      onTap: onTap,
    );
  }

  void _navigateToSettings(BuildContext context) {
    // Navigate to settings screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings screen would open here'),
        backgroundColor: Color(0xFF6C63FF),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A162D),
          title: const Text(
            'About Spend Wise',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Spend Wise is a personal expense tracking application designed to help you manage your finances effectively. '
            'Track your spending, analyze your expenses, and gain insights into your financial habits.\n\n'
            'Version: 1.0.0\n'
            'Developed with ❤️ for financial wellness.',
            style: TextStyle(color: Color(0xFFB5B0D0)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFF6C63FF)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A162D),
          title: const Text(
            'Help & Support',
            style: TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Need help? Contact us:\n',
                style: TextStyle(color: Color(0xFFB5B0D0)),
              ),
              GestureDetector(
                onTap: () async {
                  final Uri emailLaunchUri = Uri(
                    scheme: 'mailto',
                    path: 'support@spendwise.app',
                    query: encodeQueryParameters(<String, String>{
                      'subject': 'Spend Wise Support Request',
                    }),
                  );
                  if (await launchUrl(emailLaunchUri)) {
                    await launchUrl(emailLaunchUri);
                  }
                },
                child: const Text(
                  '📧 support@spendwise.app',
                  style: TextStyle(
                    color: Color(0xFF6C63FF),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Visit our website for FAQs and tutorials:',
                style: TextStyle(color: Color(0xFFB5B0D0)),
              ),
              GestureDetector(
                onTap: () async {
                  final Uri websiteUri = Uri.parse('https://spendwise.app');
                  if (await launchUrl(websiteUri)) {
                    await launchUrl(websiteUri);
                  }
                },
                child: const Text(
                  '🌐 spendwise.app',
                  style: TextStyle(
                    color: Color(0xFF6C63FF),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFF6C63FF)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A162D),
          title: const Text(
            'Manage Account',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Account management features would be implemented here.\n\n'
            'You would be able to:\n'
            '• Update your profile information\n'
            '• Change your password\n'
            '• Link bank accounts\n'
            '• Set up notifications',
            style: TextStyle(color: Color(0xFFB5B0D0)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFF6C63FF)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A162D),
          title: const Text(
            'Privacy Policy',
            style: TextStyle(color: Colors.white),
          ),
          content: const SingleChildScrollView(
            child: Text(
              'Your privacy is important to us. This privacy policy explains how we collect, use, and protect your personal information.\n\n'
              'Information We Collect:\n'
              '• Account information (name, email)\n'
              '• Financial data (expense records)\n'
              '• Usage data (app interactions)\n\n'
              'How We Use Your Information:\n'
              '• To provide and improve our services\n'
              '• To analyze usage patterns\n'
              '• To communicate with you\n\n'
              'Data Security:\n'
              'We implement industry-standard security measures to protect your data.\n\n'
              'Changes to This Policy:\n'
              'We may update this policy from time to time. We will notify you of any changes by posting the new policy on this page.',
              style: TextStyle(color: Color(0xFFB5B0D0)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFF6C63FF)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A162D),
          title: const Text('Logout', style: TextStyle(color: Colors.white)),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: Color(0xFFB5B0D0)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFFB5B0D0)),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Logged out successfully'),
                    backgroundColor: Color(0xFF6C63FF),
                  ),
                );
              },
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (MapEntry<String, String> e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
}
