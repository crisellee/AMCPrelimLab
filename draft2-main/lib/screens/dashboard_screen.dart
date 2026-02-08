import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Map<String, dynamic>> _allPersonas = [];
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
  }

  Future<void> _loadPersonas() async {
    final prefs = await SharedPreferences.getInstance();
    final personasString = prefs.getString('allPersonas');
    if (personasString != null) {
      setState(() {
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
      });
    }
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

                      setState(() {
                        if (isEditing) {
                          final index = _allPersonas.indexWhere((p) => p['name'] == persona!['name']);
                          if (index != -1) {
                            _allPersonas[index] = newPersona;
                          }
                        } else {
                          _allPersonas.add(newPersona);
                        }
                        _savePersonas();
                      });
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
    ).then((_) => _loadPersonas());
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
                setState(() {
                  _allPersonas.removeWhere((p) => p['name'] == persona['name']);
                  _savePersonas();
                });
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    ).then((_) => _loadPersonas());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.teal[600],
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
        itemCount: _allPersonas.length,
        itemBuilder: (context, index) {
          final persona = _allPersonas[index];
          return Card(
            key: ValueKey(persona['name']),
            elevation: 4.0,
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              leading: persona['imageUrl'] != null && (persona['imageUrl'] as String).isNotEmpty
                  ? CircleAvatar(
                      backgroundImage: NetworkImage(persona['imageUrl'] as String),
                    )
                  : Icon(persona['icon'] as IconData? ?? Icons.person, color: Colors.teal[600]),
              title: Text(persona['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: ReorderableDragStartListener(
                index: index,
                child: const Icon(Icons.drag_handle),
              ),
              onLongPress: () => _showPersonaMenu(context, persona),
            ),
          );
        },
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (newIndex > oldIndex) {
              newIndex -= 1;
            }
            final item = _allPersonas.removeAt(oldIndex);
            _allPersonas.insert(newIndex, item);
            _savePersonas();
          });
        },
      ),
    );
  }
}
