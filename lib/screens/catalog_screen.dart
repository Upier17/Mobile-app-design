import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart'; // para acceder a MyAppState
import 'movie_detail_screen.dart';
import '../widgets/app_menu.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<MyAppState>();
    final movies = appState.movies;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Catálogo de Películas"),
        centerTitle: true,
        actions: const [
          AppMenu(),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (movies.isEmpty) {
            return const Center(
              child: Text(
                "Aún no hay películas...\nAgrega algunas desde el panel de Admin.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          // Determinar columnas según ancho
          int columns = 1;
          double cardHeight = 100;
          if (constraints.maxWidth >= 1200) {
            columns = 4;
            cardHeight = 250;
          } else if (constraints.maxWidth >= 800) {
            columns = 3;
            cardHeight = 220;
          } else if (constraints.maxWidth >= 600) {
            columns = 2;
            cardHeight = 180;
          }

          return Padding(
            padding: const EdgeInsets.all(14.0),
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: constraints.maxWidth >= 600 ? 2.5 : 3,
              ),
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MovieDetailScreen(movie: movie),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        // Imagen de la película
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                          child: movie["image"] != null && movie["image"] != ""
                              ? Image.network(
                                  movie["image"],
                                  width: cardHeight * 0.7,
                                  height: cardHeight,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: cardHeight * 0.7,
                                  height: cardHeight,
                                  color: Colors.grey[300],
                                  child: const Icon(
                                    Icons.movie_creation,
                                    size: 40,
                                    color: Colors.black54,
                                  ),
                                ),
                        ),
                        // Info
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  movie["title"],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "${movie["year"]} • ${movie["genre"] ?? 'Sin género'}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
