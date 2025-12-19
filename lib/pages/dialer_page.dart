import 'package:flutter/material.dart';
import 'add_contact_page.dart';
import 'recycle_bin_page.dart';
import 'about_page.dart';

class DialerPage extends StatefulWidget {
  const DialerPage({super.key});

  @override
  State<DialerPage> createState() => _DialerPageState();
}

class _DialerPageState extends State<DialerPage> {
  String _displayNumber = '';

  void _addDigit(String digit) {
    setState(() {
      if (_displayNumber.length < 15) {
        // Batasi panjang nomor agar UI tetap rapi
        _displayNumber += digit;
      }
    });
  }

  void _backspace() {
    setState(() {
      if (_displayNumber.isNotEmpty) {
        // Hapus satu digit terakhir
        _displayNumber = _displayNumber.substring(0, _displayNumber.length - 1);
      }
    });
  }

  void _call() {
    if (_displayNumber.isNotEmpty) {
      // Simulasi panggilan, belum terhubung ke telepon asli
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Memanggil: $_displayNumber'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _addContact() {
    if (_displayNumber.isNotEmpty) {
      // Kirim nomor yang sedang diketik ke halaman tambah kontak
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AddContactPage(initialPhone: _displayNumber),
        ),
      );
    } else {
      // Ingatkan user untuk mengisi nomor dulu
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nomor telepon terlebih dahulu'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keypad'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Display
          Container(
            color: isDark ? Colors.grey[900] : Colors.grey[200],
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _displayNumber.isEmpty ? '0' : _displayNumber,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Row 1-2-3
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildButton('1', ''),
                      _buildButton('2', 'ABC'),
                      _buildButton('3', 'DEF'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Row 4-5-6
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildButton('4', 'GHI'),
                      _buildButton('5', 'JKL'),
                      _buildButton('6', 'MNO'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Row 7-8-9
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildButton('7', 'PQRS'),
                      _buildButton('8', 'TUV'),
                      _buildButton('9', 'WXYZ'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Row *-0-#
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildButton('*', ''),
                      _buildButton('0', '+'),
                      _buildButton('#', ''),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Call Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: _call,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.call, size: 24),
                      label: const Text(
                        'Telepon',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Add Contact Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: _addContact,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.person_add, size: 24),
                      label: const Text(
                        'Tambah Kontak',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Backspace Button (Small circular)
                  FloatingActionButton(
                    onPressed: _backspace,
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    mini: true,
                    child: const Icon(Icons.backspace),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
          } else if (index == 1) {
            // Already on keypad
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

  Widget _buildButton(String digit, String letters) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onLongPress: digit == '0' ? () => _addDigit('+') : null, // Long press 0 untuk memasukkan kode +
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? Colors.grey[800] : Colors.grey[300],
          border: Border.all(
            color: isDark ? Colors.grey[700]! : Colors.grey[400]!,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _addDigit(digit),
            borderRadius: BorderRadius.circular(35),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  digit,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                if (letters.isNotEmpty)
                  Text(
                    letters,
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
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
