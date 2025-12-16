// lib/screens/artisan/artisan_dashboard_screen.dart
import 'package:djangomobile/screens/artisan/ArtisanConversationsScreen.dart';
import 'package:flutter/material.dart';
import '../../models/user_model.dart';
// Importation de l'écran de création de post
import 'create_post_screen.dart'; 
// 🚨 NOUVELLE IMPORTATION POUR L'ÉCRAN DE MESSAGES

class ArtisanDashboardScreen extends StatefulWidget {
  final User user;

  const ArtisanDashboardScreen({Key? key, required this.user})
      : super(key: key);

  @override
  State<ArtisanDashboardScreen> createState() => _ArtisanDashboardScreenState();
}

class _ArtisanDashboardScreenState extends State<ArtisanDashboardScreen> {
  int _selectedIndex = 0;

  // --------------------------------------------------------
  // PALETTES DE COULEURS
  // --------------------------------------------------------

  static const Color primaryGreen = Color(
      0xFF10B981); // Vert principal (Emerald 500) - Succès, Principal
  static const Color darkGreen = Color(0xFF059669); // Vert foncé (Emerald 600)
  static const Color primaryBlue = Color(
      0xFF3B82F6); // Bleu principal (Blue 500) - Posts, Information
  static const Color primaryPurple = Color(
      0xFF8B5CF6); // Violet principal (Violet 500) - Messages, Vues
  static const Color primaryOrange = Color(
      0xFFF59E0B); // Orange principal (Amber 500) - KYC en attente, Avertissement
  static const Color dangerRed = Color(0xFFEF4444); // Rouge danger (Red 500) - Likes, Erreur
  static const Color textDark = Color(0xFF1F2937); // Texte foncé (Grey 800)
  static const Color backgroundLight = Color(0xFFF9FAFB); // Fond très clair
  
  // Couleur spécifique pour la navigation Messages (Violet)
  final Color messagesColor = primaryPurple; 

  // Liste des pages
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // Initialisation des pages
    _pages = [
      _buildHomePage(),
      _buildPostsPage(),
      _buildMessagesPage(), // <-- PAGE DE MESSAGES MISE À JOUR
      _buildKYCPage(),
      _buildProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Fonction de navigation vers l'écran de création de post
  void _navigateToCreatePostScreen() async {
    // Assumant que l'ID de l'artisan est dans widget.user.id
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreatePostScreen(
          user: widget.user,
          artisanId: widget
              .user
              .id, // ASSUMPTION: 'id' est disponible dans votre modèle User
        ),
      ),
    );

