import 'package:flutter/material.dart';
import 'firebase_config.dart';
import 'firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeFirebase();
  runApp(const ContactsApp());
}

class ContactsApp extends StatelessWidget {
  const ContactsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Contacts App',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirestoreService _service = FirestoreService();

  void _showForm({DocumentSnapshot? contact}) {
    final nameCtrl = TextEditingController(text: contact?['name'] ?? '');
    final phoneCtrl = TextEditingController(text: contact?['phone'] ?? '');
    final emailCtrl = TextEditingController(text: contact?['email'] ?? '');
    bool favorite = contact?['favorite'] ?? false;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(contact == null ? 'Nuevo Contacto' : 'Editar Contacto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Teléfono')),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Correo')),
            Row(
              children: [
                const Text('Favorito'),
                Checkbox(value: favorite, onChanged: (v) { setState(() { favorite = v ?? false; }); }),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (contact == null) {
                await _service.addContact(nameCtrl.text, phoneCtrl.text, emailCtrl.text, favorite);
              } else {
                await _service.updateContact(contact.id, {
                  'name': nameCtrl.text,
                  'phone': phoneCtrl.text,
                  'email': emailCtrl.text,
                  'favorite': favorite,
                });
              }
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Contactos')),
      body: StreamBuilder<QuerySnapshot>(
        stream: _service.getContacts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final contacts = snapshot.data!.docs;
          if (contacts.isEmpty) return const Center(child: Text('No hay contactos'));

          return ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (context, i) {
              final c = contacts[i];
              return ListTile(
                title: Text(c['name'] ?? ''),
                subtitle: Text(c['email'] ?? ''),
                leading: c['favorite'] == true
                    ? const Icon(Icons.star, color: Colors.amber)
                    : const Icon(Icons.person),
                trailing: PopupMenuButton(
                  onSelected: (v) async {
                    if (v == 'edit') _showForm(contact: c);
                    if (v == 'delete') await _service.deleteContact(c.id);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Editar')),
                    const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                  ],
                ),
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(c['name'] ?? ''),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Teléfono: ${c['phone']}'),
                        Text('Correo: ${c['email']}'),
                      ],
                    ),
                    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
