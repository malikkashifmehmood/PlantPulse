
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../app/app.dart';
import '../../app/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/plantpulse_scaffold.dart';
import '../auth/auth_screen.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.auth});

  final FirebaseAuth? auth;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _signingOut = false;
  bool _editingProfile = false;
  bool _plantCountLoaded = false;
  int? _plantCount;

  FirebaseAuth? get _auth {
    if (widget.auth != null) return widget.auth;
    if (Firebase.apps.isEmpty) return null;

    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_plantCountLoaded) return;
    _plantCountLoaded = true;

    final scope = _auth?.currentUser?.uid ?? 'guest';

    try {
      _plantCount = AppServicesScope.of(context).plants.loadPlants(scope).length;
    } catch (_) {
      _plantCount = 0;
    }
  }

  String _displayName(User? user, AppLocalizations l10n) {
    if (user == null || user.isAnonymous) return l10n.profileGuest;

    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;

    final email = user.email?.trim();
    if (email != null && email.isNotEmpty) return email.split('@').first;

    return l10n.profileUser;
  }

  String _displayEmail(User? user, AppLocalizations l10n) {
    if (user == null || user.isAnonymous) return l10n.profileGuestAccount;
    return user.email ?? l10n.profileEmailUnavailable;
  }

  Future<void> _editProfile() async {
    if (_editingProfile) return;

    final user = _auth?.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).profileAuthUnavailable),
        ),
      );
      return;
    }

    final updatedName = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _EditProfileDialog(
        initialName: user.displayName ?? '',
      ),
    );

    // Dismissing the dialog by tapping outside or pressing Back
    // cancels the edit without changing the Firebase profile.
    if (!mounted ||
        updatedName == null ||
        updatedName.trim().isEmpty) {
      return;
    }

    setState(() => _editingProfile = true);

    try {
      await user.updateDisplayName(updatedName.trim());
      await user.reload();

      if (!mounted) return;
      setState(() => _editingProfile = false);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;

      setState(() => _editingProfile = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? error.code)),
      );
    } catch (error) {
      debugPrint('PLANTPULSE_PROFILE: Profile update failed: $error');

      if (!mounted) return;

      setState(() => _editingProfile = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).profileAuthUnavailable,
          ),
        ),
      );
    }
  }

  Future<void> _signOut() async {
    if (_signingOut) return;

    final auth = _auth;
    final user = auth?.currentUser;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (auth == null || user == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.profileAuthUnavailable)),
      );
      return;
    }

    final services = AppServicesScope.of(context);
    final uid = user.uid;

    setState(() => _signingOut = true);

    try {
      if (widget.auth != null) {
        await auth.signOut();
        await services.security.session.endSession(uid: uid);
      } else {
        await services.security.signOut();
      }

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) => AuthScreen(auth: widget.auth),
        ),
        (route) => false,
      );
    } catch (error) {
      debugPrint('PLANTPULSE_PROFILE: Sign out failed: $error');

      if (!mounted) return;

      setState(() => _signingOut = false);

      messenger.showSnackBar(
        SnackBar(content: Text(l10n.profileSignOutFailed)),
      );
    }
  }

  void _openScreen(Widget screen) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = _auth?.currentUser;

    return PlantPulseScaffold(
      currentIndex: 4,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageHeader(
                    title: l10n.profileTitle,
                    subtitle: l10n.profileSubtitle,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: PlantPulseColors.line),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 31,
                          backgroundColor: PlantPulseColors.mint,
                          child: Icon(
                            Icons.person_rounded,
                            color: PlantPulseColors.green,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _displayName(user, l10n),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _displayEmail(user, l10n),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: PlantPulseColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Edit profile',
                          onPressed: _editingProfile ? null : _editProfile,
                          icon: _editingProfile
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.edit_outlined,
                                  color: PlantPulseColors.green,
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: PlantPulseColors.line),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: PlantPulseColors.mint,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.local_florist_outlined,
                            color: PlantPulseColors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.profilePlants,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if ((_plantCount ?? 0) > 0)
                          Text(
                            '$_plantCount',
                            style: const TextStyle(
                              color: PlantPulseColors.green,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _MenuCard(
                    icon: Icons.settings_outlined,
                    title: l10n.profileSettingsPrivacy,
                    onTap: () => _openScreen(const SettingsScreen()),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: _signingOut ? null : _signOut,
                    icon: _signingOut
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.logout_rounded),
                    label: Text(
                      _signingOut
                          ? l10n.profileSigningOut
                          : l10n.profileSignOut,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The dialog owns its controller so it remains alive until
/// the dialog widget is actually disposed.
class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = _controller.text.trim();

    if (value.isEmpty) return;

    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context).profileTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context).profileUser,
          prefixIcon: const Icon(Icons.person_outline_rounded),
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            MaterialLocalizations.of(context).cancelButtonLabel,
          ),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(
            MaterialLocalizations.of(context).saveButtonLabel,
          ),
        ),
      ],
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: PlantPulseColors.green),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
