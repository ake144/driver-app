import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/settings_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final settingsController = Get.put(SettingsController());
  final authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: Obx(() {
        if (settingsController.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Loading settings...',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: settingsController.loadSettings,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // App Settings
                _buildSettingsSection(context, 'App Settings', [
                  _buildLanguageTile(context),
                  _buildThemeTile(context),
                ]),

                // Notifications
                _buildNotificationsSection(context),

                // Security & Privacy
                _buildSettingsSection(context, 'Security & Privacy', [
                  _buildAutoLoginTile(context),
                  _buildPrivacyTile(context),
                  _buildTermsTile(context),
                ]),

                // Support
                _buildSupportSection(context),

                // About
                _buildAboutSection(context),

                // Logout Button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _handleLogout(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 3,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Earnings'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              Get.toNamed('/home');
              break;
            case 1:
              Get.toNamed('/orders');
              break;
            case 2:
              Get.toNamed('/payment-history');
              break;
          }
        },
      ),
    );
  }

  Widget _buildSettingsSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: List.generate(
                children.length,
                (index) => Column(
                  children: [
                    children[index],
                    if (index < children.length - 1) const Divider(height: 1),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(BuildContext context) {
    return Obx(() {
      final lang = settingsController.settings.value?.language ?? 'en';
      final langLabel = lang == 'en' ? 'English' : 'العربية';

      return ListTile(
        leading: const Icon(Icons.language),
        title: const Text('Language'),
        subtitle: Text(langLabel),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => settingsController.updateLanguage(value),
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem(
              value: 'en',
              child: Text('English'),
            ),
            const PopupMenuItem(
              value: 'ar',
              child: Text('العربية'),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildThemeTile(BuildContext context) {
    return Obx(() {
      final theme = settingsController.settings.value?.theme ?? 'system';
      final themeLabel = theme == 'light'
          ? 'Light'
          : theme == 'dark'
              ? 'Dark'
              : 'System';

      return ListTile(
        leading: const Icon(Icons.palette_outlined),
        title: const Text('Theme'),
        subtitle: Text(themeLabel),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => settingsController.updateTheme(value),
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem(
              value: 'light',
              child: Text('Light'),
            ),
            const PopupMenuItem(
              value: 'dark',
              child: Text('Dark'),
            ),
            const PopupMenuItem(
              value: 'system',
              child: Text('System'),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildNotificationsSection(BuildContext context) {
    return Obx(() {
      final settings = settingsController.settings.value;
      if (settings == null) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifications',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  CheckboxListTile(
                    title: const Text('Push Notifications'),
                    subtitle: const Text('Receive order and delivery updates'),
                    value: settings.pushNotificationsEnabled,
                    onChanged: (value) => settingsController.updateNotifications(
                      pushEnabled: value,
                    ),
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: const Text('Email Notifications'),
                    subtitle: const Text('Receive email updates'),
                    value: settings.emailNotificationsEnabled,
                    onChanged: (value) => settingsController.updateNotifications(
                      emailEnabled: value,
                    ),
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: const Text('Order Updates'),
                    value: settings.orderNotifications,
                    onChanged: (value) => settingsController.updateNotifications(
                      orderNotifications: value,
                    ),
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: const Text('Payment Alerts'),
                    value: settings.paymentNotifications,
                    onChanged: (value) => settingsController.updateNotifications(
                      paymentNotifications: value,
                    ),
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: const Text('Promotional Offers'),
                    value: settings.promotionalNotifications,
                    onChanged: (value) => settingsController.updateNotifications(
                      promotionalNotifications: value,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAutoLoginTile(BuildContext context) {
    return Obx(() {
      final autoLogin = settingsController.settings.value?.autoLoginEnabled ?? true;

      return CheckboxListTile(
        title: const Text('Auto-Login'),
        subtitle: const Text('Stay logged in on this device'),
        value: autoLogin,
        onChanged: (value) => settingsController.toggleAutoLogin(value ?? false),
      );
    });
  }

  Widget _buildPrivacyTile(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.privacy_tip_outlined),
      title: const Text('Privacy Policy'),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => _launchUrl('https://bioevera.com/privacy-policy'),
    );
  }

  Widget _buildTermsTile(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.description_outlined),
      title: const Text('Terms of Service'),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => _launchUrl('https://bioevera.com/terms-and-conditions'),
    );
  }

  Widget _buildSupportSection(BuildContext context) {
    return Obx(() {
      final support = settingsController.supportInfo.value;
      if (support == null) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Support',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.call_outlined),
                    title: const Text('Call Support'),
                    subtitle: Text(support.phone),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _launchUrl('tel:${support.phone}'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Email Support'),
                    subtitle: Text(support.email),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _launchUrl('mailto:${support.email}'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.forum_outlined),
                    title: const Text('WhatsApp Support'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _launchUrl('https://wa.me/${support.whatsapp}'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAboutSection(BuildContext context) {
    return Obx(() {
      final appInfo = settingsController.appInfo.value;
      if (appInfo == null) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('App Version'),
                    subtitle: Text(appInfo.version),
                    trailing: appInfo.updateAvailable
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.withAlpha(25),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Update Available',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : null,
                  ),
                  if (appInfo.updateAvailable) ...[
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Update App'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _launchUrl(
                        appInfo.downloadUrl ??
                            'https://play.google.com/store/apps/details?id=com.bioevera.driver',
                      ),
                    ),
                  ],
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Check for Updates'),
                    onTap: () => settingsController.checkForUpdate(),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _launchUrl(String url) async {
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else {
        Get.showSnackbar(const GetSnackBar(
          message: 'Could not launch URL',
          backgroundColor: Colors.red,
        ));
      }
    } catch (e) {
      Get.showSnackbar(GetSnackBar(
        message: 'Error: ${e.toString()}',
        backgroundColor: Colors.red,
      ));
    }
  }

  void _handleLogout(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await authController.logout();
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
