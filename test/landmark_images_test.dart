import 'package:flutter_test/flutter_test.dart';
import 'package:lankanquest/models/location_model.dart';

void main() {
  test('cloud records with unrelated IDs use the uploaded landmark photos', () {
    const photos = {
      'Sigiriya': 'sigiriya.jpg',
      'Jethawanaramaya': 'jetavanaramaya.jpg',
      'Sri Padaya': 'sripadaya.jpg',
      'Parakrama Samudraya': 'parakrama_samudraya.jpg',
      'Parakrama Samudra': 'parakrama_samudraya.jpg',
      'Sri Dalada Maligawa': 'daladamaligawa.jpg',
      'Temple of the Sacred Tooth Relic': 'daladamaligawa.jpg',
      'Ruwanwelisaya': 'ruwanweli_saya.jpg',
      'Ruwanweli Maha Seya': 'ruwanweli_saya.jpg',
      'Mihintale': 'mihinthale.jpg',
      'Mihinthale': 'mihinthale.jpg',
      'Gal Vihara': 'galviharaya.jpg',
      'Gal Viharaya': 'galviharaya.jpg',
      'Mahaweli River (Peradeniya)': 'mahaweliganga.jpg',
      'Mahaweli Ganga': 'mahaweliganga.jpg',
    };
    for (final entry in photos.entries) {
      final location = LocationModel.fromMap({
        'name': entry.key,
        'imageUrl': 'https://example.com/unrelated-photo.jpg',
      }, 'cloud-generated-id');
      expect(location.imageUrl, 'assets/images/${entry.value}');
      expect(location.copyWith().imageUrl, location.imageUrl);
    }
  });

  test('other locations retain their own image', () {
    final location = LocationModel.fromMap({
      'name': 'Another location',
      'imageUrl': 'https://example.com/another-location.jpg',
    }, 'another-location');
    expect(location.imageUrl, 'https://example.com/another-location.jpg');
  });
}
