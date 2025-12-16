import 'package:flutter/material.dart';
// 1. IMPORTS NÉCESSAIRES AJOUTÉS
import '../services/artisan_service.dart';
import 'login_screen.dart';
import 'artisan_kyc_screen.dart'; // <-- Nouvelle destination
import '../models/artisan_model.dart'; // Assurez-vous d'avoir ce modèle pour récupérer l'ID

class ArtisanStep2Screen extends StatefulWidget {
  final int userId;

  const ArtisanStep2Screen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ArtisanStep2Screen> createState() => _ArtisanStep2ScreenState();
}

class _ArtisanStep2ScreenState extends State<ArtisanStep2Screen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    print('User ID reçu: ${widget.userId}');
  }

  void _completeProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // Préparer les données
        Map<String, dynamic> data = {
          'user': widget.userId,
          'description': _descriptionController.text.trim(),
          'adresse': _adresseController.text.trim(),
        };

        // Ajouter latitude/longitude si renseignées
        if (_latitudeController.text.isNotEmpty) {
          double? lat = double.tryParse(_latitudeController.text);
          if (lat != null) data['latitude'] = lat;
        }
        if (_longitudeController.text.isNotEmpty) {
          double? lon = double.tryParse(_longitudeController.text);
          if (lon != null) data['longitude'] = lon;
        }

        // Appel au service (il retourne un objet Artisan ou null)
        final Artisan? artisan = await ArtisanService.createArtisan(data);

        setState(() => _isLoading = false);

        // LOGIQUE DE REDIRECTION MISE À JOUR
        if (artisan != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Profil professionnel créé. Étape 3 : Documents KYC.'),
                ],
              ),
              backgroundColor:
                  Colors.blueAccent, // Couleur pour indiquer l'étape suivante
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              duration: const Duration(seconds: 3),
            ),
          );

          // REDIRECTION VERS L'ÉCRAN KYC AVEC L'ID DE L'ARTISAN
          await Future.delayed(const Duration(milliseconds: 500));
          if (mounted) {
            Navigator.pushReplacement(
              // pushReplacement pour ne pas revenir à l'étape 2
              context,
              MaterialPageRoute(
                builder: (context) => ArtisanKYCScreen(
                  artisanId: artisan.id, // <-- Passage de l'ID crucial
                ),
              ),
            );
          }
        } else {
          // GESTION ERREUR DE CRÉATION
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.error, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Erreur lors de la création du profil artisan.'),
                ],
              ),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Erreur: $e')),
              ],
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey[700], fontSize: 14),
      prefixIcon: Icon(icon, color: const Color(0xFFFF6B35), size: 22),
      filled: true,
      fillColor: Colors.grey[50],
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey[300]!, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFFF6B35), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: const Text(
          'Complétez votre profil',
          style: TextStyle(
            color: Color(0xFF1F2937),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Indicateur de progression (mis à jour pour l'étape 3 KYC)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildProgressDot(true, '1'),
                    _buildProgressLine(true),
                    _buildProgressDot(true, '2'),
                    _buildProgressLine(
                      true,
                    ), // <-- Ligne maintenant active vers l'étape 3
                    _buildProgressDot(
                      false,
                      '3',
                    ), // <-- L'étape 3 est la prochaine
                  ],
                ),
                const SizedBox(height: 30),

                // Header
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B35), Color(0xFFFF8E53)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6B35).withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.work_outline_rounded,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                const Center(
                  child: Text(
                    'Informations professionnelles',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Parlez-nous de votre activité',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ),
                const SizedBox(height: 40),

                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: _inputDecoration(
                    'Description de votre activité',
                    Icons.description_outlined,
                  ),
                  maxLines: 4,
                  validator: (value) =>
                      value!.isEmpty ? 'La description est requise' : null,
                ),
                const SizedBox(height: 16),

                // Adresse
                TextFormField(
                  controller: _adresseController,
                  decoration: _inputDecoration(
                    'Adresse professionnelle',
                    Icons.location_on_outlined,
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'L\'adresse est requise' : null,
                ),
                const SizedBox(height: 24),

                // Section coordonnées GPS (optionnel)
                Text(
                  'Coordonnées GPS (optionnel)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _latitudeController,
                        decoration: _inputDecoration(
                          'Latitude',
                          Icons.location_searching,
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _longitudeController,
                        decoration: _inputDecoration(
                          'Longitude',
                          Icons.location_searching,
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Bouton de validation
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _completeProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B35),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      disabledBackgroundColor: Colors.grey[300],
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
                            'Continuer vers le KYC (Étape 3)', // Texte mis à jour
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressDot(bool isActive, String step) {
    // Logique de progression mise à jour
    bool isCurrentStep = step == '2';
    bool isCompletedStep = step == '1';
    bool isNextStep = step == '3';

    Color dotColor;
    Color textColor;

    if (isCompletedStep) {
      dotColor = const Color(0xFFFF6B35);
      textColor = Colors.white;
    } else if (isCurrentStep) {
      // La couleur de l'étape 2 (courante) reste active/orange
      dotColor = const Color(0xFFFF6B35);
      textColor = Colors.white;
    } else if (isNextStep) {
      // La couleur de l'étape 3 (prochaine) peut être un bleu pour indiquer l'attente
      dotColor = Colors.blueAccent.withOpacity(0.8);
      textColor = Colors.white;
    } else {
      dotColor = Colors.grey[300]!;
      textColor = Colors.grey[600]!;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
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

  @override
  void dispose() {
    _descriptionController.dispose();
    _adresseController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }
}
