import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const EsyamNerdeApp());
  _ensureAnonAuth();
}

Future<void> _ensureAnonAuth() async {
  try {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
  } catch (_) {
    // Firebase Auth fail olursa uygulamayi durdurma.
  }
}

enum AppLang { tr, en }

final ValueNotifier<AppLang> appLang = ValueNotifier(AppLang.tr);

String _langCode(AppLang l) => l == AppLang.tr ? 'tr' : 'en';

const Map<String, Map<String, String>> kStrings = {
  'tr': {
    'app_title': 'Eşyam Nerde?',
    'tagline': 'Kampüs kayıp eşya platformu',
    'login_title': 'Giriş Yap',
    'login_sub': 'Kampüsünde kayıp eşya ilanlarını gör',
    'register_title': 'Kayıt Ol',
    'register_sub': 'Yeni hesap oluştur',
    'email': 'E-posta',
    'password': 'Şifre',
    'login': 'Giriş Yap',
    'register': 'Kayıt Ol',
    'guest': 'Misafir Olarak Devam Et',
    'name': 'Ad Soyad',
    'phone': 'Telefon',
    'gender': 'Cinsiyet',
    'birth_pick': 'Doğum Tarihi Seç',
    'search': 'Eşya Ara (örn: AirPods, Cüzdan)',
    'categories': 'Kategoriler',
    'no_items': 'Henüz ilan yok.',
    'lost': 'Kaybettim',
    'found': 'Buldum',
    'logout': 'Çıkış',
    'enter': 'Giriş',
    'feed': 'Akış',
    'map': 'Harita',
    'add': 'İlan Ekle',
    'edit': 'Düzenle',
    'delete': 'Sil',
    'title': 'Eşya Adı / Başlık',
    'where': 'Nerede Buldun? (örn: Kütüphane, Kantin)',
    'desc': 'Açıklama',
    'contact_phone': 'İletişim Telefonu',
    'location': 'Konum',
    'get_location': 'Konum Al',
    'getting': 'Alınıyor...',
    'photo': 'Fotoğraf Ekle',
    'share': 'Paylaş',
    'profile': 'Profilim',
    'save': 'Kaydet',
    'notifications': 'Bildirim Ayarı',
    'notify_toggle': 'Aynı eşya bildirimi açık',
    'messages': 'Mesajlar',
    'search_messages': 'Arama (ilan başlığı veya mesaj)',
    'no_messages': 'Henüz mesaj yok.',
    'chat': 'Mesajlaş',
    'send': 'Gönder',
    'message_hint': 'Mesaj yaz...',
    'me': 'Benim Konumum',
    'phone_missing': 'Telefon yok',
    'listing_shared': 'İlan paylaşıldı!',
    'listing': 'İlan',
    'location_off': 'Konum servisi kapalı.',
    'location_perm': 'Konum izni gerekli.',
    'location_fail': 'Konum alınamadı. Lütfen tekrar dene.',
  },
  'en': {
    'app_title': 'Where Is My Stuff?',
    'tagline': 'Campus lost & found platform',
    'login_title': 'Sign In',
    'login_sub': 'See campus lost items',
    'register_title': 'Sign Up',
    'register_sub': 'Create a new account',
    'email': 'Email',
    'password': 'Password',
    'login': 'Sign In',
    'register': 'Sign Up',
    'guest': 'Continue as Guest',
    'name': 'Full Name',
    'phone': 'Phone',
    'gender': 'Gender',
    'birth_pick': 'Select Birth Date',
    'search': 'Search item (e.g., AirPods, Wallet)',
    'categories': 'Categories',
    'no_items': 'No listings yet.',
    'lost': 'Lost',
    'found': 'Found',
    'logout': 'Logout',
    'enter': 'Sign In',
    'feed': 'Feed',
    'map': 'Map',
    'add': 'Add Listing',
    'edit': 'Edit',
    'delete': 'Delete',
    'title': 'Item Title',
    'where': 'Where did you find it?',
    'desc': 'Description',
    'contact_phone': 'Contact Phone',
    'location': 'Location',
    'get_location': 'Get Location',
    'getting': 'Getting...',
    'photo': 'Add Photo',
    'share': 'Share',
    'profile': 'Profile',
    'save': 'Save',
    'notifications': 'Notification',
    'notify_toggle': 'Notify me for same item',
    'messages': 'Messages',
    'search_messages': 'Search (title or message)',
    'no_messages': 'No messages yet.',
    'chat': 'Message',
    'send': 'Send',
    'message_hint': 'Type a message...',
    'me': 'My Location',
    'phone_missing': 'No phone',
    'listing_shared': 'Listing shared!',
    'listing': 'Listing',
    'location_off': 'Location services are off.',
    'location_perm': 'Location permission required.',
    'location_fail': 'Location not available. Try again.',
  }
};