    // Recharger la page 'Posts' ou l'état si un post a été créé
    if (result == true) {
      // Optionnel: Mettre à jour les données de la page 'Posts' si nécessaire
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nouveau post créé avec succès !')),
      );
      // Optionnel: Passer à l'onglet Posts après la création
      // setState(() {
      // 	_selectedIndex = 1;
      // });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --------------------------------------------------------
      // APP BAR
      // --------------------------------------------------------
      appBar: AppBar(
        title: Text(
          _getAppBarTitle(),
          style: const TextStyle(
            color: Colors.white,
          ), // Texte en blanc pour un meilleur contraste
        ),
        backgroundColor: _getAppBarColor(),
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              color: Colors.white,
            ), // Icône en blanc
            tooltip: 'Déconnexion',
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
      // --------------------------------------------------------
      // BODY (Content)
      // --------------------------------------------------------
      body: IndexedStack(index: _selectedIndex, children: _pages),
      // --------------------------------------------------------
      // BOTTOM NAVIGATION BAR
      // --------------------------------------------------------
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: primaryGreen, // Utilisation de la couleur principale
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        elevation: 8,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                const Icon(Icons.photo_library_rounded),
                // Badge de notification (Exemple simple)
                if (_selectedIndex != 1 && false /* Simuler une notification */)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: dangerRed, // Badge de notification en Rouge
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 8,
                        minHeight: 8,
                      ),
                      child: const Text(''), // Laisser vide pour le point
                    ),
                  ),
              ],
            ),
            label: 'Posts',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.message_rounded),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              widget.user.isVerified == true
                  ? Icons.verified_user_rounded
                  : Icons.pending_rounded,
            ),
            label: 'KYC',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------
  // LOGIQUE DE L'APP BAR
  // --------------------------------------------------------

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Accueil Artisan';
      case 1:
        return 'Mes Posts';
      case 2:
        // Titre par défaut pour le page builder (l'écran enfant gère son propre AppBar si nécessaire)
        return 'Messages Clients'; 
      case 3:
        return 'Vérification KYC';
      case 4:
        return 'Mon Profil';
      default:
        return 'Dashboard Artisan';
    }
  }

  Color _getAppBarColor() {
    switch (_selectedIndex) {
      case 0:
        return primaryGreen; // Vert
      case 1:
        return primaryBlue; // Bleu
      case 2:
        return messagesColor; // Utilisation de la couleur Violet pour les messages
      case 3:
        return primaryOrange; // Orange
      case 4:
        return primaryGreen; // Vert
      default:
        return primaryGreen;
    }
  }

  // --------------------------------------------------------
  // PAGES DU DASHBOARD
  // --------------------------------------------------------

  // ==================== PAGE ACCUEIL ====================
  Widget _buildHomePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête de bienvenue
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [primaryGreen, darkGreen], // Dégradé de Vert
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: primaryGreen.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.white,
                          child: Text(
                            '${widget.user.prenom[0]}${widget.user.nom[0]}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: primaryGreen, // Couleur Vert
                            ),
                          ),
                        ),
                        if (widget.user.isVerified == true)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.verified,
                                color:
                                    primaryGreen, // Icône de vérification en Vert
                                size: 20,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Bienvenue',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.user.prenom} ${widget.user.nom}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                widget.user.isVerified == true
                                    ? Icons.verified_user
                                    : Icons.pending_outlined,
                                color: Colors.white70,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.user.isVerified == true
                                    ? 'Compte vérifié'
                                    : 'En attente de vérification',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (widget.user.isVerified != true) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryOrange.withOpacity(
                          0.2), // Utilisation de l'Orange pour l'alerte
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: primaryOrange, width: 1),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: primaryOrange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Complétez votre KYC pour débloquer toutes les fonctionnalités',
                            style: TextStyle(
                              color: primaryOrange,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Statistiques
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Posts',
                  value: '12',
                  icon: Icons.photo_library,
                  color: primaryBlue, // Couleur Bleu
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Vues',
                  value: '248',
                  icon: Icons.visibility,
                  color: primaryPurple, // Couleur Violet
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Likes',
                  value: '89',
                  icon: Icons.favorite,
                  color: dangerRed, // Couleur Rouge
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Actions rapides
          const Text(
            'Actions rapides',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          const SizedBox(height: 16),

          _buildQuickActionCard(
            icon: Icons.add_photo_alternate,
            title: 'Créer un post',
            subtitle: 'Partagez votre travail avec la communauté',
            color: primaryBlue, // Couleur Bleu
            onTap:
                _navigateToCreatePostScreen, // Utilisation de la fonction de navigation
          ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            icon: Icons.message,
            title: 'Voir les messages',
            subtitle: 'Consultez vos conversations clients',
            color: primaryPurple, // Couleur Violet
            onTap: () => _onItemTapped(2), // Navigation vers l'onglet Messages
          ),
        ],
      ),
    );
  }

  // ==================== PAGE POSTS ====================
  Widget _buildPostsPage() {
    // ... (Code existant pour la page Posts)
    return Container(
      color: backgroundLight, // Fond très clair
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_rounded,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Vos posts apparaîtront ici',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed:
                  _navigateToCreatePostScreen, // Utilisation de la fonction de navigation
              icon: const Icon(Icons.add),
              label: const Text('Créer un post'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white, // Texte en blanc
                backgroundColor: primaryBlue, // Bouton en Bleu
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== PAGE MESSAGES (MISE À JOUR) ====================
  Widget _buildMessagesPage() {
    // Utilise l'écran de conversations dédié
    return ArtisanConversationsScreen(currentUserId: widget.user.id);
  }

  // ==================== PAGE KYC ====================
  Widget _buildKYCPage() {
    final bool isVerified = widget.user.isVerified == true;
    final Color kycColor = isVerified ? primaryGreen : primaryOrange;

    return SingleChildScrollView(
      child: Container(
        color: backgroundLight,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte de statut KYC
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kycColor, // Couleur dynamique (Vert ou Orange)
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: kycColor.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    isVerified ? Icons.verified_user : Icons.pending_outlined,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isVerified
                              ? 'Compte vérifié ✓'
                              : 'Vérification en attente',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isVerified
                              ? 'Votre compte a été vérifié avec succès. Toutes les fonctionnalités sont débloquées.'
                              : 'Nous examinons vos documents. Cela peut prendre 24 à 48 heures.',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Bouton d'action si non vérifié
            if (!isVerified)
              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Logique pour naviguer vers l'écran de soumission de KYC
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Fonction Soumettre KYC en développement',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Soumettre mes documents'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white, // Texte en blanc
                    backgroundColor: primaryOrange, // Bouton en Orange
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ==================== PAGE PROFIL ====================
  Widget _buildProfilePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section de l'avatar et du nom
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: primaryGreen, // Couleur Vert
                  child: Text(
                    '${widget.user.prenom[0]}${widget.user.nom[0]}',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${widget.user.prenom} ${widget.user.nom}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.user.email,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Section des informations personnelles
          const Text(
            'Informations personnelles',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          const SizedBox(height: 16),
          _buildProfileInfoCard(
            Icons.person,
            'Nom complet',
            '${widget.user.prenom} ${widget.user.nom}',
          ),
          _buildProfileInfoCard(Icons.email, 'Email', widget.user.email),
          if (widget.user.telephone != null && widget.user.telephone!.isNotEmpty)
            _buildProfileInfoCard(
              Icons.phone,
              'Téléphone',
              widget.user.telephone!,
            ),
          _buildProfileInfoCard(
            Icons.badge,
            'Rôle',
            widget.user.role ?? 'ARTISAN',
          ),
          _buildProfileInfoCard(
            widget.user.isVerified == true ? Icons.check_circle : Icons.warning,
            'Statut KYC',
            widget.user.isVerified == true ? 'Vérifié' : 'Non vérifié',
            color: widget.user.isVerified == true
                ? primaryGreen
                : primaryOrange,
          ),
          const SizedBox(height: 32),

          // Action de déconnexion dans le profil
          Center(
            child: ElevatedButton.icon(
              onPressed: () => _showLogoutDialog(context),
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: dangerRed, // Bouton en Rouge
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------
  // WIDGETS UTILITAIRES (Pour réutilisation)
  // --------------------------------------------------------

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfoCard(
    IconData icon,
    String label,
    String value, {
    Color color = primaryGreen,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ), // Utilisation de la couleur passée ou du Vert par défaut
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Dialog de déconnexion
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.logout, color: dangerRed), // Icône en Rouge
            SizedBox(width: 12),
            Text('Déconnexion'),
          ],
        ),
        content: const Text(
          'Êtes-vous sûr de vouloir vous déconnecter de votre compte Artisan ?',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Fermer le dialog
              // Logique de déconnexion ici (ex: Navigator.pushReplacement pour revenir à l'écran de connexion)
              // Pour cet exemple, on simule la déconnexion en revenant à l'écran précédent
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: dangerRed, // Bouton en Rouge
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}