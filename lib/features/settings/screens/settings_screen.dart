import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/routes.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../library/models/library_entry.dart';
import '../providers/settings_notifier.dart';
import 'settings_value_dialog.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _picking = false;

  Future<void> _updatePhoto(ImageSource source) async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      if (!kIsWeb &&
          defaultTargetPlatform == TargetPlatform.android &&
          source == ImageSource.camera &&
          !await _cameraAllowed()) {
        return;
      }
      if (!mounted) return;
      final settings = context.read<SettingsNotifier>();
      final photo = await ImagePicker().pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (photo != null && mounted) {
        await settings.setPhoto(await photo.readAsBytes());
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not select a profile photo.')),
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<bool> _cameraAllowed() async {
    final status = await Permission.camera.request();
    if (status.isGranted) return true;
    if (!mounted) return false;
    if (status.isPermanentlyDenied) {
      final open = await showDialog<bool>(
        context: context,
        useRootNavigator: false,
        builder: (context) => AlertDialog(
          title: const Text('Camera permission'),
          content: const Text(
            'Enable camera access for ReadTrack in your device settings to take a photo.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
      if (open == true && !await openAppSettings() && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open device settings.')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status.isRestricted
                ? 'Camera access is restricted on this device.'
                : 'Camera access was denied. You can choose a photo instead.',
          ),
        ),
      );
    }
    return false;
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) {
      await context.read<AuthNotifier>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<SettingsNotifier>();
    final auth = context.watch<AuthNotifier>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _profileCard(notifier, auth.session?.email ?? ''),
        ..._preferences(notifier),
        if (notifier.error case final error?) ListTile(title: Text(error)),
        if (auth.error case final error?) ListTile(title: Text(error)),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About ReadTrack'),
          onTap: () => Navigator.pushNamed(context, Routes.about),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sign out'),
          onTap: auth.busy ? null : _signOut,
        ),
      ],
    );
  }

  Widget _profileCard(SettingsNotifier notifier, String email) {
    final photo = notifier.photo;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 38,
              foregroundImage: photo == null ? null : MemoryImage(photo),
              child: const Icon(Icons.person_outline, size: 36),
            ),
            const SizedBox(height: 10),
            Text(
              notifier.settings.displayName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(email),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                TextButton(
                  onPressed: _picking || notifier.busy
                      ? null
                      : () => _updatePhoto(ImageSource.gallery),
                  child: const Text('Choose photo'),
                ),
                if (!kIsWeb)
                  TextButton(
                    onPressed: _picking || notifier.busy
                        ? null
                        : () => _updatePhoto(ImageSource.camera),
                    child: const Text('Take photo'),
                  ),
                if (photo != null)
                  TextButton(
                    onPressed: notifier.busy
                        ? null
                        : () => notifier.setPhoto(null),
                    child: const Text('Remove photo'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _preferences(SettingsNotifier notifier) => [
    ListTile(
      leading: const Icon(Icons.badge_outlined),
      title: const Text('Display name'),
      subtitle: Text(notifier.settings.displayName),
      enabled: !notifier.busy,
      onTap: () async {
        final name = await showSettingsValueDialog(
          context,
          title: 'Display name',
          value: notifier.settings.displayName,
        );
        if (mounted && name != null) await notifier.setName(name);
      },
    ),
    ListTile(
      leading: const Icon(Icons.palette_outlined),
      title: const Text('Appearance'),
      subtitle: Text(notifier.settings.theme.name),
      trailing: PopupMenuButton<ThemeMode>(
        tooltip: 'Change appearance',
        enabled: !notifier.busy,
        onSelected: notifier.setTheme,
        itemBuilder: (_) => [
          for (final mode in ThemeMode.values)
            PopupMenuItem(
              value: mode,
              child: Text(switch (mode) {
                ThemeMode.system => 'System',
                ThemeMode.light => 'Light',
                ThemeMode.dark => 'Dark',
              }),
            ),
        ],
      ),
    ),
    ListTile(
      leading: const Icon(Icons.flag_outlined),
      title: const Text('Annual reading goal'),
      subtitle: Text('${notifier.settings.annualGoal} books'),
      onTap: notifier.busy ? null : () => editReadingGoal(context, notifier),
    ),
    ListTile(
      leading: const Icon(Icons.filter_list),
      title: const Text('Default library filter'),
      subtitle: Text(notifier.settings.defaultFilter?.label ?? 'All'),
      trailing: PopupMenuButton<String>(
        tooltip: 'Change default filter',
        enabled: !notifier.busy,
        onSelected: (value) => notifier.setFilter(
          ReadingStatus.values
              .where((status) => status.name == value)
              .firstOrNull,
        ),
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'all', child: Text('All')),
          for (final status in ReadingStatus.values)
            PopupMenuItem(value: status.name, child: Text(status.label)),
        ],
      ),
    ),
  ];
}
