import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../main.dart';
import '../services/secure_storage_service.dart';
import '../services/backup_service.dart';
import '../services/database_service.dart';

import 'home_screen.dart';
import 'search_screen.dart';
import 'auto_lock_screen.dart';
import 'change_pin_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final LocalAuthentication auth = LocalAuthentication();

  bool biometric = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final savedBiometric =
    await SecureStorageService.getBiometric();

    if (!mounted) return;

    setState(() {
      biometric = savedBiometric;
    });
  }

  Future<void> changeBiometric(bool value) async {
    if (isLoading) return;

    if (value) {
      setState(() {
        isLoading = true;
      });

      try {
        final supported = await auth.isDeviceSupported();
        final available =
        await auth.getAvailableBiometrics();

        if (!supported || available.isEmpty) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Biometric authentication is not available.',
              ),
            ),
          );
          return;
        }

        final authenticated = await auth.authenticate(
          localizedReason:
          'Verify your identity to enable biometric lock',
        );

        if (!authenticated) return;

        await SecureStorageService.saveBiometric(true);

        if (!mounted) return;

        setState(() {
          biometric = true;
        });
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not enable biometric lock.',
            ),
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    } else {
      await SecureStorageService.saveBiometric(false);

      if (!mounted) return;

      setState(() {
        biometric = false;
      });
    }
  }

  void showInfo(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Show message.
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // BACKUP EXPORT DIALOG
  Future<void> showBackupDialog() async {
    final passwordController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        bool exporting = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Backup & Export'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Create an encrypted backup of your notes. '
                        'Remember your password for future restoration.',
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Backup Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: exporting
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: exporting
                      ? null
                      : () async {
                    final password =
                        passwordController.text;

                    if (password.length < 8) {
                      showMessage(
                        'Password must be at least 8 characters.',
                      );
                      return;
                    }

                    setDialogState(() {
                      exporting = true;
                    });

                    try {
                      await BackupService.exportBackup(
                        password,
                      );

                      if (!dialogContext.mounted) return;

                      Navigator.pop(dialogContext);
                      showMessage(
                        'Backup export completed.',
                      );
                    } catch (e) {
                      if (!dialogContext.mounted) return;

                      showMessage(
                        'Backup failed: $e',
                      );
                    } finally {
                      if (dialogContext.mounted) {
                        setDialogState(() {
                          exporting = false;
                        });
                      }
                    }
                  },
                  child: exporting
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Text('Create Backup'),
                ),
              ],
            );
          },
        );
      },
    );

    passwordController.dispose();
  }

  // RESTORE BACKUP DIALOG
  Future<void> showRestoreDialog() async {
    final passwordController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        bool restoring = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Restore Backup'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Select your Secure Vault backup file '
                        'and enter the password used when creating it.',
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Backup Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: restoring
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: restoring
                      ? null
                      : () async {
                    final password =
                        passwordController.text;

                    if (password.length < 8) {
                      showMessage(
                        'Enter your backup password.',
                      );
                      return;
                    }

                    setDialogState(() {
                      restoring = true;
                    });

                    try {
                      // Select and decrypt backup.
                      final notes =
                      await BackupService.importBackup(
                        password,
                      );

                      if (!dialogContext.mounted) return;

                      // Confirm before saving notes.
                      final confirmed =
                      await showDialog<bool>(
                        context: dialogContext,
                        builder: (confirmContext) {
                          return AlertDialog(
                            title: const Text(
                              'Confirm Restore',
                            ),
                            content: Text(
                              '${notes.length} notes found in backup. '
                                  'These will be added to your existing notes. '
                                  'Existing notes will not be deleted.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(
                                    confirmContext,
                                    false,
                                  );
                                },
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(
                                    confirmContext,
                                    true,
                                  );
                                },
                                child: const Text('Restore'),
                              ),
                            ],
                          );
                        },
                      );

                      if (confirmed != true) {
                        return;
                      }

                      // Save restored notes.
                      final restoredCount =
                      await DatabaseService.restoreNotes(
                        notes,
                      );

                      if (!dialogContext.mounted) return;

                      Navigator.pop(dialogContext);

                      showMessage(
                        '$restoredCount notes restored successfully.',
                      );
                    } catch (e) {
                      if (!dialogContext.mounted) return;

                      showMessage(
                        'Restore failed: $e',
                      );
                    } finally {
                      if (dialogContext.mounted) {
                        setDialogState(() {
                          restoring = false;
                        });
                      }
                    }
                  },
                  child: restoring
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Text('Select & Restore'),
                ),
              ],
            );
          },
        );
      },
    );

    passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Security',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ListTile(
            leading: const Icon(
              Icons.password,
              color: purple,
            ),
            title: const Text('Change PIN'),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                  const ChangePinScreen(),
                ),
              );
            },
          ),

          SwitchListTile(
            secondary: const Icon(
              Icons.fingerprint,
              color: purple,
            ),
            title: const Text('Biometric Lock'),
            subtitle: Text(
              biometric ? 'Enabled' : 'Disabled',
            ),
            value: biometric,
            activeThumbColor: purple,
            onChanged:
            isLoading ? null : changeBiometric,
          ),

          ListTile(
            leading: const Icon(
              Icons.lock_clock,
              color: purple,
            ),
            title: const Text('Auto-lock'),
            subtitle: const Text('Lock when inactive'),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                  const AutoLockScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          const Text(
            'Other',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ListTile(
            leading: const Icon(
              Icons.backup,
              color: purple,
            ),
            title: const Text('Backup & Export'),
            subtitle: const Text('Create encrypted backup'),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
            ),
            onTap: showBackupDialog,
          ),

          ListTile(
            leading: const Icon(
              Icons.restore,
              color: purple,
            ),
            title: const Text('Restore Backup'),
            subtitle: const Text('Import your saved notes'),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
            ),
            onTap: showRestoreDialog,
          ),

          ListTile(
            leading: const Icon(
              Icons.privacy_tip_outlined,
              color: purple,
            ),
            title: const Text('Privacy'),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
            ),
            onTap: () {
              showInfo(
                'Privacy',
                'Your notes are encrypted using AES-GCM. '
                    'Your encryption key is stored in secure device storage.',
              );
            },
          ),

          ListTile(
            leading: const Icon(
              Icons.info_outline,
              color: purple,
            ),
            title: const Text('About Secure Vault'),
            subtitle: const Text('Version 1.0.0'),
            onTap: () {
              showInfo(
                'Secure Vault',
                'An offline private notes application.',
              );
            },
          ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        selectedItemColor: purple,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              ),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchScreen(),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}