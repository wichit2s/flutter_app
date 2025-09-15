import 'package:flutter/material.dart';
import 'package:dssishop/pages/products/list.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> topShops = [
    'Fashion Hub',
    'Gadget World',
    'Beauty Store',
    'Home Essentials',
  ];

  final List<Map<String, String>> topProducts = List.generate(23, (i) {
    final names = [
      'Headphones',
      'Smart Watch',
      'Sneakers',
      'Bluetooth Speaker',
      'Laptop',
      'Backpack',
      'Sunglasses',
      'Perfume',
      'T-shirt',
      'Coffee Maker',
      'Tablet',
      'Camera',
      'Fitness Band',
      'Jacket',
      'Shoes',
      'Wireless Mouse',
      'Keyboard',
      'Smartphone',
      'Dress',
      'Jeans',
      'Charger',
      'Power Bank',
      'Earbuds',
    ];
    return {
      'name': names[i],
      'image': 'https://picsum.photos/id/${i + 1}/80/80',
      'price': '\$${(49.99 + i * 3).toStringAsFixed(2)}',
    };
  });

  final List<Map<String, String>> popularReviews = [
    {
      'user': 'Alice',
      'review': 'Great quality and fast delivery!',
      'product': 'Wireless Headphones',
    },
    {
      'user': 'Bob',
      'review': 'Loved the design and comfort.',
      'product': 'Sneakers',
    },
    {
      'user': 'Cathy',
      'review': 'Very useful and stylish.',
      'product': 'Smart Watch',
    },
  ];

  final PageController _productPageController = PageController(
    viewportFraction: 0.45,
  );
  int _currentProductPage = 0;

  void _slideProductPage(int direction) {
    final nextPage = (_currentProductPage + direction).clamp(
      0,
      topProducts.length - 1,
    );
    if (nextPage != _currentProductPage) {
      _productPageController.animateToPage(
        nextPage,
        duration: Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentProductPage = nextPage;
      });
    }
  }

  @override
  void dispose() {
    _productPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('DSSiShop'),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Top Shops',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: topShops.length,
                  itemBuilder: (context, index) => Card(
                    margin: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    child: Container(
                      width: 120,
                      alignment: Alignment.center,
                      child: Text(
                        topShops[index],
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Top Products',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_left),
                        onPressed: () => _slideProductPage(-1),
                      ),
                      IconButton(
                        icon: Icon(Icons.arrow_right),
                        onPressed: () => _slideProductPage(1),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(
                height: 180,
                child: PageView.builder(
                  controller: _productPageController,
                  itemCount: topProducts.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentProductPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final product = topProducts[index];
                    return AnimatedBuilder(
                      animation: _productPageController,
                      builder: (context, child) {
                        double value = 1.0;
                        if (_productPageController.position.haveDimensions) {
                          value =
                              (_productPageController.page ??
                                      _currentProductPage)
                                  .toDouble() -
                              index;
                          value = (1 - (value.abs() * 0.2)).clamp(0.8, 1.0);
                        }
                        return Center(
                          child: Transform.scale(scale: value, child: child),
                        );
                      },
                      child: Card(
                        margin: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 12,
                        ),
                        child: Container(
                          width: 140,
                          padding: EdgeInsets.all(8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.network(product['image']!, height: 60),
                              SizedBox(height: 8),
                              Text(
                                product['name']!,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 4),
                              Text(
                                product['price']!,
                                style: TextStyle(color: Colors.deepPurple),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Popular Reviews',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              ...popularReviews.map(
                (review) => Card(
                  margin: EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(review['user']![0])),
                    title: Text(review['review']!),
                    subtitle: Text('on ${review['product']}'),
                  ),
                ),
              ),
              SizedBox(height: 24),
              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 8,
                    shadowColor: Colors.deepPurpleAccent,
                    textStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  icon: Icon(Icons.shopping_bag, size: 28),
                  label: Text("Browse All Products"),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProductListPage()),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