String t(String key) => kStrings[_langCode(appLang.value)]?[key] ?? key;

class EsyamNerdeApp extends StatelessWidget {
  const EsyamNerdeApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF3949AB); // Indigo (minimal)
    return ValueListenableBuilder<AppLang>(
      valueListenable: appLang,
      builder: (context, _, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: t('app_title'),
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: seed,
              primary: const Color(0xFF3949AB),
              secondary: const Color(0xFF00897B),
            ),
            scaffoldBackgroundColor: const Color(0xFFF5F6F8),
            cardTheme: CardThemeData(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 1,
            ),
            appBarTheme: const AppBarTheme(
              centerTitle: false,
              elevation: 0,
              backgroundColor: Color(0xFFF5F6F8),
              surfaceTintColor: Color(0xFFF5F6F8),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              filled: true,
              fillColor: Color(0xFFFFFFFF),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              ),
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}

/* -------------------- MODELS -------------------- */

enum ItemType { lost, found }

class UserSession {
  static String? currentUserName;
  static String? currentUserEmail;
  static String? currentUserPhone;
  static String? currentUserGender;
  static DateTime? currentUserBirthDate;

  static bool get isLoggedIn => currentUserEmail != null;

  static String get uid => FirebaseAuth.instance.currentUser?.uid ?? 'anon';

  static void logout() {
    currentUserName = null;
    currentUserEmail = null;
    currentUserPhone = null;
    currentUserGender = null;
    currentUserBirthDate = null;
  }
}

class LostItem {
  final String id;
  final String ownerUid;
  final ItemType type;
  final String category;
  final String title;
  final String description;
  final String locationNote;
  final LatLng locationLatLng;
  final DateTime createdAt;
  final String postedByName;
  final String postedByEmail;
  final String postedByPhone;
  final String postedByGender;
  final String imagePath;

  LostItem({
    required this.id,
    required this.ownerUid,
    required this.type,
    required this.category,
    required this.title,
    required this.description,
    required this.locationNote,
    required this.locationLatLng,
    required this.createdAt,
    required this.postedByName,
    required this.postedByEmail,
    required this.postedByPhone,
    required this.postedByGender,
    required this.imagePath,
  });
}

class AppState extends ChangeNotifier {
  LatLng? currentLocation;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _watcher;
  String watchCategory = 'Cuzdan';
  ItemType watchType = ItemType.found;
  bool watchEnabled = false;
  String? _lastNotifiedId;

  void setCurrentLocation(LatLng value) {
    currentLocation = value;
    notifyListeners();
  }

  void updateWatch({required bool enabled, required String category, required ItemType type}) {
    watchEnabled = enabled;
    watchCategory = category;
    watchType = type;
    _watcher?.cancel();
    _watcher = null;
  }

  void startWatch(void Function(String message) onNewListing) {
    _watcher?.cancel();
    _watcher = null;
    if (!watchEnabled) return;

    _watcher = FirebaseFirestore.instance
        .collection('items')
        .where('type', isEqualTo: watchType == ItemType.lost ? 'lost' : 'found')
        .where('category', isEqualTo: watchCategory)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .listen((snap) {
      if (snap.docs.isEmpty) return;
      final doc = snap.docs.first;
      if (_lastNotifiedId == doc.id) return;
      _lastNotifiedId = doc.id;
      onNewListing('Yeni ilan: ${doc.data()['title']}');
    });
  }

  void disposeWatch() {
    _watcher?.cancel();
  }
}

const kCategories = <String>[
  'Cuzdan',
  'Telefon',
  'Kart',
  'Altin yuzuk',
  'Anahtar',
  'Saat',
  'Laptop',
  'Kulaklik',
  'Canta',
  'Kimlik',
  'Pasaport',
  'Parfum',
  'Kitap',
  'Bileklik',
  'Taki',
  'Diger',
];

const Map<String, Map<String, String>> kCategoryLabels = {
  'tr': {
    'Cuzdan': 'Cüzdan',
    'Telefon': 'Telefon',
    'Kart': 'Kart',
    'Altin yuzuk': 'Altın yüzük',
    'Anahtar': 'Anahtar',
    'Saat': 'Saat',
    'Laptop': 'Laptop',
    'Kulaklik': 'Kulaklık',
    'Canta': 'Çanta',
    'Kimlik': 'Kimlik',
    'Pasaport': 'Pasaport',
    'Parfum': 'Parfüm',
    'Kitap': 'Kitap',
    'Bileklik': 'Bileklik',
    'Taki': 'Takı',
    'Diger': 'Diğer',
  },
  'en': {
    'Cuzdan': 'Wallet',
    'Telefon': 'Phone',
    'Kart': 'Card',
    'Altin yuzuk': 'Gold ring',
    'Anahtar': 'Keys',
    'Saat': 'Watch',
    'Laptop': 'Laptop',
    'Kulaklik': 'Headphones',
    'Canta': 'Bag',
    'Kimlik': 'ID',
    'Pasaport': 'Passport',
    'Parfum': 'Perfume',
    'Kitap': 'Book',
    'Bileklik': 'Bracelet',
    'Taki': 'Jewelry',
    'Diger': 'Other',
  },
};

