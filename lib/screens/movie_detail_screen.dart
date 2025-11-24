import 'package:flutter/material.dart';

class MovieDetailScreen extends StatelessWidget {
  final Map<String, dynamic> movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(movie["title"]),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen
            Center(
              child: movie["image"] != null && movie["image"] != ""
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        movie["image"],
                        height: 260,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Icon(Icons.movie,
                      size: 150, color: Colors.grey),
            ),

            const SizedBox(height: 20),

            // Título
            Text(
              movie["title"],
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // Año - Director - Género
            Text(
              "${movie["year"]} • ${movie["genre"]}",
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            Text(
              "Director: ${movie["director"]}",
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),

            const SizedBox(height: 25),

            // Sinopsis
            const Text(
              "Sinopsis",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              movie["synopsis"],
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
