import 'package:flutter/material.dart';
import '../../models/artisan_model.dart';
import '../../services/artisan_service.dart';
// 👈 NOUVEAUX IMPORTS NÉCESSAIRES
import '../../services/conversation_service.dart'; // Pour créer/récupérer la conversation
import 'messages_screen.dart'; // Pour naviguer vers l'écran de discussion

// --- SIMULATION : Vous devez remplacer ceci par l'ID réel de l'utilisateur connecté ---
const int CURRENT_CLIENT_USER_ID = 5; 
// -----------------------------------------------------------------------------------


// --- WIDGET INCHANGÉ : ArtisanCard pour un meilleur design ---
class ArtisanCard extends StatelessWidget {
  final Artisan artisan;
  final VoidCallback onTap;

  const ArtisanCard({
    Key? key,
    required this.artisan,
    required this.onTap,
  }) : super(key: key);
  
  // ... (votre code ArtisanCard est excellent et reste inchangé)
  @override
  Widget build(BuildContext context) {
    // Définition des couleurs basées sur le statut de vérification
    final bool isVerified = artisan.isVerified ?? false;
    final Color primaryColor = isVerified ? Colors.blue.shade700 : Colors.orange.shade700;
    final Color secondaryColor = isVerified ? Colors.blue.shade100 : Colors.orange.shade100;
    final IconData statusIcon = isVerified ? Icons.verified_user : Icons.person_search;
    final String statusText = isVerified ? 'Vérifié' : 'Non vérifié';

    return Card(
      elevation: 4, 
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: secondaryColor, width: 2), 
      ),
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      child: InkWell( 
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Icone principal de l'artisan
              CircleAvatar(
                radius: 30,
                backgroundColor: primaryColor,
                child: Icon(
                  statusIcon,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 15),
              // Détails au centre
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      artisan.description ?? 'Artisan non spécifié',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: Colors.grey.shade900,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      artisan.adresse ?? 'Adresse non renseignée',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Statut à droite
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Chip(
                    avatar: Icon(Icons.check_circle, size: 18, color: isVerified ? Colors.white : Colors.grey.shade800),
                    label: Text(statusText, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    backgroundColor: primaryColor,
                  ),
                  const SizedBox(height: 4),
                  Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// ----------------------------------------------------------------

class ArtisanListScreen extends StatefulWidget {
  // L'ID du client est indispensable ici pour créer la conversation
  final int currentUserId; // 👈 AJOUTÉ
  
  // Mettre à jour le constructeur pour accepter l'ID
  const ArtisanListScreen({Key? key, required this.currentUserId}) : super(key: key); 

  @override
  State<ArtisanListScreen> createState() => _ArtisanListScreenState();
}

class _ArtisanListScreenState extends State<ArtisanListScreen> {
  late Future<List<Artisan>> _futureArtisans;

  @override
  void initState() {
    super.initState();
    _futureArtisans = ArtisanService.getAllArtisans();
  }

  Future<void> _refreshArtisans() async {
    setState(() {
      _futureArtisans = ArtisanService.getAllArtisans();
    });
  }
  
  // 🚀 NOUVELLE MÉTHODE : Gère la création/récupération de la conversation et la navigation
  void _openConversation(Artisan artisan) async {
    // 1. Récupérer l'ID de l'artisan (User ID 2)
    final artisanUserId = artisan.userId; // Supposons que Artisan a un champ userId
    if (artisanUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur: ID de l\'artisan manquant.')),
      );
      return;
    }

    // Afficher un indicateur de chargement pendant l'appel API
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture de la discussion...')),
    );
    
    // 2. Appeler le service pour créer ou récupérer l'ID de la conversation
    final convId = await ConversationService.createOrGetConversation(
      user1Id: widget.currentUserId,
      user2Id: artisanUserId,
    );
    
    // 3. Naviguer vers l'écran de messages
    if (convId != null) {
      // Effacer l'indicateur de chargement
      ScaffoldMessenger.of(context).hideCurrentSnackBar(); 
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MessagesScreen(
            convId: convId,
            currentUserId: widget.currentUserId,
            interlocutorId: artisanUserId,
            // Utiliser la description de l'artisan comme nom d'interlocuteur dans l'AppBar
            interlocutorName: artisan.description, 
          ),
        ),
      );
    } else {
      // Échec de la création/récupération
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir la conversation.')),
      );
    }
  }
  // ------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Trouvez votre Artisan',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshArtisans,
        color: Colors.blue,
        child: FutureBuilder<List<Artisan>>(
          future: _futureArtisans,
          builder: (context, snapshot) {
            // ... (Gestion du chargement, erreur, données vides - INCHANGÉE) ...
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator(color: Colors.blue.shade700));
            }
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 60),
                    const SizedBox(height: 10),
                    const Text('Erreur lors du chargement des artisans', style: TextStyle(fontSize: 16)),
                    TextButton.icon(
                      onPressed: _refreshArtisans,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
                    ),
                  ],
                ),
              );
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.people_outline, color: Colors.grey, size: 60),
                    const SizedBox(height: 10),
                    const Text('Aucun artisan disponible pour le moment', style: TextStyle(fontSize: 16)),
                    TextButton.icon(
                      onPressed: _refreshArtisans,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Actualiser'),
                    ),
                  ],
                ),
              );
            }

            final artisans = snapshot.data!;

            // Affichage de la liste
            return ListView.builder(
              padding: const EdgeInsets.only(top: 8),
              itemCount: artisans.length,
              itemBuilder: (context, index) {
                final artisan = artisans[index];

                return ArtisanCard(
                  artisan: artisan,
                  // 🎯 ACTION CLÉ : Appel à la nouvelle fonction _openConversation
                  onTap: () => _openConversation(artisan), 
                );
              },
            );
          },
        ),
      ),
    );
  }
}