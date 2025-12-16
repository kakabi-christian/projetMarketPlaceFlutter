// lib/screens/posts/create_post_screen.dart
// Utilisation de l'import conditionnel pour supporter dart:io (Mobile/Desktop) et dart:typed_data (Web)
import 'dart:io' if (dart.library.html) 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/user_model.dart';
import '../../services/post_service.dart';

// Alias pour clarifier l'utilisation de dart:io.File pour le mobile
import 'dart:io' as io;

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
  String _mediaType = 'IMAGE';
  bool _isLoading = false;

  // Getter pour obtenir le File (utilise l'alias io.File si non-Web)
  io.File? get _selectedFile =>
      !kIsWeb && _selectedXFile != null ? io.File(_selectedXFile!.path) : null;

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
        setState(() {
          _selectedXFile = image;
          _mediaType = 'IMAGE';
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sélection de l\'image: $e')),
      );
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
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sélection de la vidéo: $e')),
      );
    }
  }

  Future<void> _createPost() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedXFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une image ou une vidéo')),
      );
      return;
    }

    if (widget.artisanId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur: ID Artisan invalide.')),
      );
      return;
    }

    dynamic mediaToSend;

    if (kIsWeb) {
      // Pour le Web, envoyer les octets bruts (Uint8List)
      mediaToSend = await _selectedXFile!.readAsBytes();
    } else {
      // Pour le Mobile/Desktop, envoyer l'objet File
      final io.File mobileFile = io.File(_selectedXFile!.path);

      if (!(await mobileFile.exists())) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fichier média introuvable. Veuillez réessayer.')),
        );
        return;
      }
      mediaToSend = mobileFile;
    }

    setState(() => _isLoading = true);

    final post = await PostService.createPost(
      artisanId: widget.artisanId,
      titre: _titreController.text.trim(),
      description: _descriptionController.text.trim(),
      mediaFile: mediaToSend, // File (Mobile) ou Uint8List (Web)
      mediaType: _mediaType,
      filename: _selectedXFile!.name,
    );

    setState(() => _isLoading = false);

    if (post != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post créé avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de la création du post (vérifiez Artisan ID sur le serveur)'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Vérification de l'existence du fichier sur mobile pour l'aperçu et l'activation du bouton
    final bool mediaExistsOnMobile = !kIsWeb && _selectedFile != null ? _selectedFile!.existsSync() : false;

    // Le bouton est activé si un XFile est sélectionné ET (si c'est le web OU si le fichier mobile existe)
    final bool canPost = _selectedXFile != null && (kIsWeb || mediaExistsOnMobile);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un post'),
        backgroundColor: const Color(0xFF3B82F6),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titreController,
                decoration: InputDecoration(
                  labelText: 'Titre du post',
                  labelStyle: TextStyle(color: Colors.grey[700]),
                  prefixIcon: const Icon(Icons.title, color: Color(0xFF3B82F6)),
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le titre est requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Description',
                  labelStyle: TextStyle(color: Colors.grey[700]),
                  prefixIcon: const Icon(Icons.description, color: Color(0xFF3B82F6)),
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Sélectionnez un média',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text('Image'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _pickVideo,
                      icon: const Icon(Icons.videocam),
                      label: const Text('Vidéo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B5CF6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // --- Aperçu du média ---
              if (_selectedXFile != null) ...[
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      if (_mediaType == 'IMAGE')
                        Builder(
                          builder: (context) {
                            if (!kIsWeb && mediaExistsOnMobile) {
                              // MOBILE: Utiliser Image.file si le File existe
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _selectedFile!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                              );
                            } else if (kIsWeb) {
                              // WEB: Placeholder simple
                               return const Center(
                                child: Text(
                                  'Aperçu de l\'image (Web)',
                                  style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                                ),
                              );
                            }
                            // Mobile: Fichier image introuvable
                            return const Center(
                              child: Text(
                                'Image sélectionnée introuvable',
                                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                              ),
                            );
                          },
                        )
                      else // Cas de la VIDÉO
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.videocam, size: 50, color: Colors.grey),
                              const SizedBox(height: 8),
                              Text(
                                'Vidéo sélectionnée',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),

                      // Bouton pour supprimer le média
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          icon: const Icon(Icons.close),
                          color: Colors.white,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                          ),
                          onPressed: () {
                            setState(() {
                              _selectedXFile = null;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      _mediaType == 'IMAGE' ? Icons.image : Icons.videocam,
                      size: 16,
                      color: const Color(0xFF3B82F6),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _mediaType == 'IMAGE' ? 'Image sélectionnée' : 'Vidéo sélectionnée',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF3B82F6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 32),

              // Bouton de création
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading || !canPost ? null : _createPost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'Publier',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titreController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}