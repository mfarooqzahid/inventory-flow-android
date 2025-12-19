import 'package:flutter/material.dart';
import 'package:inventory_flow/core/utils/snakbar_family.dart';
import 'package:inventory_flow/core/widget/default_styled_container.dart';
import 'package:inventory_flow/core/widget/loading_indicator.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool _isGranted = false;
  bool _isPermanentlyDenied = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final status = await Permission.notification.status;
    setState(() {
      _isGranted = status.isGranted;
      _isPermanentlyDenied = status.isPermanentlyDenied;
      _loading = false;
    });
  }

  Future<void> _requestPermission() async {
    final status = await Permission.notification.request();
    setState(() {
      _isGranted = status.isGranted;
      _isPermanentlyDenied = status.isPermanentlyDenied;
    });
    if (_isPermanentlyDenied) {
      _openAppSettings();
    }
  }

  Future<void> _openAppSettings() async {
    await openAppSettings();
  }

  void _onSwitchChanged(bool value) async {
    if (_isPermanentlyDenied) {
      await _openAppSettings();
      return;
    }
    if (value) {
      await _requestPermission();
    } else {
      // Notification permissions can't be revoked programmatically, show info
      showInfoToast(
          message: 'To disable notifications, please use system settings.');
    }
    await _checkPermission();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Settings')),
      body: Padding(
        padding: const EdgeInsets.all(4),
        child: DefaultStyledContainer(
          child: _loading
              ? const Center(child: LoadingIndicator())
              : ListTile(
                  title: const Text('Allow Notifications'),
                  subtitle: _isPermanentlyDenied
                      ? const Text(
                          'Permission permanently denied. Tap to open settings.',
                          style: TextStyle(color: Colors.red),
                        )
                      : null,
                  trailing: Switch.adaptive(
                    value: _isGranted,
                    onChanged: _onSwitchChanged,
                  ),
                  onTap: () {
                    if (_isPermanentlyDenied) {
                      _openAppSettings();
                    } else {
                      _onSwitchChanged(!_isGranted);
                    }
                  },
                ),
        ),
      ),
    );
  }
}