String categoryLabel(String key) =>
    kCategoryLabels[_langCode(appLang.value)]?[key] ?? key;

/* -------------------- UI HELPERS -------------------- */

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: const Color(0xFF3949AB),
              borderRadius: BorderRadius.circular(size),
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
          Icon(Icons.search, color: Colors.white, size: size * 0.42),
          Positioned(
            right: size * 0.18,
            bottom: size * 0.16,
            child: Icon(Icons.location_on, color: Colors.white, size: size * 0.32),
          ),
        ],
      ),
    );
  }
}

Widget appTitle() {
  return Row(
    children: [
      const AppLogo(size: 28),
      const SizedBox(width: 10),
      Text(
        t('app_title'),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    ],
  );
}

String typeLabel(ItemType type) => type == ItemType.lost ? t('lost') : t('found');

Color typeColor(ItemType type) => type == ItemType.lost ? const Color(0xFFE53935) : const Color(0xFF2E7D32);

/* -------------------- SPLASH -------------------- */

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AuthGate()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppLogo(size: 90),
            const SizedBox(height: 16),
            Text(
              t('app_title'),
              style: const TextStyle(
                color: Color(0xFF1E1E24),
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              t('tagline'),
              style: const TextStyle(color: Color(0xFF6E6E78), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

/* -------------------- AUTH -------------------- */

class AuthGate extends StatefulWidget {
  final bool popOnSuccess;
  const AuthGate({super.key, this.popOnSuccess = false});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool isLogin = true;

  void _handleSuccess() {
    if (widget.popOnSuccess) {
      Navigator.of(context).pop(true);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: isLogin
              ? LoginPage(
                  onToggle: () => setState(() => isLogin = false),
                  onSuccess: _handleSuccess,
                )
              : RegisterPage(
                  onToggle: () => setState(() => isLogin = true),
                  onSuccess: _handleSuccess,
                ),
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  final VoidCallback onToggle;
  final VoidCallback onSuccess;
  const LoginPage({super.key, required this.onToggle, required this.onSuccess});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final pass = TextEditingController();

  void _submit() {
    if (email.text.trim().isEmpty || pass.text.trim().isEmpty) return;
    UserSession.currentUserEmail = email.text.trim();
    UserSession.currentUserName = email.text.trim().split('@').first;
    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthLayout(
      title: t('login_title'),
      subtitle: t('login_sub'),
      children: [
        TextField(controller: email, decoration: InputDecoration(labelText: t('email'))),
        const SizedBox(height: 12),
        TextField(
          controller: pass,
          obscureText: true,
          decoration: InputDecoration(labelText: t('password')),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _submit, child: Text(t('login'))),
        const SizedBox(height: 8),
        TextButton(onPressed: widget.onToggle, child: Text(t('register'))),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const HomeShell()),
            );
          },
          child: Text(t('guest')),
        ),
      ],
    );
  }
}

class RegisterPage extends StatefulWidget {
  final VoidCallback onToggle;
  final VoidCallback onSuccess;
  const RegisterPage({super.key, required this.onToggle, required this.onSuccess});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  final phone = TextEditingController();
  DateTime? birthDate;
  String gender = 'Erkek';

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 80),
      lastDate: DateTime(now.year - 13),
      initialDate: DateTime(now.year - 18),
    );
    if (picked != null) {
      setState(() => birthDate = picked);
    }
  }

  void _submit() {
    if (name.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        pass.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        birthDate == null) {
      return;
    }
    UserSession.currentUserName = name.text.trim();
    UserSession.currentUserEmail = email.text.trim();
    UserSession.currentUserPhone = phone.text.trim();
    UserSession.currentUserGender = gender;
    UserSession.currentUserBirthDate = birthDate;
    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthLayout(
      title: t('register_title'),
      subtitle: t('register_sub'),
      children: [
        TextField(controller: name, decoration: InputDecoration(labelText: t('name'))),
        const SizedBox(height: 12),
        TextField(controller: email, decoration: InputDecoration(labelText: t('email'))),
        const SizedBox(height: 12),
        TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(labelText: t('phone')),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: gender,
          items: const [
            DropdownMenuItem(value: 'Erkek', child: Text('Erkek')),
            DropdownMenuItem(value: 'Kadin', child: Text('Kadın')),
            DropdownMenuItem(value: 'Belirtmek istemiyorum', child: Text('Belirtmek istemiyorum')),
          ],
          onChanged: (v) => setState(() => gender = v ?? gender),
          decoration: InputDecoration(labelText: t('gender')),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _pickBirthDate,
          icon: const Icon(Icons.cake_outlined),
          label: Text(birthDate == null
              ? t('birth_pick')
              : '${birthDate!.day}.${birthDate!.month}.${birthDate!.year}'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: pass,
          obscureText: true,
          decoration: InputDecoration(labelText: t('password')),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _submit, child: Text(t('register'))),
        const SizedBox(height: 8),
        TextButton(onPressed: widget.onToggle, child: Text(t('login'))),
      ],
    );
  }
}

