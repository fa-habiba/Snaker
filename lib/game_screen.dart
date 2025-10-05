import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'main.dart'; // Importing to use the GameLevel enum

class GameScreen extends StatefulWidget {
  final GameLevel level;

  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // Game settings
  static const int gridSize = 20;
  static const int totalSquares = gridSize * gridSize;

  // Game state variables
  List<int> snakePosition = [];
  int foodPosition = -1;
  var direction = 'down';
  bool isPlaying = false;
  int score = 0;
  Timer? gameTimer;
  
  // --- NEW: State variables for obstacles and pause ---
  List<int> obstacles = [];
  bool isPaused = false;
  // --- END NEW ---

  @override
  void initState() {
    super.initState();
    startGame();
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  int getGameSpeed() {
    // Speed increases with score
    // The base speed is set by the level
    int baseSpeed;
    switch (widget.level) {
      case GameLevel.easy:
        baseSpeed = 200;
        break;
      case GameLevel.medium:
        baseSpeed = 150;
        break;
      case GameLevel.hard:
        baseSpeed = 100;
        break;
    }
    // Decrease delay by 5ms for every 2 points, but don't go faster than 50ms
    return max(50, baseSpeed - (score ~/ 2 * 5));
  }

  void startGame() {
    // --- NEW: Generate obstacles based on level ---
    _generateObstacles();
    // --- END NEW ---

    snakePosition = [45, 65, 85, 105];
    direction = 'down';
    score = 0;
    isPlaying = true;
    isPaused = false; // Ensure game is not paused at the start
    generateFood();
    
    // Start the game loop
    gameTimer = Timer.periodic(Duration(milliseconds: getGameSpeed()), (Timer timer) {
      updateSnake();
      if (!isPlaying) {
        timer.cancel();
        _showGameOverDialog();
      }
    });
  }

  // --- NEW: Function to generate obstacles ---
  void _generateObstacles() {
    obstacles.clear();
    if (widget.level == GameLevel.medium) {
      // A vertical line in the middle
      for (int i = 4; i < 16; i++) {
        obstacles.add(i * gridSize + 9);
      }
    } else if (widget.level == GameLevel.hard) {
      // Two horizontal lines
      for (int i = 4; i < 16; i++) {
        obstacles.add(5 * gridSize + i); // Top line
        obstacles.add(14 * gridSize + i); // Bottom line
      }
    }
  }
  // --- END NEW ---

  void generateFood() {
    foodPosition = Random().nextInt(totalSquares);
    // --- NEW: Ensure food doesn't spawn on the snake OR obstacles ---
    while (snakePosition.contains(foodPosition) || obstacles.contains(foodPosition)) {
      foodPosition = Random().nextInt(totalSquares);
    }
    // --- END NEW ---
  }

  void updateSnake() {
    // --- NEW: Adjust game speed dynamically based on score ---
    if (score > 0 && score % 2 == 0) {
      gameTimer?.cancel();
      gameTimer = Timer.periodic(Duration(milliseconds: getGameSpeed()), (Timer timer) {
        updateSnake();
        if (!isPlaying) {
          timer.cancel();
          _showGameOverDialog();
        }
      });
    }
    // --- END NEW ---

    setState(() {
      int head = snakePosition.last;
      int newHead;

      switch (direction) {
        case 'down': newHead = head + gridSize; break;
        case 'up': newHead = head - gridSize; break;
        case 'right': newHead = head + 1; break;
        case 'left': newHead = head - 1; break;
        default: return;
      }

      if (newHead >= totalSquares ||
          newHead < 0 ||
          (direction == 'right' && newHead % gridSize == 0) ||
          (direction == 'left' && (newHead + 1) % gridSize == 0) ||
          snakePosition.contains(newHead) ||
          // --- NEW: Obstacle collision check ---
          obstacles.contains(newHead)
          // --- END NEW ---
      ) {
        isPlaying = false;
        return;
      }
      
      if (newHead == foodPosition) {
        score++;
        generateFood();
      } else {
        snakePosition.removeAt(0);
      }

      snakePosition.add(newHead);
    });
  }

  // --- NEW: Functions to handle pause and resume ---
  void _togglePause() {
    if (!isPlaying) return; // Can't pause if the game is over

    if (isPaused) {
      // Resume
      gameTimer = Timer.periodic(Duration(milliseconds: getGameSpeed()), (Timer timer) {
        updateSnake();
        if (!isPlaying) {
          timer.cancel();
          _showGameOverDialog();
        }
      });
    } else {
      // Pause
      gameTimer?.cancel();
    }

    setState(() {
      isPaused = !isPaused;
    });
  }
  // --- END NEW ---

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Game Over'),
          content: Text('Your score: $score'),
          actions: <Widget>[
            TextButton(
              child: const Text('Play Again'),
              onPressed: () {
                Navigator.of(context).pop();
                startGame();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff004D40), // Darker background for contrast
      appBar: AppBar(
        title: Text('Score: $score'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            gameTimer?.cancel();
            Navigator.pop(context);
          },
        ),
        // --- NEW: Pause button in AppBar ---
        actions: [
          IconButton(
            icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: _togglePause,
          )
        ],
        // --- END NEW ---
      ),
      body: Center(
        // --- NEW: Container for border ---
        child: Container(
          width: MediaQuery.of(context).size.width * 0.95,
          height: MediaQuery.of(context).size.width * 0.95,
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xff00695C), width: 4),
            borderRadius: BorderRadius.circular(8)
          ),
          child: GestureDetector(
        // --- END NEW ---
            onVerticalDragUpdate: (details) {
              if (direction != 'up' && details.delta.dy > 0) direction = 'down';
              else if (direction != 'down' && details.delta.dy < 0) direction = 'up';
            },
            onHorizontalDragUpdate: (details) {
              if (direction != 'left' && details.delta.dx > 0) direction = 'right';
              else if (direction != 'right' && details.delta.dx < 0) direction = 'left';
            },
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalSquares,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: gridSize,
              ),
              itemBuilder: (BuildContext context, int index) {
                if (snakePosition.contains(index)) {
                  return Container(color: Colors.blue[900], margin: const EdgeInsets.all(1));
                } else if (index == foodPosition) {
                  return Container(color: Colors.yellow, margin: const EdgeInsets.all(1));
                // --- NEW: Drawing the obstacles ---
                } else if (obstacles.contains(index)) {
                  return Container(color: Colors.grey[800], margin: const EdgeInsets.all(1));
                // --- END NEW ---
                } else {
                  // Using a transparent container for the background
                  return Container();
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}