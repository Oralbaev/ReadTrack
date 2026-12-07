import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info;

  @override
  void initState() {
    super.initState();
    _info = PackageInfo.fromPlatform();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About ReadTrack')),
    body: FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              leading: const Icon(Icons.auto_stories),
              title: Text(info?.appName ?? 'ReadTrack'),
              subtitle: Text(
                info == null
                    ? (snapshot.hasError
                          ? 'Package information unavailable'
                          : 'Loading…')
                    : 'Version ${info.version} · Build ${info.buildNumber}',
              ),
            ),
            ListTile(
              title: const Text('Build mode'),
              subtitle: Text(
                kReleaseMode ? 'Release' : (kProfileMode ? 'Profile' : 'Debug'),
              ),
            ),
            ListTile(
              title: const Text('Environment'),
              subtitle: Text(Env.name),
            ),
            ListTile(
              title: const Text('Catalogue API'),
              subtitle: Text(Env.catalogueHost),
            ),
            ListTile(
              title: const Text('Collection API'),
              subtitle: Text(Env.collectionBase?.host ?? 'Unconfigured'),
            ),
            ListTile(
              title: const Text('Fake Mode'),
              subtitle: Text(Env.useFakes ? 'Enabled' : 'Disabled'),
            ),
            ListTile(
              title: const Text('Open source licences'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'ReadTrack',
                applicationVersion: info?.version,
              ),
            ),
          ],
        );
      },
    ),
  );
}
