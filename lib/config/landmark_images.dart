import 'package:flutter/painting.dart';

/// Bundled photographs take precedence over older cloud image URLs.
const landmarkImages = <String, String>{
  'sigiriya': 'assets/images/sigiriya.jpg',
  'jetavanaramaya': 'assets/images/jetavanaramaya.jpg',
  'sri_pada': 'assets/images/sripadaya.jpg',
  'parakrama_samudra': 'assets/images/parakrama_samudraya.jpg',
};

String? bundledLandmarkImage(String id, String name) {
  String normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  const aliases = <String, String>{
    'sigiriya': 'sigiriya',
    'sigiriyarockfortress': 'sigiriya',
    'jetavanaramaya': 'jetavanaramaya',
    'jethawanaramaya': 'jetavanaramaya',
    'jethavanaramaya': 'jetavanaramaya',
    'sripada': 'sri_pada',
    'sripadaya': 'sri_pada',
    'adamspeak': 'sri_pada',
    'adamspeaksripada': 'sri_pada',
    'parakramasamudra': 'parakrama_samudra',
    'parakramasamudraya': 'parakrama_samudra',
  };
  final key = aliases[normalize(id)] ?? aliases[normalize(name)];
  return landmarkImages[key];
}

ImageProvider heritageImageProvider(String source) =>
    source.startsWith('assets/') ? AssetImage(source) : NetworkImage(source);
