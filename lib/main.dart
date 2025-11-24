import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';


// Screens
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MyAppState(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'MovieApp',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromARGB(255, 20, 20, 20),
          ),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

class MyAppState extends ChangeNotifier {
  final CollectionReference<Map<String, dynamic>> moviesRef =
      FirebaseFirestore.instance.collection('movies');

  List<Map<String, dynamic>> movies = [];
  bool isLoading = false;

  MyAppState() {
    loadMovies();
  }

  Future<void> loadMovies() async {
    try {
      isLoading = true;
      notifyListeners();

      final snapshot = await moviesRef.get();

      movies = snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }).toList();
    } catch (e) {
      debugPrint("Error loading movies: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMovie(Map<String, dynamic> movie) async {
    try {
      final doc = await moviesRef.add(movie);
      movies.add({...movie, 'id': doc.id});
      notifyListeners();
    } catch (e) {
      debugPrint("Error adding movie: $e");
    }
  }

  Future<void> deleteMovie(String id) async {
    try {
      await moviesRef.doc(id).delete();
      movies.removeWhere((m) => m['id'] == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting movie: $e");
    }
  }
}