class _AuthLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _AuthLayout({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      child: ListView(
        children: [
          appTitle(),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }
}

/* -------------------- HOME SHELL -------------------- */

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  final appState = AppState();

  @override
  void initState() {
    super.initState();
    FirebaseMessaging.instance.requestPermission();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      appState.startWatch((message) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      });
    });
  }

  @override
  void dispose() {
    appState.disposeWatch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      FeedPage(state: appState),
      MapPage(state: appState),
      AddItemGate(state: appState, onAuthChanged: () => setState(() {})),
    ];

    return Scaffold(
      appBar: AppBar(
        title: appTitle(),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const InboxPage()),
              );
            },
            icon: const Icon(Icons.chat_bubble_outline),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ProfilePage(state: appState)),
              );
            },
            icon: const Icon(Icons.person_outline),
          ),
          if (UserSession.isLoggedIn)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: () {
                  setState(() => UserSession.logout());
                },
                child: Text(t('logout')),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AuthGate(popOnSuccess: true)),
                  );
                  setState(() {});
                },
                child: Text(t('enter')),
              ),
            ),
        ],
      ),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.list_alt), label: t('feed')),
          NavigationDestination(icon: const Icon(Icons.map), label: t('map')),
          NavigationDestination(icon: const Icon(Icons.add_circle_outline), label: t('add')),
        ],
      ),
    );
  }
}

/* -------------------- FIRESTORE HELPERS -------------------- */

CollectionReference<Map<String, dynamic>> itemsRef() =>
    FirebaseFirestore.instance.collection('items');

LostItem itemFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final d = doc.data()!;
  return LostItem(
    id: doc.id,
    ownerUid: d['ownerUid'] ?? '',
    type: d['type'] == 'found' ? ItemType.found : ItemType.lost,
    category: d['category'] ?? 'Diger',
    title: d['title'] ?? '',
    description: d['description'] ?? '',
    locationNote: d['locationNote'] ?? '',
    locationLatLng: LatLng(
      (d['lat'] as num).toDouble(),
      (d['lng'] as num).toDouble(),
    ),
    createdAt: (d['createdAt'] as Timestamp).toDate(),
    postedByName: d['postedByName'] ?? 'Anonim',
    postedByEmail: d['postedByEmail'] ?? '',
    postedByPhone: d['postedByPhone'] ?? '',
    postedByGender: d['postedByGender'] ?? '',
    imagePath: d['imagePath'] ?? '',
  );
}

/* -------------------- FEED -------------------- */

class FeedPage extends StatefulWidget {
  final AppState state;
  const FeedPage({super.key, required this.state});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final search = TextEditingController();
  String selectedCategory = '';
  ItemType selectedType = ItemType.lost;

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Az once';
    if (diff.inMinutes < 60) return '${diff.inMinutes} dk once';
    if (diff.inHours < 24) return '${diff.inHours} saat once';
    return '${diff.inDays} gun once';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: itemsRef().orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final items = docs.map(itemFromDoc).where((e) => e.type == selectedType).toList();

        final counts = <String, int>{};
        for (final item in items) {
          final key = item.category.trim().toLowerCase();
          if (key.isEmpty) continue;
          counts[key] = (counts[key] ?? 0) + 1;
        }

