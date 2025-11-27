import 'package:flutter/material.dart';
import 'package:clevertap_plugin/clevertap_plugin.dart';
import 'product_model.dart';
import 'product_detail_page.dart'; 

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coffee Products',
      theme: ThemeData(
        primarySwatch: Colors.brown,
      ),
      home: ProductPage(),
    );
  }
}

class ProductPage extends StatelessWidget {
  final List<Product> products = [
    Product(
      id: '1',
      name: 'Espresso Machine',
      description: 'A high-quality espresso machine for home use.',
      icon: Icons.local_cafe,
      price: 199.99,
    ),
    Product(
      id: '2',
      name: 'Coffee Grinder',
      description: 'A precision grinder for freshly ground coffee.',
      icon: Icons.grain,
      price: 49.99,
    ),
    Product(
      id: '3',
      name: 'Coffee Beans (Arabica)',
      description: 'High-quality Arabica coffee beans.',
      icon: Icons.coffee,
      price: 12.99,
    ),
    Product(
      id: '4',
      name: 'Coffee Beans (Robusta)',
      description: 'Bold and strong Robusta coffee beans.',
      icon: Icons.coffee,
      price: 10.99,
    ),
    Product(
      id: '5',
      name: 'French Press',
      description: 'A traditional French press for brewing coffee.',
      icon: Icons.local_cafe,
      price: 29.99,
    ),
    Product(
      id: '6',
      name: 'Coffee Mug Set',
      description: 'A set of stylish coffee mugs.',
      icon: Icons.coffee_maker,
      price: 14.99,
    ),
    Product(
      id: '7',
      name: 'Coffee Syrups',
      description: 'A variety of flavored syrups for coffee.',
      icon: Icons.add_shopping_cart,
      price: 9.99,
    ),
    Product(
      id: '8',
      name: 'Milk Frother',
      description: 'A frother for creating creamy milk foam.',
      icon: Icons.donut_large,
      price: 19.99,
    ),
    Product(
      id: '9',
      name: 'Cold Brew Kit',
      description: 'A kit for making delicious cold brew coffee.',
      icon: Icons.free_breakfast,
      price: 25.99,
    ),
    Product(
      id: '10',
      name: 'Coffee Subscription',
      description: 'Monthly coffee delivery service subscription.',
      icon: Icons.card_giftcard,
      price: 39.99,
    ),
  ];

  void pushProductViewedEvent(Product product, BuildContext context) {
    print("Pushing Product Viewed Event...");
    print('Product ID: ${product.id}');
    print('Product Name: ${product.name}');
    print('Product Icon: ${product.icon}');
    print('Product Price: \$${product.price}');

    // Send event to CleverTap
    CleverTapPlugin.recordEvent(
      "Product Viewed", 
      {
        "Product ID": product.id,
        "Product Name": product.name,
        "Product Icon": product.icon.toString(),
        "Product Price": product.price
      }
    );

    // Navigate to Product Detail Page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailPage(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Coffee Products'),
      ),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return Card(
            margin: EdgeInsets.all(10),
            elevation: 5,
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    product.icon,
                    size: 100,
                    color: Colors.brown,
                  ),
                  SizedBox(height: 10),
                  Text(
                    product.name,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    product.description,
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '\$${product.price}',
                    style: TextStyle(fontSize: 18, color: Colors.green),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      pushProductViewedEvent(product, context);
                    },
                    child: Text('View Product'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
