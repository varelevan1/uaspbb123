import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/firestore_service.dart';
import 'add_contact_page.dart';
import 'recycle_bin_page.dart';
import 'detail_contact_page.dart';
import 'about_page.dart';
import 'dialer_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedContacts = {};
  bool _isMultiSelectMode = false; // Flag mode pilih banyak untuk hapus semua
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleMultiSelect() {
    setState(() {
      _isMultiSelectMode = !_isMultiSelectMode;
      if (!_isMultiSelectMode) {
        _selectedContacts.clear();
      }
    });
  }

  void _toggleContactSelection(String contactId) {
    setState(() {
      if (_selectedContacts.contains(contactId)) {
        _selectedContacts.remove(contactId);
      } else {
        _selectedContacts.add(contactId);
      }
    });
  }

  Future<void> _deleteSelectedContacts() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kontak'),
        content: Text(
            'Apakah Anda yakin ingin menghapus ${_selectedContacts.length} kontak?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Soft delete semua kontak terpilih ke recycle bin
      for (final contactId in _selectedContacts) {
        await _firestoreService.softDeleteContact(contactId);
      }
      if (mounted) {
        setState(() {
          _isMultiSelectMode = false;
          _selectedContacts.clear();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isMultiSelectMode
            ? Text('${_selectedContacts.length} dipilih')
            : const Text('Kontak Saya'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          if (_isMultiSelectMode)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed:
                  _selectedContacts.isEmpty ? null : _deleteSelectedContacts,
            ),
          if (!_isMultiSelectMode)
            IconButton(
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              tooltip: 'Toggle Tema',
              onPressed: () {
                // Placeholder: tema belum diimplementasi, beri feedback ringan
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Fitur tema akan segera tersedia'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
            ),
        ],
      ),
      body: Container(
        color: const Color(0xFFFFFDD0), // Cream background
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase(); // Simpan query untuk filter realtime
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Cari kontak...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            // Contacts List
            Expanded(
              child: StreamBuilder<List<Contact>>(
                stream: _firestoreService.getActiveContacts(), // Reaktif: perubahan Firestore langsung muncul
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Error: ${snapshot.error}'),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  var contacts = snapshot.data ?? [];

                  // Filter berdasarkan search
                  if (_searchQuery.isNotEmpty) {
                    contacts = contacts
                        .where((contact) =>
                            contact.name.toLowerCase().contains(_searchQuery) ||
                            contact.phone.contains(_searchQuery))
                        .toList();
                  }

                  if (contacts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.contacts_outlined,
                            size: 100,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'Kontak tidak ditemukan'
                                : 'Tidak ada kontak',
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Tekan tombol + untuk menambahkan kontak',
                            style: TextStyle(
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: contacts.length,
                    itemBuilder: (context, index) {
                      final contact = contacts[index];

                      return GestureDetector(
                        onLongPress: () {
                          // Long press mengaktifkan mode multi select
                          _toggleMultiSelect();
                          _toggleContactSelection(contact.id);
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              vertical: 4, horizontal: 8),
                          decoration: BoxDecoration(
                            color: _selectedContacts.contains(contact.id)
                                ? Colors.green.withOpacity(0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedContacts.contains(contact.id)
                                  ? Colors.green
                                  : Colors.grey[300]!,
                            ),
                          ),
                          child: ListTile(
                            leading: _isMultiSelectMode
                                ? Checkbox(
                                    value:
                                        _selectedContacts.contains(contact.id),
                                    onChanged: (_) {
                                      _toggleContactSelection(contact.id);
                                    },
                                  )
                                : CircleAvatar(
                                    backgroundColor: Colors.green,
                                    child: Text(
                                      contact.name[0].toUpperCase(),
                                      style: const TextStyle(
                                          color: Colors.white),
                                    ),
                                  ),
                            title: Center(
                              child: Column(
                                children: [
                                  Text(
                                    contact.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    contact.phone,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: !_isMultiSelectMode
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      size: 20,
                                      color: Colors.red,
                                    ),
                                    onPressed: () async {
                                      // Soft delete satuan dengan konfirmasi
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Hapus Kontak'),
                                          content: Text(
                                            'Yakin ingin menghapus ${contact.name}?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context,
                                                      false),
                                              child: const Text('Batal'),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: const Text('Hapus'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        await _firestoreService
                                            .softDeleteContact(contact.id);
                                      }
                                    },
                                  )
                                : null,
                            onTap: !_isMultiSelectMode
                                ? () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            DetailContactPage(
                                                contact: contact),
                                      ),
                                    )
                                : () => _toggleContactSelection(contact.id),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_isMultiSelectMode)
            FloatingActionButton(
              heroTag: 'cancel',
              onPressed: _toggleMultiSelect,
              backgroundColor: Colors.red,
              child: const Icon(Icons.close, color: Colors.white),
            ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'add',
            onPressed: () {
              // Buka halaman tambah kontak
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddContactPage()),
              );
            },
            backgroundColor: Colors.green,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) {
            // Already on home
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DialerPage()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RecycleBinPage()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AboutPage()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dialpad),
            label: 'Keypad',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.delete_outline),
            label: 'Recycle Bin',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline),
            label: 'Tentang',
          ),
        ],
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

