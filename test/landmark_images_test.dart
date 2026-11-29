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