        final query = search.text.trim().toLowerCase();
        final filtered = items.where((e) {
          if (selectedCategory.isNotEmpty && e.category.toLowerCase() != selectedCategory) {
            return false;
          }
          if (query.isEmpty) return true;
          return e.title.toLowerCase().contains(query) || e.category.toLowerCase().contains(query);
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Row(
              children: [
                FilterChip(
                  selected: selectedType == ItemType.lost,
                  label: Text(t('lost')),
                  onSelected: (_) => setState(() => selectedType = ItemType.lost),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  selected: selectedType == ItemType.found,
                  label: Text(t('found')),
                  onSelected: (_) => setState(() => selectedType = ItemType.found),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: t('search'),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 10),
            if (counts.isNotEmpty) ...[
              Text(t('categories'), style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: counts.entries.map((e) {
                  final label = '${categoryLabel(e.key)} (${e.value})';
                  final isSelected = selectedCategory == e.key;
                  return FilterChip(
                    selected: isSelected,
                    label: Text(label),
                    onSelected: (_) {
                      setState(() => selectedCategory = isSelected ? '' : e.key);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
            ],
            if (filtered.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text(t('no_items')),
                ),
              )
            else
              ...filtered.map((item) {
                final isOwner = item.ownerUid == UserSession.uid;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                child: Text(item.postedByName.characters.first.toUpperCase(),
                                    style: const TextStyle(color: Colors.white)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item.postedByName,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: typeColor(item.type).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  typeLabel(item.type),
                                  style: TextStyle(color: typeColor(item.type), fontWeight: FontWeight.w600),
                                ),
                              ),
                              if (isOwner)
                                PopupMenuButton<String>(
                                  onSelected: (v) {
                                    if (v == 'edit') {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => EditItemPage(item: item),
                                        ),
                                      );
                                    } else if (v == 'delete') {
                                      itemsRef().doc(item.id).delete();
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    PopupMenuItem(value: 'edit', child: Text(t('edit'))),
                                    PopupMenuItem(value: 'delete', child: Text(t('delete'))),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (item.imagePath.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.file(File(item.imagePath), height: 180, width: double.infinity, fit: BoxFit.cover),
                            ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(categoryLabel(item.category), style: const TextStyle(fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(item.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(item.description),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.place, size: 18),
                              const SizedBox(width: 4),
                              Expanded(child: Text(item.locationNote)),
                              Text(_timeAgo(item.createdAt)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.phone, size: 18),
                              const SizedBox(width: 6),
                              Text(item.postedByPhone),
                              const SizedBox(width: 12),
                              const Icon(Icons.person_outline, size: 18),
                              const SizedBox(width: 4),
                              Text(item.postedByGender),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (!isOwner)
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.icon(
                                onPressed: UserSession.isLoggedIn
                                    ? () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => ChatPage(item: item),
                                          ),
                                        );
                                      }
                                    : null,
                                icon: const Icon(Icons.chat_bubble_outline),
                                label: Text(t('chat')),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

/* -------------------- MAP -------------------- */

class MapPage extends StatelessWidget {
  final AppState state;
  const MapPage({super.key, required this.state});

  static const LatLng fallbackCenter = LatLng(39.9334, 32.8597); // Ankara

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: itemsRef().orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final items = docs.map(itemFromDoc).toList();

        final markers = items.map((e) {
          return Marker(
            markerId: MarkerId(e.id),
            position: e.locationLatLng,
            infoWindow: InfoWindow(
              title: e.title,
              snippet: '${typeLabel(e.type)} - ${categoryLabel(e.category)}',
            ),
          );
        }).toSet();

        if (state.currentLocation != null) {
          markers.add(
            Marker(
              markerId: const MarkerId('me'),
              position: state.currentLocation!,
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
              infoWindow: InfoWindow(title: t('me')),
            ),
          );
        }

        final center = state.currentLocation ??
            (items.isNotEmpty ? items.first.locationLatLng : fallbackCenter);

        return GoogleMap(
          initialCameraPosition: CameraPosition(target: center, zoom: 14),
          markers: markers,
          myLocationEnabled: false,
          myLocationButtonEnabled: false,
        );
      },
    );
  }
}

/* -------------------- ADD ITEM -------------------- */

class AddItemGate extends StatelessWidget {
  final AppState state;
  final VoidCallback onAuthChanged;
  const AddItemGate({super.key, required this.state, required this.onAuthChanged});

  @override
  Widget build(BuildContext context) {
    if (!UserSession.isLoggedIn) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${t('add')} için ${t('login')}'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AuthGate(popOnSuccess: true)),
                      );
                      onAuthChanged();
                    },
                    child: Text('${t('login')} / ${t('register')}'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return AddItemPage(state: state);
  }
}

class AddItemPage extends StatefulWidget {
  final AppState state;
  const AddItemPage({super.key, required this.state});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final title = TextEditingController();
  final desc = TextEditingController();
  final locationNote = TextEditingController();
  final phone = TextEditingController();
  File? imageFile;
  LatLng? currentLatLng;
  bool locating = false;
  ItemType type = ItemType.lost;
  String category = kCategories.first;

  @override
  void initState() {
    super.initState();
    phone.text = UserSession.currentUserPhone ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) => _getCurrentLocation());
  }

  Future<void> _getCurrentLocation() async {
    if (locating) return;
    setState(() => locating = true);

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _snack(t('location_off'));
      setState(() => locating = false);
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _snack(t('location_perm'));
      setState(() => locating = false);
      return;
    }

    final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    currentLatLng = LatLng(pos.latitude, pos.longitude);
    widget.state.setCurrentLocation(currentLatLng!);
    setState(() => locating = false);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (xFile != null) {
      setState(() => imageFile = File(xFile.path));
    }
  }

  Future<void> _submit() async {
    if (title.text.trim().isEmpty || desc.text.trim().isEmpty) return;
    if (currentLatLng == null) {
      _snack(t('location_fail'));
      return;
    }

    await itemsRef().add({
      'ownerUid': UserSession.uid,
      'type': type == ItemType.lost ? 'lost' : 'found',
      'category': category,
      'title': title.text.trim(),
      'description': desc.text.trim(),
      'locationNote': locationNote.text.trim().isEmpty ? 'Belirtilmedi' : locationNote.text.trim(),
      'lat': currentLatLng!.latitude,
      'lng': currentLatLng!.longitude,
      'createdAt': Timestamp.now(),
      'postedByName': UserSession.currentUserName ?? 'Anonim',
      'postedByEmail': UserSession.currentUserEmail ?? '',
      'postedByPhone': phone.text.trim().isEmpty ? t('phone_missing') : phone.text.trim(),
      'postedByGender': UserSession.currentUserGender ?? 'Belirtilmedi',
      'imagePath': imageFile?.path ?? '',
    });

    title.clear();
    desc.clear();
    locationNote.clear();
    setState(() {
      imageFile = null;
      category = kCategories.first;
      type = ItemType.lost;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t('listing_shared'))),
    );
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            FilterChip(
              selected: type == ItemType.lost,
              label: Text(t('lost')),
              onSelected: (_) => setState(() => type = ItemType.lost),
            ),
            const SizedBox(width: 8),
            FilterChip(
              selected: type == ItemType.found,
              label: Text(t('found')),
              onSelected: (_) => setState(() => type = ItemType.found),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: category,
          items: kCategories
              .map((e) => DropdownMenuItem(value: e, child: Text(categoryLabel(e))))
              .toList(),
          onChanged: (v) => setState(() => category = v ?? category),
          decoration: InputDecoration(labelText: t('categories')),
        ),
        const SizedBox(height: 12),
        TextField(controller: title, decoration: InputDecoration(labelText: t('title'))),
        const SizedBox(height: 12),
        TextField(
          controller: locationNote,
          decoration: InputDecoration(labelText: t('where')),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: desc,
          maxLines: 4,
          decoration: InputDecoration(labelText: t('desc')),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(labelText: t('contact_phone')),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.my_location),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    currentLatLng == null
                        ? t('location')
                        : 'GPS: ${currentLatLng!.latitude.toStringAsFixed(5)}, ${currentLatLng!.longitude.toStringAsFixed(5)}',
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: locating ? null : _getCurrentLocation,
                  child: Text(locating ? t('getting') : t('get_location')),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _pickImage,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(t('photo')),
        ),
        const SizedBox(height: 12),
        if (imageFile != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(imageFile!, height: 180, width: double.infinity, fit: BoxFit.cover),
          ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _submit, child: Text(t('share'))),
      ],
    );
  }
}

/* -------------------- EDIT ITEM -------------------- */

class EditItemPage extends StatefulWidget {
  final LostItem item;
  const EditItemPage({super.key, required this.item});

