import 'package:flutter/material.dart';
import '../../models/artisan_model.dart';
import '../../services/artisan_service.dart';
import '../../services/conversation_service.dart';
import 'messages_screen.dart';

const int CURRENT_CLIENT_USER_ID = 5;

class ArtisanCard extends StatelessWidget {
  final Artisan artisan;
  final VoidCallback onTap;

  const ArtisanCard({
    Key? key,
    required this.artisan,
    required this.onTap,
  }) : super(key: key);

  // Fonction pour obtenir les initiales en toute sécurité
  String _getInitials() {
    String initials = '';
    
    if (artisan.prenom.isNotEmpty) {
      initials += artisan.prenom[0].toUpperCase();
    }
    
    if (artisan.nom.isNotEmpty) {
      initials += artisan.nom[0].toUpperCase();
    }
    
    return initials.isEmpty ? 'A' : initials;
  }

  // Fonction pour obtenir le nom complet
  String _getFullName() {
    if (artisan.prenom.isEmpty && artisan.nom.isEmpty) {
      return 'Artisan';
    }
    return '${artisan.prenom} ${artisan.nom}'.trim();
  }

  @override
  Widget build(BuildContext context) {
    final bool isVerified = artisan.isVerified ?? false;
    final Color primaryColor = isVerified ? Colors.blue.shade700 : Colors.orange.shade700;
    final Color secondaryColor = isVerified ? Colors.blue.shade100 : Colors.orange.shade100;
    final String statusText = isVerified ? 'Vérifié' : 'Non vérifié';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: secondaryColor, width: 2),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CircleAvatar(
                radius: 30,
                backgroundColor: primaryColor,
                child: Text(
                  _getInitials(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _getFullName(),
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
                      artisan.description ?? 'Pas de description',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 14, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            artisan.adresse ?? 'Adresse non renseignée',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    // Afficher le rating si disponible
                    if (artisan.rating != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star, size: 14, color: Colors.amber.shade600),
                          const SizedBox(width: 4),
                          Text(
                            artisan.rating!.toStringAsFixed(1),
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Chip(
                    avatar: Icon(
                      Icons.check_circle,
                      size: 18,
                      color: isVerified ? Colors.white : Colors.grey.shade800,
                    ),
                    label: Text(
                      statusText,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                    backgroundColor: primaryColor,
                    padding: EdgeInsets.zero,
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

class ArtisanListScreen extends StatefulWidget {
  final int currentUserId;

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

  // Fonction pour obtenir le nom complet de manière sécurisée
  String _getArtisanFullName(Artisan artisan) {
    if (artisan.prenom.isEmpty && artisan.nom.isEmpty) {
      return 'Artisan';
    }
    return '${artisan.prenom} ${artisan.nom}'.trim();
  }

  void _openConversation(Artisan artisan) async {
    final artisanUserId = artisan.userId;
    
    if (artisanUserId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur: ID de l\'artisan manquant.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ouverture de la discussion...')),
    );

    final convId = await ConversationService.createOrGetConversation(
      user1Id: widget.currentUserId,
      user2Id: artisanUserId,
    );

    if (convId != null && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MessagesScreen1(
            convId: convId,
            currentUserId: widget.currentUserId,
            interlocutorId: artisanUserId,
            interlocutorName: _getArtisanFullName(artisan),
          ),
        ),
      );
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir la conversation.')),
        );
      }
    }
  }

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

            return ListView.builder(
              padding: const EdgeInsets.only(top: 8),
              itemCount: artisans.length,
              itemBuilder: (context, index) {
                final artisan = artisans[index];
                return ArtisanCard(
                  artisan: artisan,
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