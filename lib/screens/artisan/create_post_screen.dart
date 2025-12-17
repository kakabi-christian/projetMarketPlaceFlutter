import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/user_model.dart';
import '../../services/post_service.dart';

class CreatePostScreen extends StatefulWidget {
  final User user;
  final int artisanId;

  const CreatePostScreen({
    Key? key,
    required this.user,
    required this.artisanId,
  }) : super(key: key);

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  XFile? _selectedXFile;
  Uint8List? _webImage; // Pour stocker les octets de l'image sur le Web
  String _mediaType = 'IMAGE';
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        if (kIsWeb) {
          // Sur le web, on lit immédiatement les octets pour l'affichage
          final bytes = await image.readAsBytes();
          setState(() {
            _webImage = bytes;
            _selectedXFile = image;
            _mediaType = 'IMAGE';
          });
        } else {
          setState(() {
            _selectedXFile = image;
            _mediaType = 'IMAGE';
          });
        }
      }
    } catch (e) {
      _showSnackBar('Erreur lors de la sélection de l\'image: $e');
    }
  }

  Future<void> _pickVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 2),
      );

      if (video != null) {
        setState(() {
          _selectedXFile = video;
          _mediaType = 'VIDEO';
          _webImage = null; // Pas d'aperçu d'image pour une vidéo
        });
      }
    } catch (e) {
      _showSnackBar('Erreur lors de la sélection de la vidéo: $e');
    }
  }

  void _showSnackBar(String message, {Color color = Colors.red}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  Future<void> _createPost() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedXFile == null) {
      _showSnackBar('Veuillez sélectionner un média');
      return;
    }

    setState(() => _isLoading = true);

    try {
      dynamic mediaToSend;
      if (kIsWeb) {
        mediaToSend = await _selectedXFile!.readAsBytes();
      } else {
        mediaToSend = io.File(_selectedXFile!.path);
      }

      final post = await PostService.createPost(
        artisanId: widget.artisanId,
        titre: _titreController.text.trim(),
        description: _descriptionController.text.trim(),
        mediaFile: mediaToSend,
        mediaType: _mediaType,
        filename: _selectedXFile!.name,
      );

      if (post != null) {
        _showSnackBar('Post créé avec succès !', color: Colors.green);
        Navigator.pop(context, true);
      } else {
        throw Exception('Réponse serveur nulle');
      }
    } catch (e) {
      _showSnackBar('Erreur lors de la création: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un post'),
        backgroundColor: const Color(0xFF3B82F6),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(_titreController, 'Titre du post', Icons.title, true),
              const SizedBox(height: 16),
              _buildTextField(_descriptionController, 'Description', Icons.description, false, maxLines: 4),
              const SizedBox(height: 24),
              const Text('Sélectionnez un média', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildMediaButtons(),
              const SizedBox(height: 24),
              _buildPreviewSection(),
              const SizedBox(height: 32),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, bool required, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF3B82F6)),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: required ? (v) => v == null || v.isEmpty ? 'Champ requis' : null : null,
    );
  }

  Widget _buildMediaButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.image),
            label: const Text('Image'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _pickVideo,
            icon: const Icon(Icons.videocam),
            label: const Text('Vidéo'),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6), foregroundColor: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewSection() {
    if (_selectedXFile == null) return const SizedBox.shrink();

    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_mediaType == 'IMAGE')
            kIsWeb 
              ? Image.memory(_webImage!, fit: BoxFit.cover) // Aperçu Web
              : Image.file(io.File(_selectedXFile!.path), fit: BoxFit.cover) // Aperçu Mobile
          else
            const Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.videocam, size: 50, color: Colors.grey),
                Text('Vidéo prête pour l\'envoi'),
              ],
            )),
          Positioned(
            top: 8, right: 8,
            child: CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => setState(() => _selectedXFile = null),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _createPost,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF10B981),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: _isLoading 
          ? const CircularProgressIndicator(color: Colors.white) 
          : const Text('Publier', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}