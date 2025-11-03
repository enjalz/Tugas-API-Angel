// Pastikan Anda telah menambahkan 'http: ^1.2.1' ke pubspec.yaml
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
// import 'dart:math'; // Dibuang

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _selectedIndex = 0;
  // Daftar halaman yang akan dinavigasi
  static const List<Widget> _widgetOptions = <Widget>[
    ProductListScreen(),
    UserListScreen(), // Diganti kembali ke UserListScreen
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toko Online Produk', // Judul aplikasi utama
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        // Menghapus AppBarTheme global karena kita akan menggunakan dekorasi kustom per halaman
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0, // Hilangkan bayangan bawaan
          foregroundColor: Colors.white, // Atur warna ikon dan teks default
        ),
      ),
      home: Scaffold(
        body: _widgetOptions.elementAt(_selectedIndex),
        bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag),
              label: 'Produk',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person), // Icon diganti kembali menjadi pengguna
              label: 'Pengguna', // Label diganti kembali menjadi Pengguna
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey, // Tambahkan warna untuk item yang tidak dipilih
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// --- BAGIAN MODEL (Model) ---
// Dua model: Product dan User (menggantikan Store)
// ------------------------------------------------------------------

class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Penanganan konversi 'price' ke double
    double priceValue;
    if (json['price'] is int) {
      priceValue = (json['price'] as int).toDouble();
    } else if (json['price'] is String) {
      priceValue = double.tryParse(json['price']) ?? 0.0;
    } else {
      priceValue = json['price'] as double;
    }

    return Product(
      id: json['id'] as int,
      title: json['title'] as String,
      price: priceValue,
      description: json.containsKey('description') ? json['description'] as String : 'No description available',
      category: json['category'] as String,
      image: json['image'] as String,
    );
  }
}

class User {
  final int id;
  final String name;
  final String username;
  final String email;
  final String city;
  final String phone;
  final String website;
  final String companyName;
  final String catchPhrase;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.city,
    required this.phone,
    required this.website,
    required this.companyName,
    required this.catchPhrase,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>? ?? {};
    final company = json['company'] as Map<String, dynamic>? ?? {};

    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      city: address['city'] as String? ?? 'N/A', // Mengambil kota
      phone: json['phone'] as String? ?? 'N/A',
      website: json['website'] as String? ?? 'N/A',
      companyName: company['name'] as String? ?? 'N/A',
      catchPhrase: company['catchPhrase'] as String? ?? 'N/A',
    );
  }
}

// ------------------------------------------------------------------
// --- BAGIAN SERVICE API (Service) ---
// ------------------------------------------------------------------

class ApiService {
  final String _productUrl = 'https://fakestoreapi.com/products';
  final String _userUrl = 'https://jsonplaceholder.typicode.com/users';

  Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse(_productUrl));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Product.fromJson(data)).toList();
    } else {
      throw Exception('Gagal memuat produk. Status Code: ${response.statusCode}');
    }
  }

  Future<List<User>> fetchUsers() async {
    final response = await http.get(Uri.parse(_userUrl));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => User.fromJson(data)).toList();
    } else {
      throw Exception('Gagal memuat daftar pengguna. Status Code: ${response.statusCode}');
    }
  }

}

// ------------------------------------------------------------------
// --- WIDGET DEKORASI GRADIENT UNTUK APPBAR ---
// Ini adalah fungsi helper untuk membuat AppBar dengan gradient
// ------------------------------------------------------------------

PreferredSizeWidget _buildGradientAppBar({
  required String title,
  List<Widget>? actions,
  Color startColor = Colors.blue,
  Color endColor = Colors.purple,
}) {
  return AppBar(
    title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    centerTitle: true,
    elevation: 0,
    actions: actions,
    flexibleSpace: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [startColor, endColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ),
  );
}


// ------------------------------------------------------------------
// --- BAGIAN USER INTERFACE (UI) ---
// Product List Screen (Page 1)
// ------------------------------------------------------------------

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late Future<List<Product>> _productsFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _productsFuture = _apiService.fetchProducts();
  }

  void _refreshData() {
    setState(() {
      _productsFuture = _apiService.fetchProducts();
    });
  }

  // Fungsi untuk navigasi ke detail produk
  void _navigateToDetail(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildGradientAppBar(
        title: 'Daftar Produk',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshData,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          // --- Menampilkan Indikator Loading & Error ---
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat data produk...'),
                ],
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 10),
                    Text(
                      'Terjadi kesalahan saat memuat data: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _refreshData,
                      icon: const Icon(Icons.cached),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          // --- Menampilkan Data dalam ListView ---
          if (snapshot.hasData) {
            final products = snapshot.data!;
            if (products.isEmpty) {
              return const Center(child: Text('Tidak ada produk yang tersedia.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.network(
                        product.image,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.image_not_supported, color: Colors.grey);
                        },
                      ),
                    ),
                    title: Text(
                      product.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      'Kategori: ${product.category}\n\$${product.price.toStringAsFixed(2)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: false,
                    onTap: () => _navigateToDetail(product), // Navigasi ke detail
                  ),
                );
              },
            );
          }

          return const Center(child: Text('Siap memuat data produk...'));
        },
      ),
    );
  }
}

