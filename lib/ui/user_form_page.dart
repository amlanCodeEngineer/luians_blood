import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserFormPage extends StatefulWidget {
  final String? id;
  final String? name;
  final String? email;
  final String? bloodGroup;
  final String? photoUrl;

  const UserFormPage({
    super.key,
    this.id,
    this.name,
    this.email,
    this.bloodGroup,
    this.photoUrl,
  });

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _client = Supabase.instance.client;

  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _photoUrl;

  String _blood = "A+";
  bool _saving = false;

  final _bloodGroups = const ["A+","A-","B+","B-","O+","O-","AB+","AB-"];

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.name ?? "");
    _email = TextEditingController(text: widget.email ?? "");
    _photoUrl = TextEditingController(text: widget.photoUrl ?? "");
    _blood = widget.bloodGroup ?? "A+";
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _photoUrl.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final email = _email.text.trim().toLowerCase();
    final photo = _photoUrl.text.trim();

    if (name.isEmpty) {
      _snack("Name is required");
      return;
    }
    if (!email.contains("@") || !email.contains(".")) {
      _snack("Please enter a valid email");
      return;
    }

    setState(() => _saving = true);

    try {
      final uid = _client.auth.currentUser!.id;

      final payload = {
        "owner": uid,
        "name": name,
        "email": email,
        "blood_group": _blood,
        "photo_url": photo.isEmpty ? null : photo, // ✅ store URL
      };

      if (widget.id == null) {
        await _client.from("blood_users").insert(payload);
      } else {
        await _client.from("blood_users").update(payload).eq("id", widget.id!);
      }

      if (mounted) Navigator.pop(context);
    } catch (_) {
      _snack("Save failed");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.id != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit user" : "Add user")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: "Name",
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 12),

                // ✅ Photo URL field
                TextField(
                  controller: _photoUrl,
                  decoration: const InputDecoration(
                    labelText: "Photo URL (optional)",
                    prefixIcon: Icon(Icons.link),
                    hintText: "https://example.com/photo.jpg",
                  ),
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: _blood,
                  items: _bloodGroups
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (v) => setState(() => _blood = v ?? "A+"),
                  decoration: const InputDecoration(
                    labelText: "Blood group",
                    prefixIcon: Icon(Icons.bloodtype),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? "Saving..." : "Save"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
