// lib/utils/platform_media.dart

import 'dart:io';
import 'dart:typed_data';

// Définir un alias pour File ou Uint8List pour le type de média
class PlatformMedia {
  final File? file; // Pour Mobile/Desktop
  final Uint8List? bytes; // Pour Web
  final String path; // Le chemin original (utile pour le nom de fichier/type)

  PlatformMedia({this.file, this.bytes, required this.path});

  bool get isFile => file != null;
  bool get isBytes => bytes != null;
}