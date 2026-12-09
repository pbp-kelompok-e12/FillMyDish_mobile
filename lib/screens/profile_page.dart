import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/profile_data.dart';
import '../services/auth_state.dart';
import '../theme/app_colors.dart';
import 'auth_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  ProfileData _profile = ProfileData.sample;

  Future<void> _editProfile() async {
    final updatedProfile = await Navigator.of(context).push<ProfileData>(
      MaterialPageRoute(
        builder: (context) => EditProfilePage(profile: _profile),
      ),
    );

    if (updatedProfile != null && mounted) {
      setState(() => _profile = updatedProfile);
    }
  }

  Future<void> _openConnection(ProfileConnection connection) async {
    final uri = Uri.tryParse(connection.url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      _showLinkError(connection.platform);
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) _showLinkError(connection.platform);
  }

  void _showLinkError(String platform) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Could not open $platform.')));
  }

  Future<void> _openLogin() async {
    await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const AuthPage()));
  }

  Future<void> _logout() async {
    await context.read<AuthState>().logout();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('You have been logged out.')));
    Navigator.of(context).pushReplacement(MaterialPageRoute(
         builder: (_) => AuthPage(),
       ));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 864),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        FilledButton(
                          key: const ValueKey('profile_edit'),
                          onPressed: _editProfile,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFFCA40),
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(
                              color: Color(0xFF806A00),
                              width: 2,
                            ),
                            minimumSize: const Size(120, 44),
                            shape: const StadiumBorder(),
                          ),
                          child: const Text(
                            'Edit',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Consumer<AuthState>(
                          builder: (context, auth, _) {
                            final isLoggedIn = auth.isLoggedIn;
                            return OutlinedButton.icon(
                              key: ValueKey(
                                isLoggedIn ? 'profile_logout' : 'profile_login',
                              ),
                              onPressed: isLoggedIn ? _logout : _openLogin,
                              icon: Icon(
                                isLoggedIn ? Icons.logout : Icons.login,
                              ),
                              label: Text(isLoggedIn ? 'Logout' : 'Login'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                                backgroundColor: Colors.white,
                                side: const BorderSide(
                                  color: Color(0xFF806A00),
                                  width: 2,
                                ),
                                minimumSize: const Size(120, 44),
                                shape: const StadiumBorder(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(isWide ? 36 : 22),
                    decoration: const BoxDecoration(
                      color: Color(0xFF788A84),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: isWide
                        ? ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 430),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _buildWideIdentity()),
                                const SizedBox(width: 32),
                                Expanded(child: _buildAboutAndConnections()),
                              ],
                            ),
                          )
                        : Column(
                            children: [
                              _buildAvatar(radius: 72),
                              const SizedBox(height: 24),
                              _buildNames(center: true),
                              const SizedBox(height: 24),
                              _buildAboutAndConnections(center: true),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWideIdentity() {
    return Column(
      children: [
        _buildAvatar(radius: 120),
        const SizedBox(height: 110),
        _buildNames(center: true),
      ],
    );
  }

  Widget _buildAvatar({required double radius}) {
    final imageBytes = _profile.profileImageBytes;
    final imageProvider = imageBytes == null ? null : MemoryImage(imageBytes);

    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFF5F7F8),
      backgroundImage: imageProvider,
      child: imageProvider == null
          ? Text(
              _initials(
                _profile.fullName.isEmpty
                    ? _profile.username
                    : _profile.fullName,
              ),
              style: TextStyle(
                color: const Color(0xFF788A84),
                fontSize: radius * 0.42,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    );
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    final words = parts.toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      return words.first
          .substring(0, words.first.length.clamp(1, 2))
          .toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  Widget _buildNames({required bool center}) {
    final fullName = _profile.fullName.isEmpty
        ? _profile.username
        : _profile.fullName;
    return SizedBox(
      width: 260,
      child: Column(
        children: [
          Text(
            '@${_profile.username}',
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            fullName,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutAndConnections({bool center = false}) {
    final bio = _profile.bio.isEmpty ? 'No bio yet' : _profile.bio;

    return Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          bio,
          textAlign: center ? TextAlign.center : TextAlign.start,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        if (_profile.connections.isEmpty)
          const Text(
            'No connections yet',
            style: TextStyle(color: Colors.white, fontStyle: FontStyle.italic),
          )
        else
          Wrap(
            alignment: center ? WrapAlignment.center : WrapAlignment.start,
            spacing: 12,
            runSpacing: 10,
            children: _profile.connections
                .map((connection) => _buildConnectionLink(connection))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildConnectionLink(ProfileConnection connection) {
    return Material(
      color: Colors.white.withValues(alpha: 0.08),
      shape: const StadiumBorder(side: BorderSide(color: Color(0x66F5F7F8))),
      child: InkWell(
        onTap: () => _openConnection(connection),
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          child: Text(
            connection.platform,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          ),
        ),
      ),
    );
  }
}
