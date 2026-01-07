import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Download Settings
          _buildSectionHeader(context, 'Download'),
          ListTile(
            leading: const Icon(Icons.high_quality),
            title: const Text('Audio Quality'),
            subtitle: Text('${settings.audioQuality} kbps'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showQualityPicker(context, ref, settings.audioQuality),
          ),
          ListTile(
            leading: const Icon(Icons.folder),
            title: const Text('Download Location'),
            subtitle: Text(settings.downloadPath),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          SwitchListTile(
            secondary: const Icon(Icons.wifi),
            title: const Text('Download over Wi-Fi only'),
            value: settings.downloadOverWifiOnly,
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setDownloadOverWifiOnly(value);
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications),
            title: const Text('Show notifications'),
            value: settings.showNotifications,
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setShowNotifications(value);
            },
          ),
          const Divider(),

          // Subscription
          _buildSectionHeader(context, 'Subscription'),
          ListTile(
            leading: Icon(
              Icons.star,
              color: settings.isPro ? Colors.amber : Colors.grey,
            ),
            title: Text(settings.isPro ? 'YTM Pro Active' : 'Upgrade to Pro'),
            subtitle: Text(
              settings.isPro
                  ? 'You have unlimited access'
                  : 'Unlimited downloads, no ads',
            ),
            trailing: settings.isPro
                ? const Icon(Icons.check_circle, color: Colors.green)
                : const Icon(Icons.chevron_right),
            onTap: () => _showProDialog(context, ref, settings.isPro),
          ),
          const Divider(),

          // About
          _buildSectionHeader(context, 'About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Version'),
            subtitle: Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _launchUrl('https://example.com/privacy'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _launchUrl('https://example.com/terms'),
          ),
          const Divider(),

          // Debug
          _buildSectionHeader(context, 'Debug'),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Reset Settings'),
            onTap: () => _showResetDialog(context, ref),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  void _showQualityPicker(BuildContext context, WidgetRef ref, int currentQuality) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(
            title: Text('Select Audio Quality'),
          ),
          RadioListTile(
            value: 128,
            groupValue: currentQuality,
            title: const Text('128 kbps'),
            subtitle: const Text('Smaller file size'),
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setAudioQuality(value!);
              Navigator.pop(context);
            },
          ),
          RadioListTile(
            value: 256,
            groupValue: currentQuality,
            title: const Text('256 kbps'),
            subtitle: const Text('Good quality'),
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setAudioQuality(value!);
              Navigator.pop(context);
            },
          ),
          RadioListTile(
            value: 320,
            groupValue: currentQuality,
            title: const Text('320 kbps'),
            subtitle: const Text('Best quality'),
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setAudioQuality(value!);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showProDialog(BuildContext context, WidgetRef ref, bool isPro) {
    if (isPro) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.star, color: Colors.amber),
              SizedBox(width: 8),
              Text('YTM Pro'),
            ],
          ),
          content: const Text('You already have Pro access!'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.star, color: Colors.amber),
            SizedBox(width: 8),
            Text('YTM Pro'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Unlock all features:'),
            SizedBox(height: 12),
            FeatureItem(text: 'Unlimited downloads'),
            FeatureItem(text: 'No advertisements'),
            FeatureItem(text: 'Playlist downloads'),
            FeatureItem(text: 'Background downloads'),
            FeatureItem(text: 'Priority support'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Maybe later'),
          ),
          FilledButton(
            onPressed: () {
              // Simulate purchase for demo
              ref.read(settingsProvider.notifier).setPro(true);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pro activated!')),
              );
            },
            child: const Text('\$4.99/month'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings?'),
        content: const Text('This will reset all settings to their defaults.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(settingsProvider.notifier).resetSettings();
              Navigator.pop(context);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class FeatureItem extends StatelessWidget {
  final String text;

  const FeatureItem({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }
}
