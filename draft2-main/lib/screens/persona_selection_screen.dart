import 'dart:convert';
import 'dart:math';
import 'package:chat_ui_v2/providers/theme_provider.dart';
import 'package:chat_ui_v2/screens/edit_profile_screen.dart';
import 'package:chat_ui_v2/screens/login_screen.dart';
import 'package:chat_ui_v2/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_screen.dart';

class PersonaSelectionScreen extends StatefulWidget {
  const PersonaSelectionScreen({super.key});

  @override
  State<PersonaSelectionScreen> createState() => _PersonaSelectionScreenState();
}

class _PersonaSelectionScreenState extends State<PersonaSelectionScreen> {
  final AuthService _auth = AuthService();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _drawerSearchController = TextEditingController();

  List<Map<String, dynamic>> _allPersonas = [];
  List<Map<String, dynamic>> _filteredPersonas = [];
  List<Map<String, dynamic>> _filteredPersonasInDrawer = [];

  final List<IconData> _iconOptions = [
    Icons.person, Icons.work, Icons.school, Icons.favorite, Icons.home,
    Icons.star, Icons.lightbulb, Icons.build, Icons.anchor, Icons.pets,
    Icons.restaurant, Icons.spa, Icons.movie, Icons.music_note, Icons.directions_car,
    Icons.flight, Icons.local_hospital, Icons.shopping_cart, Icons.attach_money,
    Icons.bar_chart, Icons.camera_alt, Icons.chat, Icons.computer, Icons.security,
    Icons.album, Icons.audiotrack, Icons.beach_access, Icons.brush, Icons.cake,
    Icons.camera, Icons.color_lens, Icons.deck, Icons.directions_bike, Icons.eco,
    Icons.emoji_events, Icons.fastfood, Icons.fitness_center, Icons.flag, 
    Icons.free_breakfast, Icons.functions, Icons.games, Icons.gesture, 
    Icons.group, Icons.headset, Icons.highlight, Icons.history_edu, 
    Icons.icecream, Icons.image, Icons.king_bed, Icons.landscape, Icons.layers, 
    Icons.leaderboard, Icons.local_bar, Icons.local_cafe, Icons.local_dining, 
    Icons.local_florist, Icons.local_gas_station, Icons.local_grocery_store, 
    Icons.local_hotel, Icons.local_laundry_service, Icons.local_mall, 
    Icons.local_movies, Icons.local_offer, Icons.local_parking, 
    Icons.local_pharmacy, Icons.local_pizza, Icons.local_post_office, 
    Icons.local_see, Icons.local_shipping, Icons.local_taxi, Icons.location_city, 
    Icons.lock, Icons.login, Icons.logout, Icons.map, Icons.menu_book, 
    Icons.military_tech, Icons.mood, Icons.mouse, Icons.nature_people, 
    Icons.navigation, Icons.palette, Icons.panorama, Icons.pedal_bike, 
    Icons.people, Icons.person_add, Icons.phone, Icons.photo_album, 
    Icons.piano, Icons.pie_chart, Icons.place, Icons.pool, Icons.power, 
    Icons.public, Icons.push_pin, Icons.query_builder, Icons.ramen_dining, 
    Icons.receipt, Icons.recommend, Icons.remove_red_eye, Icons.replay, 
    Icons.run_circle, Icons.savings, Icons.science, Icons.search, 
    Icons.self_improvement, Icons.settings, Icons.share, Icons.shield, 
    Icons.shopping_bag, Icons.sms, Icons.sports_esports, Icons.stairs, 
    Icons.store, Icons.support, Icons.sync, Icons.tab, Icons.tag_faces, 
    Icons.terrain, Icons.thumb_up, Icons.timer, Icons.toys, Icons.train, 
    Icons.translate, Icons.trending_up, Icons.update, Icons.verified_user, 
    Icons.video_call, Icons.visibility, Icons.voice_chat, Icons.vpn_key, 
    Icons.warning, Icons.watch, Icons.wb_sunny, Icons.weekend, Icons.wifi
  ];

  @override
  void initState() {
    super.initState();
    _loadPersonas();
    _searchController.addListener(_filterPersonas);
    _drawerSearchController.addListener(_filterPersonasForDrawer);
  }

