import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ← agregado
import '../main.dart'; // Para usar MyAppState
import '../widgets/app_menu.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final titleController = TextEditingController();
  final yearController = TextEditingController();
  final directorController = TextEditingController();
  final genreController = TextEditingController();
  final synopsisController = TextEditingController();
  final imageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    var appState = context.watch<MyAppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Panel de Administración"),
        actions: const [
          AppMenu(), 
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // FORMULARIO
            const Text(
              "Agregar película",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            _campo("Título", titleController),
            _campo("Año", yearController),
            _campo("Director", directorController),
            _campo("Género", genreController),
            _campo("Sinopsis", synopsisController),
            _campo("Imagen (URL)", imageController),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                if (titleController.text.isEmpty ||
                    yearController.text.isEmpty ||
                    imageController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Faltan datos obligatorios")),
                  );
                  return;
                }

                final movie = {
                  'title': titleController.text,
                  'year': yearController.text,
                  'director': directorController.text,
                  'genre': genreController.text,
                  'synopsis': synopsisController.text,
                  'image': imageController.text,
                };

                appState.addMovie(movie);

                titleController.clear();
                yearController.clear();
                directorController.clear();
                genreController.clear();
                synopsisController.clear();
                imageController.clear();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Película agregada")),
                );
              },
              child: const Text("Guardar"),
            ),

            const SizedBox(height: 30),

            const Divider(),

            const SizedBox(height: 10),

            const Text(
              "Películas registradas",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // LISTA
            Expanded(
              child: ListView.builder(
                itemCount: appState.movies.length,
                itemBuilder: (context, index) {
                  final movie = appState.movies[index];
                  return Card(
                    child: ListTile(
                      leading: movie['image'] != null &&
                              (movie['image'] as String).isNotEmpty
                          ? Image.network(
                              movie['image'],
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                          : const SizedBox(
                              width: 50,
                              height: 50,
                              child: Icon(Icons.movie),
                            ),
                      title: Text(movie['title'] ?? ''),
                      subtitle: Text(movie['year'] ?? ''),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      EditMovieScreen(movie: movie),
                                ),
                              );
                            },
                          ),

                          // 🗑️ BORRAR
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              appState.deleteMovie(movie['id']);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

// 🌙 PANTALLA DE EDICIÓN
class EditMovieScreen extends StatefulWidget {
  final Map<String, dynamic> movie;

  const EditMovieScreen({super.key, required this.movie});

  @override
  State<EditMovieScreen> createState() => _EditMovieScreenState();
}

class _EditMovieScreenState extends State<EditMovieScreen> {
  late TextEditingController titleCtrl;
  late TextEditingController yearCtrl;
  late TextEditingController directorCtrl;
  late TextEditingController genreCtrl;
  late TextEditingController synopsisCtrl;
  late TextEditingController imageCtrl;

  @override
  void initState() {
    super.initState();
    titleCtrl = TextEditingController(text: widget.movie['title']);
    yearCtrl = TextEditingController(text: widget.movie['year']);
    directorCtrl = TextEditingController(text: widget.movie['director']);
    genreCtrl = TextEditingController(text: widget.movie['genre']);
    synopsisCtrl = TextEditingController(text: widget.movie['synopsis']);
    imageCtrl = TextEditingController(text: widget.movie['image']);
  }

  @override
  Widget build(BuildContext context) {
    var appState = context.read<MyAppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Editar película"),
        actions: const [
          AppMenu(), // 🌟 Lo agregamos también aquí
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            _campo("Título", titleCtrl),
            _campo("Año", yearCtrl),
            _campo("Director", directorCtrl),
            _campo("Género", genreCtrl),
            _campo("Sinopsis", synopsisCtrl),
            _campo("Imagen (URL)", imageCtrl),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                final updatedMovie = {
                  'title': titleCtrl.text,
                  'year': yearCtrl.text,
                  'director': directorCtrl.text,
                  'genre': genreCtrl.text,
                  'synopsis': synopsisCtrl.text,
                  'image': imageCtrl.text,
                };

                await FirebaseFirestore.instance
                    .collection('movies')
                    .doc(widget.movie['id'])
                    .update(updatedMovie);

                await appState.loadMovies();

                if (mounted) Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Cambios guardados")),
                );
              },
              child: const Text("Guardar cambios"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
