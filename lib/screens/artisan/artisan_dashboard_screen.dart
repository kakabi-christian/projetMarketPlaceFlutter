import 'package:djangomobile/screens/artisan/artisan_post_screen.dart';
import 'package:djangomobile/screens/client/post_feed_screen.dart';
import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import 'ArtisanConversationsScreen.dart';
import 'create_post_screen.dart';

class ArtisanDashboardScreen extends StatefulWidget {
  final User user;

  const ArtisanDashboardScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<ArtisanDashboardScreen> createState() => _ArtisanDashboardScreenState();
}

class _ArtisanDashboardScreenState extends State<ArtisanDashboardScreen> {
  int _selectedIndex = 0;

  // --------------------------------------------------------
  // PALETTES DE COULEURS
  // --------------------------------------------------------
  static const Color primaryGreen = Color(0xFF10B981);
  static const Color darkGreen = Color(0xFF059669);
  static const Color primaryBlue = Color(0xFF3B82F6);
  static const Color primaryPurple = Color(0xFF8B5CF6);
  static const Color primaryOrange = Color(0xFFF59E0B); // Couleur pour le Fil d'actu
  static const Color dangerRed = Color(0xFFEF4444);
  static const Color textDark = Color(0xFF1F2937);
  static const Color backgroundLight = Color(0xFFF9FAFB);

  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _refreshPages();
  }

  void _refreshPages() {
    _pages = [
      _buildHomePage(),
      const PostFeedScreen(), // <--- NOUVEL ONGLET : Fil d'actualité global
      ArtisanPostsScreen(
        user: widget.user,
        artisanId: widget.user.id,
      ),
      ArtisanConversationsScreen(currentUserId: widget.user.id),
      _buildProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _navigateToCreatePostScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreatePostScreen(
          user: widget.user,
          artisanId: widget.user.id,
        ),
      ),
    );

    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nouveau post créé avec succès !')),
      );
      setState(() {
        _refreshPages();
        _selectedIndex = 2; // On switch vers "Mes Réalisations" (index 2 maintenant)
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _getAppBarTitle(),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _getAppBarColor(),
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.explore_rounded), label: 'Fil Actu'), // Nouveau
          BottomNavigationBarItem(icon: Icon(Icons.photo_library_rounded), label: 'Mes Posts'),
          BottomNavigationBarItem(icon: Icon(Icons.message_rounded), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profil'),
        ],
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0: return 'Tableau de Bord';
      case 1: return '';
      case 2: return 'Mes Réalisations';
      case 3: return 'Messages Clients';
      case 4: return 'Mon Profil';
      default: return 'Artisan';
    }
  }

  Color _getAppBarColor() {
    switch (_selectedIndex) {
      case 0: return primaryGreen;
      case 1: return primaryGreen; // Orange pour le fil d'actu
      case 2: return primaryBlue;
      case 3: return primaryPurple;
      case 4: return primaryGreen;
      default: return primaryGreen;
    }
  }

  // ==================== PAGE ACCUEIL ====================
  Widget _buildHomePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [primaryGreen, darkGreen]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Text(widget.user.prenom[0], style: const TextStyle(color: primaryGreen, fontSize: 24, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Bonjour,", style: TextStyle(color: Colors.white.withOpacity(0.8))),
                    Text("${widget.user.prenom} ${widget.user.nom}", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text("Actions rapides", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textDark)),
          const SizedBox(height: 15),
          _buildQuickActionCard(
            icon: Icons.add_photo_alternate,
            title: 'Créer un post',
            subtitle: 'Partagez votre dernier travail',
            color: primaryBlue,
            onTap: _navigateToCreatePostScreen,
          ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            icon: Icons.explore,
            title: 'Explorer',
            subtitle: 'Voir les publications des autres',
            color: primaryOrange,
            onTap: () => _onItemTapped(1),
          ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            icon: Icons.message,
            title: 'Conversations',
            subtitle: 'Répondre à vos clients',
            color: primaryPurple,
            onTap: () => _onItemTapped(3),
          ),
        ],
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
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: primaryGreen,
                  child: Text(
                    '${widget.user.prenom[0]}${widget.user.nom[0]}',
                    style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                Text('${widget.user.prenom} ${widget.user.nom}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textDark)),
                const SizedBox(height: 4),
                Text(widget.user.email, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text('Informations personnelles', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textDark)),
          const SizedBox(height: 16),
          _buildProfileInfoCard(Icons.person, 'Nom complet', '${widget.user.prenom} ${widget.user.nom}'),
          _buildProfileInfoCard(Icons.email, 'Email', widget.user.email),
          if (widget.user.telephone != null && widget.user.telephone!.isNotEmpty)
            _buildProfileInfoCard(Icons.phone, 'Téléphone', widget.user.telephone!),
          _buildProfileInfoCard(Icons.badge, 'Rôle', widget.user.role ?? 'ARTISAN'),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton.icon(
              onPressed: () => _showLogoutDialog(context),
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: dangerRed,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------
  // WIDGETS UTILES
  // --------------------------------------------------------
  Widget _buildQuickActionCard({required IconData icon, required String title, required String subtitle, required Color color, required VoidCallback onTap}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  Widget _buildProfileInfoCard(IconData icon, String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: primaryGreen),
        title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark)),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Non')),
          TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('Oui', style: TextStyle(color: dangerRed))),
        ],
      ),
    );
  }
}