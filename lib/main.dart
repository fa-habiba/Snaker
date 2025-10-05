import 'package:flutter/material.dart';
import 'game_screen.dart'; // We will create this file next

void main() {
  runApp(const MyApp());
}

// Enum to define our difficulty levels
enum GameLevel { easy, medium, hard }

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snaker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomeScreen(),
    );
  }
}

// We are converting HomeScreen to a StatefulWidget to store the selected level
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Variable to hold the current difficulty level
  GameLevel _selectedLevel = GameLevel.easy;

  // Function to show the level selection dialog
  void _showLevelSelectionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select a Level'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                child: const Text('Easy'),
                onPressed: () {
                  setState(() {
                    _selectedLevel = GameLevel.easy;
                  });
                  Navigator.of(context).pop(); // Close the dialog
                },
              ),
              TextButton(
                child: const Text('Medium'),
                onPressed: () {
                  setState(() {
                    _selectedLevel = GameLevel.medium;
                  });
                  Navigator.of(context).pop();
                },
              ),
              TextButton(
                child: const Text('Hard'),
                onPressed: () {
                  setState(() {
                    _selectedLevel = GameLevel.hard;
                  });
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Function to get the text for the current level
  String getLevelText() {
    switch (_selectedLevel) {
      case GameLevel.easy:
        return 'Easy';
      case GameLevel.medium:
        return 'Medium';
      case GameLevel.hard:
        return 'Hard';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffE0F2F1),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Snaker',
              style: TextStyle(
                fontSize: 60.0,
                fontWeight: FontWeight.bold,
                color: Color(0xff00695C),
              ),
            ),
            const SizedBox(height: 80.0),

            // Play button now navigates to GameScreen
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GameScreen(level: _selectedLevel),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                textStyle: const TextStyle(fontSize: 24),
              ),
              child: const Text('Play'),
            ),
            const SizedBox(height: 20.0),

            // Level button now calls our dialog function
            ElevatedButton(
              onPressed: _showLevelSelectionDialog,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                textStyle: const TextStyle(fontSize: 24),
              ),
              child: Text('Level: ${getLevelText()}'),
            ),
            const SizedBox(height: 20.0),

            const Text(
              'High Score: 0',
              style: TextStyle(
                fontSize: 28.0,
                color: Color(0xff004D40),
              ),
            ),
          ],
        ),
      ),
    );
  }
}