  Future<void> _loadPersonas() async {
    final prefs = await SharedPreferences.getInstance();
    final personasString = prefs.getString('allPersonas');
    if (personasString != null) {
      _allPersonas = (jsonDecode(personasString) as List).map((p) {
        IconData? icon;
        if (p['icon_codePoint'] != null) {
          icon = IconData(p['icon_codePoint'], fontFamily: p['icon_fontFamily']);
        }
        return {
          'name': p['name'],
          'icon': icon,
          'imageUrl': p['imageUrl'],
          'color': Color(p['color']),
          'isCustom': p['isCustom'] ?? false,
          'bubbleColor': p['bubbleColor'] != null ? Color(p['bubbleColor']) : null,
        };
      }).toList();
    } else {
      _allPersonas = [
        {'name': 'Math Teacher', 'icon': Icons.calculate, 'color': Colors.orange[200], 'isCustom': true, 'bubbleColor': null},
        {'name': 'English Teacher', 'icon': Icons.spellcheck, 'color': Colors.lightBlue[200], 'isCustom': true, 'bubbleColor': null},
        {'name': 'Lawyer', 'icon': Icons.gavel, 'color': Colors.brown[200], 'isCustom': true, 'bubbleColor': null},
        {'name': 'Doctor Consultant', 'icon': Icons.medical_services, 'color': Colors.red[200], 'isCustom': true, 'bubbleColor': null},
        {'name': 'Web Developer Expert', 'icon': Icons.code, 'color': Colors.purple[200], 'isCustom': true, 'bubbleColor': null},
      ];
    }
    setState(() {
      _filteredPersonas = _allPersonas;
      _filteredPersonasInDrawer = _allPersonas;
    });
  }

  Future<void> _savePersonas() async {
    final prefs = await SharedPreferences.getInstance();
    final personasToSave = _allPersonas.map((p) => {
      'name': p['name'],
      'color': (p['color'] as Color).value,
      'imageUrl': p['imageUrl'],
      'icon_codePoint': (p['icon'] as IconData?)?.codePoint,
      'icon_fontFamily': (p['icon'] as IconData?)?.fontFamily,
      'isCustom': p['isCustom'],
      'bubbleColor': (p['bubbleColor'] as Color?)?.value,
    }).toList();
    await prefs.setString('allPersonas', jsonEncode(personasToSave));
    _loadPersonas();
  }

