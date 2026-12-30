import 'package:flutter/material.dart';
import '../main.dart';
import '../services/database_service.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'new_note_screen.dart';
import 'note_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  List<Map<String, dynamic>> notes = [];

  // Selected category
  String selectedCategory = '';

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  // Load notes from database
  Future<void> loadNotes() async {
    try {
      final savedNotes = await DatabaseService.getNotes();

      if (!mounted) return;

      setState(() {
        notes = savedNotes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading notes: $e')),
      );
    }
  }

  // Filter notes according to category
  List<Map<String, dynamic>> get filteredNotes {

    if (selectedCategory.isEmpty) {
      return notes;
    }

    return notes.where((note) {
      return note['category'] == selectedCategory;
    }).toList();
  }

  // Open note details
  Future<void> openNoteDetails(
      Map<String, dynamic> note) async {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteDetailsScreen(note: note),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await loadNotes();
    }
  }

  // Open Add Note screen
  Future<void> openNewNote() async {

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NewNoteScreen(),
      ),
    );

    if (!mounted) return;

    await loadNotes();
  }

  // Category selection
  void selectCategory(String category) {

    setState(() {

      if (selectedCategory == category) {
        selectedCategory = '';
      } else {
        selectedCategory = category;
      }

    });
  }

  @override
  Widget build(BuildContext context) {

    final displayedNotes = filteredNotes;

    return Scaffold(

      appBar: AppBar(
        title: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color: purple,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.lock,
                color: Colors.white,
                size: 23,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Secure Vault',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text('Hello there!'),

            const SizedBox(height: 8),

            const Text(
              'Your Vault',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            ListTile(
              tileColor: lightPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              leading: const Icon(Icons.search),
              title: const Text('Search your vault'),
              trailing: const Icon(Icons.arrow_forward_ios),

              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SearchScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 25),

            const Text(
              'Categories',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            CategoryTile(
              title: 'Notes',
              icon: Icons.note_alt_outlined,
              isSelected: selectedCategory == 'Notes',
              onTap: () => selectCategory('Notes'),
            ),

            CategoryTile(
              title: 'Wi-Fi Details',
              icon: Icons.wifi,
              isSelected: selectedCategory == 'Wi-Fi Details',
              onTap: () => selectCategory('Wi-Fi Details'),
            ),

            CategoryTile(
              title: 'PINs',
              icon: Icons.password,
              isSelected: selectedCategory == 'PINs',
              onTap: () => selectCategory('PINs'),
            ),

            CategoryTile(
              title: 'Personal Records',
              icon: Icons.person_outline,
              isSelected: selectedCategory == 'Personal Records',
              onTap: () => selectCategory('Personal Records'),
            ),

            CategoryTile(
              title: 'Office',
              icon: Icons.work_outline,
              isSelected: selectedCategory == 'Office',
              onTap: () => selectCategory('Office'),
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Expanded(
                  child: Text(
                    selectedCategory.isEmpty
                        ? 'Your Saved Notes'
                        : selectedCategory,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                if (selectedCategory.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        selectedCategory = '';
                      });
                    },
                    child: const Text('Show All'),
                  ),

              ],
            ),

            const SizedBox(height: 12),

            if (displayedNotes.isEmpty)

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Column(
                  children: [

                    const Icon(
                      Icons.note_alt_outlined,
                      size: 35,
                      color: purple,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      selectedCategory.isEmpty
                          ? 'No notes saved yet'
                          : 'No notes in this category',
                    ),

                    const Text(
                      'Your private notes will appear here.',
                    ),

                  ],
                ),
              )

            else

              ...displayedNotes.map((note) {

                return Card(
                  color: Colors.white,

                  child: ListTile(

                    leading: const Icon(
                      Icons.lock_outline,
                      color: purple,
                    ),

                    title: Text(
                      note['title'] ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(
                      note['category'] ?? '',
                    ),

                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                    ),

                    onTap: () => openNoteDetails(note),

                  ),
                );

              }),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton.icon(

                onPressed: openNewNote,

                icon: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),

                label: const Text(
                  'Add Note',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

              ),
            ),

          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(

        currentIndex: 0,

        selectedItemColor: purple,

        onTap: (index) {

          if (index == 1) {

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchScreen(),
              ),
            );

          } else if (index == 2) {

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const SettingsScreen(),
              ),
            );

          }

        },

        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),

        ],
      ),
    );
  }
}

// Category Tile Widget

class CategoryTile extends StatelessWidget {

  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryTile({
    super.key,
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return Card(
      color: isSelected
          ? const Color(0xFFF2EAF4)
          : Colors.white,

      child: ListTile(

        leading: Icon(
          icon,
          color: purple,
        ),

        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected
                ? FontWeight.bold
                : FontWeight.normal,
            color: purple,
          ),
        ),

        trailing: Icon(
          isSelected
              ? Icons.check_circle
              : Icons.arrow_forward_ios,
          color: purple,
          size: 18,
        ),

        onTap: onTap,

      ),
    );
  }
}