import 'package:flutter/painting.dart';

/// Bundled photographs take precedence over older cloud image URLs.
const landmarkImages = <String, String>{
  'sigiriya': 'assets/images/sigiriya.jpg',
  'jetavanaramaya': 'assets/images/jetavanaramaya.jpg',
  'sri_pada': 'assets/images/sripadaya.jpg',
  'parakrama_samudra': 'assets/images/parakrama_samudraya.jpg',
  'dalada_maligawa': 'assets/images/daladamaligawa.jpg',
  'ruwanwelisaya': 'assets/images/ruwanweli_saya.jpg',
  'mihintale': 'assets/images/mihinthale.jpg',
  'gal_vihara': 'assets/images/galviharaya.jpg',
  'mahaweli_river': 'assets/images/mahaweliganga.jpg',
};

String? bundledLandmarkImage(String id, String name) =>
    landmarkImages[canonicalLandmarkId(id, name)];

String? canonicalLandmarkId(String id, String name) {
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
    'daladamaligawa': 'dalada_maligawa',
    'sridaladamaligawa': 'dalada_maligawa',
    'templeofthesacredtoothrelic': 'dalada_maligawa',
    'templeofthetooth': 'dalada_maligawa',
    'ruwanwelisaya': 'ruwanwelisaya',
    'ruwanwelimahaseya': 'ruwanwelisaya',
    'mihintale': 'mihintale',
    'mihinthale': 'mihintale',
    'galvihara': 'gal_vihara',
    'galviharaya': 'gal_vihara',
    'mahaweliriver': 'mahaweli_river',
    'mahaweliriverperadeniya': 'mahaweli_river',
    'mahaweliganga': 'mahaweli_river',
  };
  return aliases[normalize(id)] ?? aliases[normalize(name)];
}

ImageProvider heritageImageProvider(String source) =>
    source.startsWith('assets/') ? AssetImage(source) : NetworkImage(source);