  void _filterPersonas() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredPersonas = _allPersonas.where((p) => p['name'].toLowerCase().contains(query)).toList();
    });
  }

  void _filterPersonasForDrawer() {
    final query = _drawerSearchController.text.toLowerCase();
    setState(() {
      _filteredPersonasInDrawer = _allPersonas.where((p) => p['name'].toLowerCase().contains(query)).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _drawerSearchController.dispose();
    super.dispose();
  }

  void _navigateToEditProfile() {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
    ).then((_) => setState(() {}));
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  void _startChat(Map<String, dynamic> persona) {
    final index = _allPersonas.indexOf(persona);
    if (index != 0) {
      setState(() {
        _allPersonas.removeAt(index);
        _allPersonas.insert(0, persona);
        _savePersonas();
      });
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          persona: persona['name'] as String,
          bubbleColor: persona['bubbleColor'] as Color? ?? persona['color'] as Color?,
        ),
      ),
    ).then((bubbleColor) {
      if (bubbleColor != null) {
        final index = _allPersonas.indexWhere((p) => p['name'] == persona['name']);
        if (index != -1) {
          setState(() {
            _allPersonas[index]['bubbleColor'] = bubbleColor;
            _savePersonas();
          });
        }
      }
    });
  }

  void _showCreateOrEditPersonaDialog({Map<String, dynamic>? persona}) {
    final isEditing = persona != null;
    final TextEditingController nameController = TextEditingController(text: isEditing ? persona['name'] : '');
    final TextEditingController imageUrlController = TextEditingController(text: isEditing ? persona['imageUrl'] ?? '' : '');
    IconData? selectedIcon = isEditing ? (persona['icon'] as IconData?) : Icons.person;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Edit Persona' : 'Create New Persona'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(hintText: "Enter persona name"),
                    ),
                    TextField(
                      controller: imageUrlController,
                      decoration: const InputDecoration(hintText: "Enter image URL (optional)"),
                    ),
                    const SizedBox(height: 20),
                    const Text("Or select an icon:"),
                    SizedBox(
                      height: 200,
                      width: double.maxFinite,
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 4.0,
                          mainAxisSpacing: 4.0,
                        ),
                        itemCount: _iconOptions.length,
                        itemBuilder: (context, index) {
                          final icon = _iconOptions[index];
                          return IconButton(
                            icon: Icon(icon),
                            color: selectedIcon == icon ? Theme.of(context).colorScheme.secondary : null,
                            onPressed: () {
                              setDialogState(() {
                                selectedIcon = icon;
                                imageUrlController.clear();
                              });
                            },
                          );
                        },
                      ),
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      final newPersona = {
                        'name': nameController.text,
                        'color': isEditing ? persona!['color'] : Colors.primaries[Random().nextInt(Colors.primaries.length)],
                        'imageUrl': imageUrlController.text.isNotEmpty ? imageUrlController.text : null,
                        'icon': selectedIcon,
                        'isCustom': true,
                        'bubbleColor': isEditing ? persona!['bubbleColor'] : null,
                      };

                      if (isEditing) {
                        final index = _allPersonas.indexWhere((p) => p['name'] == persona!['name']);
                        if (index != -1) {
                          _allPersonas[index] = newPersona;
                        }
                      } else {
                        _allPersonas.add(newPersona);
                      }
                      _savePersonas();
                      Navigator.pop(context);
                    }
                  },
                  child: Text(isEditing ? 'Save' : 'Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showPersonaMenu(BuildContext context, Map<String, dynamic> persona) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _showCreateOrEditPersonaDialog(persona: persona);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmationDialog(persona);
              },
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(Map<String, dynamic> persona) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Persona'),
          content: Text("Are you sure you want to delete '${persona['name']}'?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                _allPersonas.removeWhere((p) => p['name'] == persona['name']);
                _savePersonas();
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Persona'),
        backgroundColor: Colors.teal[600],
      ),
      drawer: _buildDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search Personas...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                childAspectRatio: 1.0,
              ),
              itemCount: _filteredPersonas.length,
              itemBuilder: (context, index) {
                final persona = _filteredPersonas[index];
                Widget personaAvatar;
                if (persona['imageUrl'] != null && (persona['imageUrl'] as String).isNotEmpty) {
                  personaAvatar = CircleAvatar(
                    backgroundImage: NetworkImage(persona['imageUrl'] as String),
                    radius: 25.0,
                  );
                } else {
                  personaAvatar = Icon(persona['icon'] as IconData? ?? Icons.person, size: 50.0, color: Colors.teal[600]);
                }
                return Card(
                  elevation: 4.0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Stack(
                    children: [
                      InkWell(
                        onTap: () => _startChat(persona),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: personaAvatar,
                            ),
                            const SizedBox(height: 12.0),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(
                                persona['name'] as String,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showCreateOrEditPersonaDialog(persona: persona);
                            } else if (value == 'delete') {
                              _showDeleteConfirmationDialog(persona);
                            }
                          },
                          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                            const PopupMenuItem<String>(
                              value: 'edit',
                              child: Text('Edit'),
                            ),
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateOrEditPersonaDialog(),
        backgroundColor: Colors.teal[600],
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDrawer() {
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Drawer(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                accountName: Text(currentUser?.displayName ?? 'No Name'),
                accountEmail: Row(
                  children: [
                    Text(currentUser?.email ?? 'No Email'),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                      onPressed: _navigateToEditProfile,
                      tooltip: 'Edit Profile',
                    ),
                  ],
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundImage: currentUser?.photoURL != null ? NetworkImage(currentUser!.photoURL!) : null,
                  backgroundColor: Colors.white,
                  child: (currentUser?.photoURL == null)
                      ? Text(
                          currentUser?.email?.substring(0, 1).toUpperCase() ?? 'U',
                          style: TextStyle(fontSize: 40.0, color: Colors.teal[600]),
                        )
                      : null,
                ),
                decoration: BoxDecoration(color: Colors.teal[600]),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _drawerSearchController,
                  decoration: InputDecoration(
                    hintText: 'Search in Drawer...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: _filteredPersonasInDrawer.length,
                  itemBuilder: (context, index) {
                    final persona = _filteredPersonasInDrawer[index];
                    return ListTile(
                      key: ValueKey(persona['name']),
                      leading: Icon(persona['icon'] as IconData? ?? Icons.person, color: Colors.teal[600]),
                      title: Text(persona['name'] as String),
                      trailing: ReorderableDragStartListener(
                        index: index,
                        child: const Icon(Icons.drag_handle),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _startChat(persona);
                      },
                      onLongPress: () {
                        _showPersonaMenu(context, persona);
                      },
                    );
                  },
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) {
                        newIndex -= 1;
                      }
                      final item = _filteredPersonasInDrawer.removeAt(oldIndex);
                      _filteredPersonasInDrawer.insert(newIndex, item);

                      final allPersonasIndex = _allPersonas.indexOf(item);
                      if (allPersonasIndex != -1) {
                        final removed = _allPersonas.removeAt(allPersonasIndex);
                        _allPersonas.insert(newIndex, removed);
                      }

                      _savePersonas();
                    });
                  },
                ),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Dark Mode'),
                value: themeProvider.themeMode == ThemeMode.dark,
                onChanged: (value) {
                  Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
                },
                secondary: Icon(
                  themeProvider.themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: _logout,
              ),
            ],
          ),
        );
      },
    );
  }
}
