import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart'; //for contact me -> email

import '../models/blood_user.dart';
import 'user_form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _client = Supabase.instance.client;

  bool _loading = true;
  List<BloodUser> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  //Drawer
  String _displayName() {
    final user = _client.auth.currentUser;
    final name = user?.userMetadata?['name'];
    if (name == null || name.toString().trim().isEmpty) return "User";
    return name.toString();
  }

  String _displayEmail() {
    return _client.auth.currentUser?.email ?? "";
  }

  
  ImageProvider? _drawerAvatarProvider() {
    final user = _client.auth.currentUser;
    final url = user?.userMetadata?['avatar_url']?.toString().trim();
    if (url == null || url.isEmpty) return null;
    return NetworkImage(url);
  }

  Widget _buildDrawer() {
    final avatar = _drawerAvatarProvider();

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.red.shade700),
            accountName: Text(
              _displayName(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(_displayEmail()),
            currentAccountPicture: CircleAvatar(
              backgroundImage: avatar,
              child: avatar == null
                  ? const Icon(Icons.bloodtype, size: 34)
                  : null,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text("Home"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text("Retry"),
            onTap: () async {
              Navigator.pop(context);
              await _load();
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () async {
              Navigator.pop(context);
              await _logout();
            },
          ),
        ],
      ),
    );
  }

  //loading data from supabase
  Future<void> _load() async {
    setState(() => _loading = true);

    final uid = _client.auth.currentUser!.id;

    final data = await _client
        .from('blood_users')
        .select()
        .eq('owner', uid)
        .order('created_at', ascending: false);

    _items = (data as List)
        .map((e) => BloodUser.fromMap(e as Map<String, dynamic>))
        .toList();

    if (mounted) setState(() => _loading = false);
  }

  Future<void> _delete(String id) async {
    await _client.from('blood_users').delete().eq('id', id);
    await _load();
  }

  Future<void> _logout() async {
    await _client.auth.signOut();
  }

  //Image
  ImageProvider? _imageProvider(String? photoUrl) {
    if (photoUrl == null || photoUrl.trim().isEmpty) return null;

    final url = photoUrl.trim();

    // asset:vc -> assets/images/vc.jpeg
    if (url.startsWith("asset:")) {
      final name = url.replaceFirst("asset:", "").trim();
      return AssetImage("assets/images/$name.jpeg");
    }

    return NetworkImage(url);
  }

  Widget _photoBox(BloodUser u) {
    final provider = _imageProvider(u.photoUrl);

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 90,
        height: 110,
        child: provider == null
            ? Container(
                alignment: Alignment.center,
                color: Colors.red.shade50,
                child: Text(
                  u.bloodGroup.toUpperCase(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade800,
                  ),
                ),
              )
            : Image(
                image: provider,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  alignment: Alignment.center,
                  color: Colors.red.shade50,
                  child: const Icon(Icons.broken_image),
                ),
              ),
      ),
    );
  }

  // Email
  Future<void> _contactByEmail(BloodUser u) async {
    final uri = Uri.parse(
      "mailto:${u.email}"
      "?subject=${Uri.encodeComponent("LuiansBlood - Contact")}"
      "&body=${Uri.encodeComponent("Hello ${u.name},\n\n")}",
    );

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open email app.")),
      );
    }
  }

  //ui
  Widget _bloodChip(String blood) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Text(
        "Blood: $blood",
        style: TextStyle(
          color: Colors.red.shade800,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _userCard(BloodUser u) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _photoBox(u),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(u.email,
                          style: TextStyle(color: Colors.grey.shade700)),
                      const SizedBox(height: 8),
                      _bloodChip(u.bloodGroup),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UserFormPage(
                              id: u.id,
                              name: u.name,
                              email: u.email,
                              bloodGroup: u.bloodGroup,
                              photoUrl: u.photoUrl,
                            ),
                          ),
                        );
                        await _load();
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(u.id),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () => _contactByEmail(u),
                icon: const Icon(Icons.email_outlined),
                label: const Text(
                  "Contact Me",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.red.shade700,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          "LuiansBlood",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.red.shade700,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Add User",
          style: TextStyle(color: Colors.white),
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UserFormPage()),
          );
          await _load();
        },
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text("No users yet. Tap Add User."))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _items.length,
                    itemBuilder: (context, i) => _userCard(_items[i]),
                  ),
                ),
    );
  }
}
