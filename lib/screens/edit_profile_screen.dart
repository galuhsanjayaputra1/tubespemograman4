import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_dialog.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;
  
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _imagePicker = ImagePicker();
  
  late TextEditingController _nameController;
  late TextEditingController _npmController;
  late TextEditingController _universityController;
  
  XFile? _selectedImageFile;
  Uint8List? _selectedImageBytes;
  bool _isLoading = false;
  
  // Returns the currently selected image file (if any).
  XFile? get _selectedImage => _selectedImageFile;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _npmController = TextEditingController(text: widget.user.npm ?? '');
    _universityController = TextEditingController(text: widget.user.university ?? 'Universitas Indonesia');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _npmController.dispose();
    _universityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImageFile = pickedFile;
        _selectedImageBytes = bytes;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.updateProfile(
        name: _nameController.text.trim(),
        npm: _npmController.text.trim(),
        university: _universityController.text.trim(),
        photoPath: (!kIsWeb) ? _selectedImageFile?.path : null,
        photoBytes: _selectedImageBytes,
        photoFilename: _selectedImageFile?.name,
      );

      if (mounted) {
        setState(() => _isLoading = false);
        
        await CustomDialog.showSuccess(
          context: context,
          title: 'Berhasil!',
          message: 'Profil Anda berhasil diupdate',
          onPressed: () => Navigator.pop(context, true),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        
        await CustomDialog.showError(
          context: context,
          title: 'Update Gagal',
          message: e.toString().replaceAll('Exception: ', ''),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Photo Picker
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey[300],
                        image: _selectedImageBytes != null
                            ? DecorationImage(
                                image: MemoryImage(_selectedImageBytes!),
                                fit: BoxFit.cover,
                              )
                            : (widget.user.photo != null
                                ? DecorationImage(
                                    image: NetworkImage(widget.user.photo!),
                                    fit: BoxFit.cover,
                                  )
                                : null),
                      ),
                      child: _selectedImage == null && widget.user.photo == null
                          ? Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.grey[600],
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Tap untuk mengubah foto',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Name Field
              CustomTextField(
                label: 'Nama Lengkap',
                hint: 'Masukkan nama lengkap',
                controller: _nameController,
                prefixIcon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // NPM Field
              CustomTextField(
                label: 'NPM',
                hint: 'Masukkan NPM',
                controller: _npmController,
                prefixIcon: Icons.badge_outlined,
                keyboardType: TextInputType.number,
              ),
              
              const SizedBox(height: 16),
              
              // University Field
              CustomTextField(
                label: 'Universitas',
                hint: 'Masukkan nama universitas',
                controller: _universityController,
                prefixIcon: Icons.school_outlined,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Universitas tidak boleh kosong';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Username (Read-only)
              CustomTextField(
                label: 'Username',
                hint: widget.user.username,
                controller: TextEditingController(text: widget.user.username),
                prefixIcon: Icons.account_circle_outlined,
                enabled: false,
              ),
              
              const SizedBox(height: 16),
              
              // Category (Read-only)
              CustomTextField(
                label: 'Kategori',
                hint: widget.user.category,
                controller: TextEditingController(text: widget.user.category),
                prefixIcon: Icons.category_outlined,
                enabled: false,
              ),
              
              const SizedBox(height: 32),
              
              // Save Button
              CustomButton(
                text: 'Simpan Perubahan',
                onPressed: _saveProfile,
                isLoading: _isLoading,
                icon: Icons.save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