// ------------------------------------------------------------------
// --- Halaman Detail Produk ---
// ------------------------------------------------------------------

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menggunakan AppBar gradient juga di halaman detail
      appBar: _buildGradientAppBar(title: 'Detail Produk', startColor: Colors.deepOrange, endColor: Colors.redAccent),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Produk
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.0),
                child: Image.network(
                  product.image,
                  height: 250,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.image_not_supported, size: 250, color: Colors.grey);
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Nama Produk
            Text(
              product.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // Harga dan Kategori
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 28, color: Colors.green, fontWeight: FontWeight.w800),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    product.category,
                    style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const Divider(height: 30),

            // Deskripsi / Isi Produk
            const Text(
              'Isi Produk / Detail Deskripsi:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                product.description,
                textAlign: TextAlign.justify,
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ------------------------------------------------------------------
// --- BAGIAN USER INTERFACE (UI) ---
// User List Screen (Page 2)
// ------------------------------------------------------------------

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  late Future<List<User>> _usersFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _usersFuture = _apiService.fetchUsers();
  }

  void _refreshData() {
    setState(() {
      _usersFuture = _apiService.fetchUsers();
    });
  }

  // Fungsi untuk mendapatkan inisial nama
  String _getInitials(String name) {
    if (name.isEmpty) return '';
    final parts = name.split(' ');
    if (parts.length > 1) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return name[0].toUpperCase();
  }

  // Fungsi untuk navigasi ke detail pengguna
  void _navigateToDetail(User user) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => UserDetailScreen(user: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Menggunakan AppBar gradient juga di halaman pengguna
      appBar: _buildGradientAppBar(
        title: 'Daftar Pengguna',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshData,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: FutureBuilder<List<User>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          // --- Menampilkan Indikator Loading & Error ---
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat daftar pengguna...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 10),
                    Text(
                      'Terjadi kesalahan saat memuat data: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _refreshData,
                      icon: const Icon(Icons.cached),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          // --- Menampilkan Data dalam ListView ---
          if (snapshot.hasData) {
            final users = snapshot.data!;
            if (users.isEmpty) {
              return const Center(child: Text('Tidak ada pengguna yang tersedia.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.purple.shade300,
                        foregroundColor: Colors.white,
                        child: Text(_getInitials(user.name)),
                      ),
                      title: Text(
                        user.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            'Username: @${user.username}',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.email, size: 16, color: Colors.blue),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  user.email,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 14, color: Colors.blue),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_city, size: 16, color: Colors.green),
                              const SizedBox(width: 4),
                              Text(
                                'Kota: ${user.city}',
                                style: TextStyle(fontSize: 14, color: Colors.green.shade700),
                              ),
                            ],
                          ),
                        ],
                      ),
                      isThreeLine: true,
                      onTap: () => _navigateToDetail(user), // Navigasi ke detail
                    ),
                  ),
                );
              },
            );
          }

          return const Center(child: Text('Siap memuat data pengguna...'));
        },
      ),
    );
  }
}

// ------------------------------------------------------------------
// --- Halaman Detail Pengguna (Baru) ---
// ------------------------------------------------------------------

class UserDetailScreen extends StatelessWidget {
  final User user;
  const UserDetailScreen({super.key, required this.user});

  // Fungsi untuk membangun item detail
  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blue.shade700, size: 24),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.blueGrey),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Fungsi untuk mendapatkan inisial nama
  String _getInitials(String name) {
    if (name.isEmpty) return '';
    final parts = name.split(' ');
    if (parts.length > 1) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildGradientAppBar(
        title: 'Detail Pengguna',
        startColor: Colors.purple.shade600,
        endColor: Colors.pink.shade400,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar Besar
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.purple.shade300,
              foregroundColor: Colors.white,
              child: Text(
                _getInitials(user.name),
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),

            // Nama & Username
            Text(
              user.name,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            Text(
              '@${user.username}',
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
            ),
            const Divider(height: 30, thickness: 1),

            // Detail Informasi Kontak
            _buildDetailItem(Icons.email, 'Email', user.email),
            _buildDetailItem(Icons.phone, 'Telepon', user.phone),
            _buildDetailItem(Icons.public, 'Website', user.website),
            _buildDetailItem(Icons.location_city, 'Kota', user.city),

            const Divider(height: 30, thickness: 1),

            // Detail Perusahaan
            Text(
              'Informasi Perusahaan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.purple.shade600),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.purple.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailItem(Icons.business, 'Nama Perusahaan', user.companyName),
                  _buildDetailItem(Icons.chat_bubble_outline, 'Slogan/Catchphrase', user.catchPhrase),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
