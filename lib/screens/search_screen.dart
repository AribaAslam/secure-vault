import 'package:flutter/material.dart';
import '../main.dart';
import '../services/database_service.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'note_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String searchText = '';

  List<Map<String, dynamic>> results = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  // Load all saved notes
  Future<void> loadNotes() async {
    setState(() {
      isLoading = true;
    });

    try {
      final savedNotes = await DatabaseService.getNotes();

      if (!mounted) return;

      setState(() {
        results = savedNotes;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading notes: $e')),
      );
    }
  }

  // Search notes
  Future<void> searchNotes(String query) async {
    setState(() {
      searchText = query;
      isLoading = true;
    });

    try {
      final foundNotes = await DatabaseService.searchNotes(query);

      if (!mounted) return;

      setState(() {
        results = foundNotes;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Search error: $e')),
      );
    }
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
      if (searchText.isEmpty) {
        await loadNotes();
      } else {
        await searchNotes(searchText);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Search Vault',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              onChanged: searchNotes,
              decoration: InputDecoration(
                hintText: 'Search your notes...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: lightPurple,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(),
              )
                  : results.isEmpty
                  ? const Center(
                child: Text('No notes found'),
              )
                  : ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final note = results[index];

                  return Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const Icon(
                        Icons.lock_outline,
                        color: purple,
                      ),
                      title: Text(
                        note['title'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(note['category']),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                      ),
                      onTap: () => openNoteDetails(note),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: purple,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(),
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