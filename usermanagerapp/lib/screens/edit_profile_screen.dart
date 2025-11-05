import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import '../models/user.dart';
import '../services/user_service.dart';
import 'dart:io';

class EditProfileScreen extends StatefulWidget {
  final User user;

  const EditProfileScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  XFile? _selectedImage;
  String? _imageFileName;
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.user.username);
    _emailController = TextEditingController(text: widget.user.email);
    _passwordController = TextEditingController();
    if (widget.user.image != null && !Uri.parse(widget.user.image!).isAbsolute) {
      _imageFileName = p.basename(widget.user.image!.replaceAll('\\', '/'));
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showCupertinoAlert(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _saveProfile() async {
    if (_usernameController.text.isEmpty || _emailController.text.isEmpty) {
      _showCupertinoAlert('Missing Information', 'Please fill all required fields.');
      return;
    }

    final updatedUser = User(
      id: widget.user.id,
      username: _usernameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    try {
      final resultUser =
          await _userService.updateUser(widget.user.id!, updatedUser, _selectedImage);
      Navigator.pop(context, resultUser);
      _showCupertinoAlert('Success', 'Profile updated successfully.');
    } catch (e) {
      _showCupertinoAlert('Error', 'Failed to update profile: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(
          'Edit Profile',
          style: TextStyle(color: Color(0xFF6A4C93), fontWeight: FontWeight.bold),
        ),
        backgroundColor: CupertinoColors.systemGrey6.withOpacity(0.3),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF1E4FA), Color(0xFFD9BDEB), Color(0xFFC7A4E0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                // Avatar + camera button
                GestureDetector(
                  onTap: () async {
                    final pickedFile =
                        await ImagePicker().pickImage(source: ImageSource.gallery);
                    if (pickedFile != null) {
                      setState(() {
                        _selectedImage = pickedFile;
                        _imageFileName = p.basename(pickedFile.name);
                      });
                    }
                  },
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF9B7EBD).withOpacity(0.3),
                              blurRadius: 12,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 65,
                          backgroundColor: Color(0xFFE6D6F5),
                          backgroundImage: _selectedImage != null
                              ? FileImage(File(_selectedImage!.path))
                              : (widget.user.image != null &&
                                      !Uri.parse(widget.user.image!).isAbsolute
                                  ? NetworkImage(
                                      'http://10.0.2.2:5000/${widget.user.image!.replaceAll('\\', '/')}',
                                    )
                                  : null) as ImageProvider?,
                          child: (_selectedImage == null &&
                                  (widget.user.image == null ||
                                      Uri.parse(widget.user.image!).isAbsolute))
                              ? Icon(
                                  CupertinoIcons.person_alt_circle,
                                  size: 80,
                                  color: Color(0xFFB38ED6),
                                )
                              : null,
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(bottom: 4, right: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF9B7EBD),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          CupertinoIcons.camera_fill,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                _buildInputField(
                  controller: _usernameController,
                  placeholder: 'Username',
                  icon: CupertinoIcons.person,
                ),
                const SizedBox(height: 16),

                _buildInputField(
                  controller: _emailController,
                  placeholder: 'Email',
                  icon: CupertinoIcons.mail,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),

                _buildInputField(
                  controller: _passwordController,
                  placeholder: 'New Password (optional)',
                  icon: CupertinoIcons.lock,
                  obscure: true,
                ),

                const SizedBox(height: 36),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white.withOpacity(0.6),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xFF6A4C93),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                      borderRadius: BorderRadius.circular(12),
                      color: Color(0xFF9B7EBD),
                      onPressed: _saveProfile,
                      child: Text(
                        'Save',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String placeholder,
    required IconData icon,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFB595D6).withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(color: Color(0xFFE0C3FC), width: 1.2),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Icon(icon, color: Color(0xFF6A4C93)),
          ),
          Expanded(
            child: CupertinoTextField(
              controller: controller,
              placeholder: placeholder,
              obscureText: obscure,
              keyboardType: keyboardType,
              padding: EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              decoration: BoxDecoration(color: Colors.transparent),
              style: TextStyle(color: Color(0xFF6A4C93)),
              placeholderStyle:
                  TextStyle(color: Color(0xFF6A4C93).withOpacity(0.4)),
            ),
          ),
        ],
      ),
    );
  }
}