  @override
  State<EditItemPage> createState() => _EditItemPageState();
}

class _EditItemPageState extends State<EditItemPage> {
  late final TextEditingController title;
  late final TextEditingController desc;

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.item.title);
    desc = TextEditingController(text: widget.item.description);
  }

  void _save() {
    itemsRef().doc(widget.item.id).update({
      'title': title.text.trim(),
      'description': desc.text.trim(),
    });
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('edit'))),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            TextField(controller: title, decoration: InputDecoration(labelText: t('title'))),
            const SizedBox(height: 12),
            TextField(
              controller: desc,
              maxLines: 4,
              decoration: InputDecoration(labelText: t('desc')),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: Text(t('save'))),
          ],
        ),
      ),
    );
  }
}

/* -------------------- CHAT -------------------- */

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  final search = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('messages'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: t('search_messages'),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .where('participants', arrayContains: UserSession.uid)
                  .orderBy('updatedAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];
                final q = search.text.trim().toLowerCase();
                final filtered = docs.where((d) {
                  final data = d.data();
                  final title = (data['itemTitle'] ?? '').toString().toLowerCase();
                  final last = (data['lastMessage'] ?? '').toString().toLowerCase();
                  if (q.isEmpty) return true;
                  return title.contains(q) || last.contains(q);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(child: Text(t('no_messages')));
                }

                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, index) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final data = filtered[i].data();
                    final title = data['itemTitle'] ?? t('listing');
                    final last = data['lastMessage'] ?? '';
                    final itemId = filtered[i].id;
                    final type = data['itemType'] ?? 'lost';
                    final category = data['itemCategory'] ?? 'Diger';

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                        child: const Icon(Icons.forum_outlined),
                      ),
                      title: Text(title),
                      subtitle: Text(last.isEmpty ? t('no_messages') : last),
                      trailing: Text('${type == 'lost' ? t('lost') : t('found')} • ${categoryLabel(category)}',
                          style: const TextStyle(fontSize: 12)),
                      onTap: () {
                        final item = LostItem(
                          id: itemId,
                          ownerUid: data['ownerUid'] ?? '',
                          type: type == 'found' ? ItemType.found : ItemType.lost,
                          category: category,
                          title: title,
                          description: data['itemDesc'] ?? '',
                          locationNote: data['itemLocation'] ?? '',
                          locationLatLng: const LatLng(0, 0),
                          createdAt: DateTime.now(),
                          postedByName: data['ownerName'] ?? 'Anonim',
                          postedByEmail: data['ownerEmail'] ?? '',
                          postedByPhone: data['ownerPhone'] ?? '',
                          postedByGender: data['ownerGender'] ?? '',
                          imagePath: data['itemImagePath'] ?? '',
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => ChatPage(item: item)),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  final LostItem item;
  const ChatPage({super.key, required this.item});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final msg = TextEditingController();
  static const String _botName = 'Kampus Destek';

  CollectionReference<Map<String, dynamic>> _messagesRef() {
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.item.id)
        .collection('messages');
  }

  Future<void> _send() async {
    if (msg.text.trim().isEmpty) return;
    final userText = msg.text.trim();
    final chatDoc = FirebaseFirestore.instance.collection('chats').doc(widget.item.id);
    await chatDoc.set({
      'ownerUid': widget.item.ownerUid,
      'ownerName': widget.item.postedByName,
      'ownerEmail': widget.item.postedByEmail,
      'ownerPhone': widget.item.postedByPhone,
      'ownerGender': widget.item.postedByGender,
      'itemTitle': widget.item.title,
      'itemDesc': widget.item.description,
      'itemLocation': widget.item.locationNote,
      'itemType': widget.item.type == ItemType.found ? 'found' : 'lost',
      'itemCategory': widget.item.category,
      'itemImagePath': widget.item.imagePath,
      'participants': [
        UserSession.uid,
        widget.item.ownerUid,
      ],
      'lastMessage': userText,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
    await _messagesRef().add({
      'text': userText,
      'senderUid': UserSession.uid,
      'senderName': UserSession.currentUserName ?? 'Anonim',
      'createdAt': Timestamp.now(),
    });
    msg.clear();
    unawaited(_sendDemoBotReply(userText));
  }

  Future<void> _sendDemoBotReply(String userText) async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final botText = _buildBotReply(userText);
    final chatDoc = FirebaseFirestore.instance.collection('chats').doc(widget.item.id);
    await _messagesRef().add({
      'text': botText,
      // Keep senderUid as current user to avoid restrictive Firestore rules.
      'senderUid': UserSession.uid,
      'senderName': _botName,
      'senderIsBot': true,
      'createdAt': Timestamp.now(),
    });
    await chatDoc.set({
      'lastMessage': botText,
      'updatedAt': Timestamp.now(),
      'participants': [
        UserSession.uid,
        widget.item.ownerUid,
      ],
    }, SetOptions(merge: true));
  }

  String _buildBotReply(String userText) {
    final text = userText.toLowerCase();
    if (text.contains('merhaba') || text.contains('selam') || text.contains('hello')) {
      return appLang.value == AppLang.en
          ? 'Hello. I can help you contact the listing owner.'
          : 'Merhaba. Ilan sahibiyle iletisim kurmana yardimci olabilirim.';
    }
    if (text.contains('ne zaman') || text.contains('when')) {
      return appLang.value == AppLang.en
          ? 'Please ask the owner for a meeting time in a public place on campus.'
          : 'Teslim zamani icin ilan sahibiyle kampus icinde herkese acik bir noktada bulusmani oneririm.';
    }
    if (text.contains('nerede') || text.contains('where')) {
      return appLang.value == AppLang.en
          ? 'The listing location is shown on the map marker. Confirm exact spot with the owner.'
          : 'Ilan konumu haritada isaretli. Net yeri ilan sahibiyle teyit etmeni oneririm.';
    }
    if (text.contains('telefon') || text.contains('phone')) {
      return appLang.value == AppLang.en
          ? 'You can continue here in chat, or call the number on the listing card.'
          : 'Mesajlasmaya buradan devam edebilirsin, istersen ilandaki telefonu da arayabilirsin.';
    }
    return appLang.value == AppLang.en
        ? 'I got your message. Ask for pickup place, time, and item proof details.'
        : 'Mesajini aldim. Teslim yeri, saat ve esya dogrulama bilgisini netlestirmeni oneririm.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${t('chat')}: ${widget.item.title}')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _messagesRef().orderBy('createdAt').snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final d = docs[i].data();
                    final isBot = d['senderIsBot'] == true;
                    final isMe = !isBot && d['senderUid'] == UserSession.uid;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isMe
                              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d['senderName'] ?? '', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(d['text'] ?? ''),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: msg,
                      decoration: InputDecoration(hintText: t('message_hint')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _send, child: Text(t('send'))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* -------------------- PROFILE -------------------- */

class ProfilePage extends StatefulWidget {
  final AppState state;
  const ProfilePage({super.key, required this.state});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController name;
  late final TextEditingController email;
  late final TextEditingController phone;
  DateTime? birthDate;
  String gender = 'Erkek';
  AppLang lang = appLang.value;

  bool notifyEnabled = false;
  String notifyCategory = kCategories.first;
  ItemType notifyType = ItemType.found;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: UserSession.currentUserName ?? '');
    email = TextEditingController(text: UserSession.currentUserEmail ?? '');
    phone = TextEditingController(text: UserSession.currentUserPhone ?? '');
    gender = UserSession.currentUserGender ?? 'Erkek';
    birthDate = UserSession.currentUserBirthDate;

    notifyEnabled = widget.state.watchEnabled;
    notifyCategory = widget.state.watchCategory;
    notifyType = widget.state.watchType;
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 80),
      lastDate: DateTime(now.year - 13),
      initialDate: DateTime(now.year - 18),
    );
    if (picked != null) {
      setState(() => birthDate = picked);
    }
  }

  void _save() {
    UserSession.currentUserName = name.text.trim();
    UserSession.currentUserEmail = email.text.trim();
    UserSession.currentUserPhone = phone.text.trim();
    UserSession.currentUserGender = gender;
    UserSession.currentUserBirthDate = birthDate;
    appLang.value = lang;

    widget.state.updateWatch(
      enabled: notifyEnabled,
      category: notifyCategory,
      type: notifyType,
    );
    widget.state.startWatch((message) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(appLang.value == AppLang.en ? 'Profile updated.' : 'Profil güncellendi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('profile'))),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          TextField(controller: name, decoration: InputDecoration(labelText: t('name'))),
          const SizedBox(height: 12),
          TextField(controller: email, decoration: InputDecoration(labelText: t('email'))),
          const SizedBox(height: 12),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: t('phone')),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: gender,
            items: [
              DropdownMenuItem(value: 'Erkek', child: Text(appLang.value == AppLang.en ? 'Male' : 'Erkek')),
              DropdownMenuItem(value: 'Kadin', child: Text(appLang.value == AppLang.en ? 'Female' : 'Kadın')),
              DropdownMenuItem(
                value: 'Belirtmek istemiyorum',
                child: Text(appLang.value == AppLang.en ? 'Prefer not to say' : 'Belirtmek istemiyorum'),
              ),
            ],
            onChanged: (v) => setState(() => gender = v ?? gender),
            decoration: InputDecoration(labelText: t('gender')),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickBirthDate,
            icon: const Icon(Icons.cake_outlined),
            label: Text(birthDate == null
                ? t('birth_pick')
                : '${birthDate!.day}.${birthDate!.month}.${birthDate!.year}'),
          ),
          const SizedBox(height: 20),
          Text(appLang.value == AppLang.en ? 'Language' : 'Dil', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          DropdownButtonFormField<AppLang>(
            initialValue: lang,
            items: const [
              DropdownMenuItem(value: AppLang.tr, child: Text('Türkçe')),
              DropdownMenuItem(value: AppLang.en, child: Text('English')),
            ],
            onChanged: (v) => setState(() => lang = v ?? lang),
            decoration: InputDecoration(labelText: appLang.value == AppLang.en ? 'App Language' : 'Uygulama Dili'),
          ),
          const SizedBox(height: 20),
          Text(t('notifications'), style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SwitchListTile(
            value: notifyEnabled,
            onChanged: (v) => setState(() => notifyEnabled = v),
            title: Text(t('notify_toggle')),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              FilterChip(
                selected: notifyType == ItemType.lost,
                label: Text(t('lost')),
                onSelected: (_) => setState(() => notifyType = ItemType.lost),
              ),
              const SizedBox(width: 8),
              FilterChip(
                selected: notifyType == ItemType.found,
                label: Text(t('found')),
                onSelected: (_) => setState(() => notifyType = ItemType.found),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: notifyCategory,
            items: kCategories
                .map((e) => DropdownMenuItem(value: e, child: Text(categoryLabel(e))))
                .toList(),
            onChanged: (v) => setState(() => notifyCategory = v ?? notifyCategory),
            decoration: InputDecoration(labelText: t('categories')),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(t('save'))),
        ],
      ),
    );
  }
}
