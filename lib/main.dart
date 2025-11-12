import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'examen_config.dart';
import 'firestone_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseConfig);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Contacts App Examen',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    ),
    home: const ContactsPage(),
  );
}

class Contact {
  final String id, name, phone, email;
  final DateTime createdAt;
  final bool favorite;
  Contact({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.createdAt,
    required this.favorite,
  });
  factory Contact.fromDoc(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final ts = data['createdAt'];
    final created = (ts is Timestamp)
        ? ts.toDate()
        : (ts is DateTime ? ts : DateTime.now());
    return Contact(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      phone: (data['phone'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      createdAt: created,
      favorite: (data['favorite'] ?? false) as bool,
    );
  }
}

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});
  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final FirestoneService _svc = FirestoneService();

  void _showSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Contactos')),
      body: StreamBuilder<QuerySnapshot>(
        stream: _svc.getContactsStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty)
            return const Center(child: Text('No hay contactos. Agrega uno.'));
          final contacts = docs.map((d) => Contact.fromDoc(d)).toList();
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: contacts.length,
            itemBuilder: (c, i) => _tile(contacts[i]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _form(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _tile(Contact ct) => Card(
    margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
    child: ListTile(
      onTap: () => _details(ct),
      leading: CircleAvatar(
        child: Text(ct.name.isNotEmpty ? ct.name[0].toUpperCase() : '?'),
      ),
      title: Text(ct.name),
      subtitle: Text(ct.phone),
      trailing: IconButton(
        icon: Icon(
          ct.favorite ? Icons.star : Icons.star_border,
          color: ct.favorite ? Colors.amber : null,
        ),
        onPressed: () => _svc.toggleFavorite(ct.id, ct.favorite),
      ),
    ),
  );

  void _form({Contact? contact}) {
    final name = TextEditingController(text: contact?.name);
    final phone = TextEditingController(text: contact?.phone);
    final email = TextEditingController(text: contact?.email);
    bool fav = contact?.favorite ?? false;
    final key = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(contact == null ? 'Nuevo contacto' : 'Editar'),
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nombre requerido' : null,
              ),
              TextFormField(
                controller: phone,
                decoration: const InputDecoration(labelText: 'Teléfono'),
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Teléfono requerido'
                    : null,
              ),
              TextFormField(
                controller: email,
                decoration: const InputDecoration(labelText: 'Correo'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    (v == null || !v.contains('@')) ? 'Correo inválido' : null,
              ),
              CheckboxListTile(
                title: const Text('Favorito'),
                value: fav,
                onChanged: (b) => setState(() => fav = b ?? false),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!key.currentState!.validate()) return;
              final data = {
                'name': name.text.trim(),
                'phone': phone.text.trim(),
                'email': email.text.trim(),
                'favorite': fav,
                'createdAt': contact?.createdAt ?? DateTime.now(),
              };
              try {
                if (contact == null)
                  await _svc
                      .addContact(data)
                      .then((_) => _showSnack('Contacto agregado'));
                else
                  await _svc
                      .updateContact(contact.id, data)
                      .then((_) => _showSnack('Contacto actualizado'));
                Navigator.pop(context);
              } catch (e) {
                _showSnack('Error: $e');
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    ).whenComplete(() {
      name.dispose();
      phone.dispose();
      email.dispose();
    });
  }

  void _details(Contact c) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(c.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row(Icons.phone, c.phone),
            _row(Icons.email, c.email),
            _row(
              Icons.calendar_today,
              '${c.createdAt.day}/${c.createdAt.month}/${c.createdAt.year}',
            ),
            if (c.favorite)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('⭐ Favorito'),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _form(contact: c);
            },
            icon: const Icon(Icons.edit),
            label: const Text('Editar'),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _confirmDelete(c);
            },
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );

  void _confirmDelete(Contact c) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Eliminar?'),
        content: Text('Eliminar a ${c.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _svc.deleteContact(c.id);
                _showSnack('Contacto eliminado');
              } catch (e) {
                _showSnack('Error: $e');
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
