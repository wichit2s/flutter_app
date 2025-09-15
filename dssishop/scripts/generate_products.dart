/**
add script to generate 100 products with random names, 
images, imageUrls and prices
and save it to pocketbase with 
admin@ubu.ac.th and password 1234567890
using pocketbase and faker package
*/
import 'package:pocketbase/pocketbase.dart';
import 'package:faker/faker.dart';

Future<void> generateAndSaveProductsToPocketbase() async {
  final pb = PocketBase('http://127.0.0.1:8090');
  final faker = Faker();

  // Authenticate as admin
  await pb.admins.authWithPassword('admin@ubu.ac.th', '1234567890');

  for (int i = 0; i < 100; i++) {
    final name = faker.company.name();
    final imageId = faker.randomGenerator.integer(1000);
    final image = 'https://picsum.photos/id/$imageId/80/80';
    final imageUrl = 'https://picsum.photos/id/$imageId/400/400';
    final price = faker.randomGenerator
        .decimal(min: 10, scale: 200)
        .toStringAsFixed(2);

    final productData = {
      'name': name,
      'image': image,
      'imageUrl': imageUrl,
      'price': price,
    };

    try {
      await pb.collection('products').create(body: productData);
      print('Product $i saved');
    } catch (e) {
      print('Failed to save product $i: $e');
    }
  }
}

Future<void> main() async {
  await generateAndSaveProductsToPocketbase();
}
