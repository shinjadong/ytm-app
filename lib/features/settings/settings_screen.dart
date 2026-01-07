import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            subtitle: const Text('320 kbps'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showQualityPicker(context),
          ),
          ListTile(
            leading: const Icon(Icons.folder),
            title: const Text('Download Location'),
            subtitle: const Text('/Music/YTM'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const Divider(),

          // Subscription
          _buildSectionHeader(context, 'Subscription'),
          ListTile(
            leading: const Icon(Icons.star, color: Colors.amber),
            title: const Text('Upgrade to Pro'),
            subtitle: const Text('Unlimited downloads, no ads'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showProDialog(context),
          ),
          const Divider(),

          // About
          _buildSectionHeader(context, 'About'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Version'),
            subtitle: const Text('1.0.0'),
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

  void _showQualityPicker(BuildContext context) {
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
            groupValue: 320,
            title: const Text('128 kbps'),
            subtitle: const Text('Smaller file size'),
            onChanged: (value) => Navigator.pop(context),
          ),
          RadioListTile(
            value: 256,
            groupValue: 320,
            title: const Text('256 kbps'),
            subtitle: const Text('Good quality'),
            onChanged: (value) => Navigator.pop(context),
          ),
          RadioListTile(
            value: 320,
            groupValue: 320,
            title: const Text('320 kbps'),
            subtitle: const Text('Best quality'),
            onChanged: (value) => Navigator.pop(context),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showProDialog(BuildContext context) {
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
              // TODO: Open payment
              Navigator.pop(context);
            },
            child: const Text('\$4.99/month'),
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
