import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/profile_data.dart';
import '../theme/app_colors.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.profile});

  final ProfileData profile;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _emailController;
  late final TextEditingController _bioController;
  late final TextEditingController _dateOfBirthController;
  late final List<_ConnectionControllers> _connections;
  final List<_ConnectionControllers> _removedConnections = [];
  late DateTime? _dateOfBirth;
  late Uint8List? _profileImageBytes;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _fullNameController = TextEditingController(text: profile.fullName);
    _usernameController = TextEditingController(text: profile.username);
    _emailController = TextEditingController(text: profile.email);
    _bioController = TextEditingController(text: profile.bio);
    _dateOfBirth = profile.dateOfBirth;
    _dateOfBirthController = TextEditingController(
      text: _formatDate(_dateOfBirth),
    );
    _profileImageBytes = profile.profileImageBytes;
    _connections = profile.connections
        .map(
          (connection) => _ConnectionControllers(
            platform: connection.platform,
            url: connection.url,
          ),
        )
        .toList();
    if (_connections.isEmpty) {
      _connections.add(_ConnectionControllers());
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    _dateOfBirthController.dispose();
    for (final connection in _connections) {
      connection.dispose();
    }
    for (final connection in _removedConnections) {
      connection.dispose();
    }
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _pickProfileImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() => _profileImageBytes = bytes);
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message ?? 'Could not open the photo picker.'),
        ),
      );
    }
  }

  Future<void> _pickDateOfBirth() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(today.year - 18),
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (date == null || !mounted) return;
    setState(() {
      _dateOfBirth = date;
      _dateOfBirthController.text = _formatDate(date);
    });
  }

  void _addConnection() {
    setState(() => _connections.add(_ConnectionControllers()));
  }

  void _removeConnection(_ConnectionControllers connection) {
    setState(() {
      _connections.remove(connection);
      _removedConnections.add(connection);
    });
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    final profile = ProfileData(
      username: _usernameController.text.trim(),
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      dateOfBirth: _dateOfBirth,
      bio: _bioController.text.trim(),
      profileImageBytes: _profileImageBytes,
      profileImageUrl: widget.profile.profileImageUrl,
      connections: _connections
          .where(
            (connection) =>
                connection.platformController.text.trim().isNotEmpty &&
                connection.urlController.text.trim().isNotEmpty,
          )
          .map(
            (connection) => ProfileConnection(
              platform: connection.platformController.text.trim(),
              url: connection.urlController.text.trim(),
            ),
          )
          .toList(),
    );

    Navigator.of(context).pop(profile);
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validateConnectionPlatform(_ConnectionControllers connection) {
    final platform = connection.platformController.text.trim();
    final url = connection.urlController.text.trim();
    if (platform.isEmpty && url.isNotEmpty) return 'Enter a platform.';
    return null;
  }

  String? _validateConnectionUrl(_ConnectionControllers connection) {
    final platform = connection.platformController.text.trim();
    final url = connection.urlController.text.trim();
    if (url.isEmpty && platform.isNotEmpty) return 'Enter a URL.';
    if (url.isEmpty) return null;

    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return 'Enter a valid URL.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: AppColors.primary2,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/bg.png'),
              scale: 4.0,
              fit: BoxFit.none,
              repeat: ImageRepeat.repeat,
              alignment: Alignment.topLeft,
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Form(
                  key: _formKey,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xEBFFCA40),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x26000000),
                          blurRadius: 24,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Edit Profile',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppColors.primary1,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 20),
                        _buildImagePicker(),
                        const SizedBox(height: 20),
                        _buildField(
                          label: 'Full Name',
                          hint: 'Change Your Full Name',
                          controller: _fullNameController,
                          key: const ValueKey('full_name'),
                        ),
                        _buildField(
                          label: 'Username',
                          hint: 'Change Your Username',
                          controller: _usernameController,
                          key: const ValueKey('username'),
                        ),
                        _buildField(
                          label: 'Email',
                          hint: 'Change Your Email',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: _validateEmail,
                          key: const ValueKey('email'),
                        ),
                        _buildDateOfBirthField(),
                        _buildField(
                          label: 'Bio',
                          hint: 'Change Your Bio',
                          controller: _bioController,
                          minLines: 3,
                          maxLines: 5,
                          key: const ValueKey('bio'),
                        ),
                        _buildConnections(),
                        const SizedBox(height: 20),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary1,
                                side: const BorderSide(
                                  color: AppColors.primary1,
                                  width: 1.5,
                                ),
                              ),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: _saveProfile,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary1,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Update Profile'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    final imageBytes = _profileImageBytes;
    final imageUrl = widget.profile.profileImageUrl;
    final ImageProvider<Object>? imageProvider = imageBytes != null
        ? MemoryImage(imageBytes)
        : imageUrl != null
        ? NetworkImage(imageUrl)
        : null;
    final name = _fullNameController.text.trim().isEmpty
        ? _usernameController.text.trim()
        : _fullNameController.text.trim();
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Profile Picture'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.32),
            border: Border.all(
              color: AppColors.primary1.withValues(alpha: 0.18),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: const Color(0xFFF5F7F8),
                backgroundImage: imageProvider,
                child: imageProvider == null
                    ? Text(
                        initials.isEmpty ? '?' : initials,
                        style: const TextStyle(
                          color: AppColors.primary2,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickProfileImage,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Choose a photo'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary1,
                        side: const BorderSide(color: AppColors.primary1),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Choose a new photo to update your profile picture.',
                      style: TextStyle(color: AppColors.primary1, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget _buildDateOfBirthField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Date of Birth'),
        TextFormField(
          controller: _dateOfBirthController,
          readOnly: true,
          onTap: _pickDateOfBirth,
          decoration: _inputDecoration(hint: 'Select your date of birth')
              .copyWith(suffixIcon: const Icon(Icons.calendar_today_outlined)),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildConnections() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Connections'),
        const SizedBox(height: 4),
        ..._connections.map(_buildConnectionRow),
        OutlinedButton.icon(
          onPressed: _addConnection,
          icon: const Icon(Icons.add_circle, size: 20),
          label: const Align(
            alignment: Alignment.centerLeft,
            child: Text('Add Connection'),
          ),
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            foregroundColor: AppColors.primary1,
            backgroundColor: const Color(0xFFF5F7F8),
            side: const BorderSide(color: AppColors.primary1, width: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionRow(_ConnectionControllers connection) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final platformField = _connectionField(
            connection.platformController,
            hint: 'Platform (e.g. Instagram)',
            validator: (_) => _validateConnectionPlatform(connection),
          );
          final urlField = _connectionField(
            connection.urlController,
            hint: 'https://instagram.com/...',
            keyboardType: TextInputType.url,
            validator: (_) => _validateConnectionUrl(connection),
          );
          final removeButton = IconButton(
            onPressed: () => _removeConnection(connection),
            tooltip: 'Remove connection',
            color: AppColors.primary1,
            icon: const Icon(Icons.cancel_outlined),
          );

          if (constraints.maxWidth < 500) {
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(child: platformField),
                    removeButton,
                  ],
                ),
                const SizedBox(height: 8),
                urlField,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: platformField),
              const SizedBox(width: 8),
              Expanded(flex: 2, child: urlField),
              removeButton,
            ],
          );
        },
      ),
    );
  }

  Widget _connectionField(
    TextEditingController controller, {
    required String hint,
    TextInputType? keyboardType,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14),
      decoration: _inputDecoration(hint: hint),
      validator: validator,
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required Key key,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int minLines = 1,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        TextFormField(
          key: key,
          controller: controller,
          keyboardType: keyboardType,
          minLines: minLines,
          maxLines: maxLines,
          decoration: _inputDecoration(hint: hint),
          validator: validator,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.primary1,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF5F7F8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: AppColors.primary1.withValues(alpha: 0.3),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: AppColors.primary1.withValues(alpha: 0.3),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primary1, width: 1.5),
      ),
      errorMaxLines: 2,
    );
  }
}

class _ConnectionControllers {
  _ConnectionControllers({String platform = '', String url = ''})
    : platformController = TextEditingController(text: platform),
      urlController = TextEditingController(text: url);

  final TextEditingController platformController;
  final TextEditingController urlController;

  void dispose() {
    platformController.dispose();
    urlController.dispose();
  }
}
