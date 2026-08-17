import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:education_group_chat/features/settings/providers/settings_provider.dart';
import 'package:education_group_chat/core/constants/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _pinController = TextEditingController();

  void _showSetPinDialog(SettingsProvider settingsProvider) {
    _pinController.text = settingsProvider.chatLockPin;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set 4-Digit PIN'),
          content: TextField(
            controller: _pinController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: const InputDecoration(
              hintText: 'Enter 4 digit PIN',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_pinController.text.length == 4) {
                  settingsProvider.setChatLockPin(_pinController.text);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN saved successfully!')),
                  );
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN must be exactly 4 digits')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryColor, foregroundColor: Colors.white),
              child: const Text('Save PIN'),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              title: const Text('In-App Alerts & Sounds', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Play sound and show alerts for new messages'),
              value: settingsProvider.notificationsEnabled,
              activeColor: AppColors.primaryColor,
              onChanged: (bool value) {
                settingsProvider.setNotificationsEnabled(value);
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Chat Lock', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Require PIN to enter the group chat'),
                  value: settingsProvider.isChatLockEnabled,
                  activeColor: AppColors.primaryColor,
                  onChanged: (bool value) {
                    if (value && settingsProvider.chatLockPin.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please set a PIN first!')),
                      );
                      _showSetPinDialog(settingsProvider);
                    } else {
                      settingsProvider.setChatLockEnabled(value);
                    }
                  },
                ),
                if (settingsProvider.isChatLockEnabled)
                  ListTile(
                    leading: const Icon(Icons.password, color: AppColors.primaryColor),
                    title: const Text('Change Lock PIN'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showSetPinDialog(settingsProvider),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Disappearing Messages', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Auto-delete your sent messages'),
                  value: settingsProvider.isAutoDeleteEnabled,
                  activeColor: AppColors.primaryColor,
                  onChanged: (bool value) {
                    settingsProvider.setAutoDeleteEnabled(value);
                  },
                ),
                if (settingsProvider.isAutoDeleteEnabled)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Delete after:', style: TextStyle(fontSize: 16)),
                        DropdownButton<int>(
                          value: settingsProvider.autoDeleteMinutes,
                          items: const [
                            DropdownMenuItem(value: 1, child: Text('1 Minute')),
                            DropdownMenuItem(value: 5, child: Text('5 Minutes')),
                            DropdownMenuItem(value: 10, child: Text('10 Minutes')),
                            DropdownMenuItem(value: 30, child: Text('30 Minutes')),
                            DropdownMenuItem(value: 60, child: Text('1 Hour')),
                            DropdownMenuItem(value: 1440, child: Text('24 Hours')),
                          ],
                          onChanged: (int? newValue) {
                            if (newValue != null) {
                              settingsProvider.setAutoDeleteMinutes(newValue);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
