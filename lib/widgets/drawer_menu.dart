import 'package:flutter/material.dart';
import 'package:ghorerbazar/pages/account_page.dart';
import 'package:ghorerbazar/pages/cart_page.dart';
import '../constants/colors.dart';
import '../pages/login_page.dart';
import '../pages/register_page.dart';
import '../pages/category_products_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../pages/orders_page.dart';
import '../pages/track_order_page.dart';

class DrawerMenu extends StatefulWidget {
  final bool loggedIn;
  const DrawerMenu({super.key, this.loggedIn = false});

  @override
  State<DrawerMenu> createState() => _DrawerMenuState();
}

class _DrawerMenuState extends State<DrawerMenu> {
  List<String> _categories = [];
  bool _loadingCategories = true;
  bool _categoriesExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final response = await Supabase.instance.client
          .from('productss')
          .select('category')
          .order('category');

      // Extract unique categories
      final categories = <String>{};
      for (var item in response as List) {
        if (item['category'] != null) {
          categories.add(item['category'] as String);
        }
      }

      setState(() {
        _categories = categories.toList()..sort();
        _loadingCategories = false;
      });
    } catch (e) {
      setState(() => _loadingCategories = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading categories: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [kPrimaryColor, kPrimaryColor.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(
                    user != null ? Icons.person : Icons.shopping_bag,
                    size: 35,
                    color: kPrimaryColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user != null
                      ? 'Hello, ${user.email?.split('@')[0]}'
                      : 'GhorerBazar',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (user != null)
                  Text(
                    user.email ?? '',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),

          // Home
          ListTile(
            leading: const Icon(Icons.home, color: kPrimaryColor),
            title: const Text('Home'),
            onTap: () => Navigator.pop(context),
          ),

          const Divider(),

          ExpansionTile(
            leading: const Icon(Icons.category, color: kPrimaryColor),
            title: const Text(
              'Products',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            initiallyExpanded: _categoriesExpanded,
            onExpansionChanged: (expanded) {
              setState(() => _categoriesExpanded = expanded);
            },
            children: [
              if (_loadingCategories)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else if (_categories.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'No categories available',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ..._categories.map((category) {
                  return ListTile(
                    contentPadding: const EdgeInsets.only(left: 72, right: 16),
                    title: Text(category, style: const TextStyle(fontSize: 14)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () {
                      Navigator.pop(context); // Close drawer
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CategoryProductsPage(category: category),
                        ),
                      );
                    },
                  );
                }).toList(),
            ],
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.local_shipping, color: kPrimaryColor),
            title: const Text('Track Order'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TrackOrderPage()),
              );
            },
          ),

          const Divider(),

          // Account Section
          if (user != null) ...[
            ListTile(
              leading: const Icon(Icons.person, color: kPrimaryColor),
              title: const Text('My Account'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AccountPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart, color: kPrimaryColor),
              title: const Text('My Cart'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartPage()),
                );
              },
            ),
          ],
          if (user != null)
            ListTile(
              leading: const Icon(Icons.receipt_long, color: kPrimaryColor),
              title: const Text('My Orders'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrdersPage()),
                );
              },
            ),

          const Divider(),

          // Auth Section
          if (user == null) ...[
            ListTile(
              leading: const Icon(Icons.person_add, color: kPrimaryColor),
              title: const Text('Register'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.login, color: kPrimaryColor),
              title: const Text('Login'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
            ),
          ] else ...[
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () async {
                final shouldLogout = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );

                if (shouldLogout == true) {
                  await Supabase.instance.client.auth.signOut();
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Logged out successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                }
              },
            ),
          ],

          const SizedBox(height: 20),

          // App Version
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'GhorerBazar v1.0',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
