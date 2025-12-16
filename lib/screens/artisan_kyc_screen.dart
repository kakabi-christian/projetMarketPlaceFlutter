import 'dart:typed_data'; // Nécessaire pour les bytes de l'image
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Nécessaire pour kIsWeb
import 'package:image_picker/image_picker.dart';

// Import de File et path (io) pour Mobile/Desktop uniquement
import 'dart:io' as io; 

// Imports des fichiers nécessaires :
import '../services/artisan_service.dart'; 
import '../models/artisan_kyc.dart';
import 'login_screen.dart'; // Écran de connexion, destination finale du flux d'inscription

class ArtisanKYCScreen extends StatefulWidget {
  final int artisanId;

  const ArtisanKYCScreen({super.key, required this.artisanId});

  @override
  State<ArtisanKYCScreen> createState() => _ArtisanKYCScreenState();
}

class _ArtisanKYCScreenState extends State<ArtisanKYCScreen> {
  // Chemins locaux des fichiers sélectionnés (Mobile/Upload)
  // On utilise le File de 'dart:io' qui est renommé en io.File
  io.File? _profilePhoto; 
  io.File? _cniPhoto;
  
  // Bytes des fichiers (pour l'affichage sur le Web)
  Uint8List? _profilePhotoWebBytes; 
  Uint8List? _cniPhotoWebBytes; 
  
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  // --- Fonctions de sélection d'image ---

  Future<void> _pickImage(ImageSource source, bool isProfile) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      if (kIsWeb) {
        // Logique spécifique pour le Web : lire les bytes pour l'affichage
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          if (isProfile) {
            _profilePhotoWebBytes = bytes;
          } else {
            _cniPhotoWebBytes = bytes;
          }
          // Sur le Web, on stocke le chemin XFile dans l'objet io.File pour l'upload
          // L'objet io.File n'est jamais utilisé pour l'affichage sur Web
          _updateFileForUpload(pickedFile, isProfile);
        });
      } else {
        // Logique pour Mobile : stocker l'objet io.File (chemin local) pour l'affichage et l'upload
        setState(() {
          _updateFileForUpload(pickedFile, isProfile);
        });
      }
    }
  }

  // Fonction utilitaire pour éviter la répétition dans setState
  void _updateFileForUpload(XFile pickedFile, bool isProfile) {
    // Crée l'objet io.File uniquement pour stocker le chemin pour la soumission
    if (isProfile) {
      _profilePhoto = io.File(pickedFile.path); 
    } else {
      _cniPhoto = io.File(pickedFile.path);
    }
  }

  void _showPicker(BuildContext context, bool isProfile) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galerie'),
                onTap: () {
                  _pickImage(ImageSource.gallery, isProfile);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Caméra'),
                onTap: () {
                  _pickImage(ImageSource.camera, isProfile);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Fonction de soumission ---

  Future<void> _submitKYC() async {
    // La vérification se fait sur l'objet File de 'dart:io' (renommé en io.File)
    if (_profilePhoto == null || _cniPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner la photo de profil et la CNI.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Appel du service pour l'upload Multipart - utilise le path du io.File
    final ArtisanKYC? result = await ArtisanService.submitArtisanKYC(
      artisanId: widget.artisanId,
      photoProfilPath: _profilePhoto!.path,
      cniPath: _cniPhoto!.path,
    );

    setState(() {
      _isLoading = false;
    });

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('KYC soumis avec succès. Vous pouvez maintenant vous connecter.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
      
      // Redirection finale vers la page de connexion
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
          (route) => false,
        );
      }
      
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Échec de la soumission KYC. Veuillez vérifier votre connexion et réessayer.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // --- Widget de construction (UI) ---

  Widget _buildImageSelector({
    required String title,
    required io.File? imageFile, // Changement du type vers io.File
    required Uint8List? imageWebBytes, 
    required Function() onTap,
  }) {
    // Vérifie si une image est sélectionnée (fichier mobile OU bytes web)
    final bool isImageSelected = imageFile != null || imageWebBytes != null;
    
    // Le widget d'affichage de l'image (Image.file ou Image.memory)
    Widget? imageWidget;

    if (isImageSelected) {
      if (kIsWeb && imageWebBytes != null) {
        // UTILISATION POUR LE WEB : Image.memory à partir des bytes
        imageWidget = Image.memory(
          imageWebBytes,
          fit: BoxFit.cover,
        );
      } else if (imageFile != null) {
        // UTILISATION POUR LE MOBILE : Image.file à partir du chemin
        imageWidget = Image.file(
          imageFile,
          fit: BoxFit.cover,
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isImageSelected ? Colors.green : const Color(0xFFFF6B35),
                width: 2,
              ),
            ),
            child: isImageSelected
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: imageWidget!, 
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cloud_upload,
                        size: 40,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "Appuyez pour sélectionner l'image",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Vérification des Documents (KYC)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 10),

            // Indicateur de progression (Étape 3 active)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildProgressDot(true, '1'),
                _buildProgressLine(true),
                _buildProgressDot(true, '2'),
                _buildProgressLine(true),
                _buildProgressDot(true, '3'), // <-- Étape 3 (actuelle)
              ],
            ),
            const SizedBox(height: 30),

            const Text(
              "Dernière étape : Validez votre identité",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Sélecteur de Photo de Profil
            _buildImageSelector(
              title: "1. Photo de Profil (Selfie ou Portrait)",
              imageFile: _profilePhoto,
              imageWebBytes: _profilePhotoWebBytes,
              onTap: () => _showPicker(context, true), 
            ),

            // Sélecteur de CNI
            _buildImageSelector(
              title: "2. Photo Recto de la CNI / Pièce d'Identité",
              imageFile: _cniPhoto,
              imageWebBytes: _cniPhotoWebBytes,
              onTap: () => _showPicker(context, false), 
            ),

            const SizedBox(height: 10),

            // Bouton de Soumission
            ElevatedButton(
              onPressed: _isLoading ? null : _submitKYC,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: const Color(0xFFFF6B35),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Soumettre et Terminer l\'Inscription',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
            ),
            
            const SizedBox(height: 30),
            
            // Note d'information
            const Text(
              'Après soumission, vos documents seront vérifiés. Vous devrez vous connecter pour accéder à votre tableau de bord.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildProgressDot(bool isActive, String step) {
    Color dotColor = isActive ? const Color(0xFFFF6B35) : Colors.grey[300]!;
    Color textColor = isActive ? Colors.white : Colors.grey[600]!;
    
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: dotColor,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          step,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildProgressLine(bool isActive) {
    return Container(
      width: 40,
      height: 2,
      color: isActive ? const Color(0xFFFF6B35) : Colors.grey[300],
    );
  }
}