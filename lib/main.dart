import 'package:flutter/material.dart';
import 'package:clevertap_plugin/clevertap_plugin.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with platform-specific options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Request notification permissions (for iOS)
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  
  // Get FCM token and pass it to CleverTap
  String? token = await messaging.getToken();
  if (token != null) {
    await CleverTapPlugin.setPushToken(token);
    print('FCM Token retrieved and sent to CleverTap: $token');
  }
  
  // Listen for token refresh
  messaging.onTokenRefresh.listen((newToken) {
    CleverTapPlugin.setPushToken(newToken);
    print('FCM Token refreshed and sent to CleverTap: $newToken');
  });
  
  // Handle background messages (optional, for when app is in background)
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
 // await CleverTapPlugin.init("TEST-485-59Z-467Z", "us1", "TEST-1c5-5b4");
  runApp(MyApp());
}

// Top-level function for background message handling
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print('Handling background message: ${message.messageId}');
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coffee Products',
      theme: ThemeData(
        primarySwatch: Colors.brown,
        useMaterial3: true,
      ),
      home: EmailEntryPage(),
    );
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final double price;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.price,
  });
}

class ProductDetailPage extends StatelessWidget {
  final Product product;

  const ProductDetailPage({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Icon(
                product.icon,
                size: 150,
                color: Colors.brown,
              ),
            ),
            SizedBox(height: 20),
            Text(
              product.name,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              product.description,
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 20),
            Text(
              '\$${product.price}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
            ),
            Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Add to cart functionality can be added here
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to cart!'),
                      backgroundColor: Colors.brown,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Add to Cart',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductPage extends StatelessWidget {
  final String userEmail;
  
  ProductPage({required this.userEmail});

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

  void pushProductViewedEvent(Product product, BuildContext context) async {
    // Send event to CleverTap
    await CleverTapPlugin.recordEvent("Product Viewed", {
      "Product ID": product.id,
      "Product Name": product.name,
      "Product Price": product.price,
      "User Email": userEmail,
      "Timestamp": DateTime.now().toString(),
    });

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
        backgroundColor: Colors.brown,
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            tooltip: 'User Profile',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('User Profile'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Logged in as:'),
                      SizedBox(height: 8),
                      Text(
                        userEmail,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.brown,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return Card(
            margin: EdgeInsets.all(12),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(product.icon, size: 60, color: Colors.brown),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              product.description,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              '\$${product.price}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        pushProductViewedEvent(product, context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text('View Product Details'),
                    ),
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

class EmailEntryPage extends StatefulWidget {
  @override
  _EmailEntryPageState createState() => _EmailEntryPageState();
}

class _EmailEntryPageState extends State<EmailEntryPage> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkExistingEmail();
  }

  void _checkExistingEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('userEmail');
    
    if (savedEmail != null && savedEmail.isNotEmpty) {
      // Email exists, set CleverTap profile and navigate to products
      await CleverTapPlugin.profileSet({
        "Email": "clevertap+$savedEmail",
        "Identity": savedEmail,
      });
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ProductPage(userEmail: savedEmail)),
        );
      }
    }
    
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _submitEmail() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      
      // Save email locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userEmail', email);
      
      // Set user email in CleverTap
      await CleverTapPlugin.profileSet({
        "Email": email,
        "Identity": email,
      });

      // Record a user login event
      await CleverTapPlugin.recordEvent("User Logged In", {
        "Email": email,
        "Login Time": DateTime.now().toString(),
      });

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ProductPage(userEmail: email)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.brown[50],
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.brown),
              SizedBox(height: 20),
              Text(
                'Loading...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.brown[600],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.brown[50],
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo/Icon Section
                Icon(
                  Icons.coffee,
                  size: 100,
                  color: Colors.brown,
                ),
                SizedBox(height: 20),
                
                // Welcome Text
                Text(
                  'Welcome to Coffee Shop',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown[800],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10),
                
                Text(
                  'Enter your email to explore our coffee products',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.brown[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 40),
                
                // Email Input Field
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    hintText: 'your.email@example.com',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: Icon(Icons.email, color: Colors.brown),
                    contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email address';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _submitEmail(),
                ),
                SizedBox(height: 30),
                
                // Continue Button
                ElevatedButton(
                  onPressed: _submitEmail,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    'Continue to Shop',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(height: 20),
                
                // Privacy Note
                Text(
                  'We respect your privacy. Your email will only be used for product recommendations.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.brown[500],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }
}