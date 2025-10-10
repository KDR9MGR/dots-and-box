import 'package:flutter/material.dart';
import '../services/online_game_service.dart';
import '../services/database_service.dart';

class OnlineGameScreen extends StatefulWidget {
  const OnlineGameScreen({super.key});

  @override
  State<OnlineGameScreen> createState() => _OnlineGameScreenState();
}

class _OnlineGameScreenState extends State<OnlineGameScreen> {
  final OnlineGameService _gameService = OnlineGameService();
  final TextEditingController _playerNameController = TextEditingController();
  final TextEditingController _gameCodeController = TextEditingController();
  
  String? _currentGameCode;
  String? _currentGameId;
  List<GamePlayer> _players = [];
  GameData? _currentGame;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _setupGameServiceCallbacks();
  }

  void _setupGameServiceCallbacks() {
    _gameService.onGameUpdated = (game) {
      setState(() {
        _currentGame = game;
      });
    };

    _gameService.onPlayersUpdated = (players) {
      setState(() {
        _players = players;
      });
    };

    _gameService.onError = (error) {
      setState(() {
        _errorMessage = error;
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    };
  }

  Future<void> _createGame() async {
    if (_playerNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final gameCode = await _gameService.createGame(
      playerName: _playerNameController.text.trim(),
      playerColor: 'blue',
      gridSize: 4,
      maxPlayers: 2,
    );

    if (gameCode != null) {
      setState(() {
        _currentGameCode = gameCode;
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Game created! Code: $gameCode')),
      );
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _joinGame() async {
    if (_playerNameController.text.trim().isEmpty || 
        _gameCodeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name and game code')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final success = await _gameService.joinGame(
      gameCode: _gameCodeController.text.trim().toUpperCase(),
      playerName: _playerNameController.text.trim(),
      playerColor: 'red',
    );

    if (success) {
      setState(() {
        _currentGameCode = _gameCodeController.text.trim().toUpperCase();
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Successfully joined game!')),
      );
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _gameService.dispose();
    _playerNameController.dispose();
    _gameCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Online Dots & Boxes'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Player name input
            TextField(
              controller: _playerNameController,
              decoration: const InputDecoration(
                labelText: 'Your Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),

            // Current game info
            if (_currentGameCode != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Game Code: $_currentGameCode',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      if (_currentGame != null) ...[
                        Text('Status: ${_currentGame!.status}'),
                        Text('Grid Size: ${_currentGame!.gridSize}x${_currentGame!.gridSize}'),
                        Text('Max Players: ${_currentGame!.maxPlayers}'),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        'Players (${_players.length}):',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      ..._players.map((player) => Padding(
                        padding: const EdgeInsets.only(left: 16.0),
                        child: Text('• ${player.playerName} (${player.playerColor})'),
                      )),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Game actions
            if (_currentGameCode == null) ...[
              // Create game button
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _createGame,
                icon: const Icon(Icons.add),
                label: const Text('Create New Game'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
              const SizedBox(height: 16),

              // Join game section
              const Text(
                'Or join an existing game:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _gameCodeController,
                decoration: const InputDecoration(
                  labelText: 'Game Code',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.code),
                ),
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _joinGame,
                icon: const Icon(Icons.login),
                label: const Text('Join Game'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ] else ...[
              // Game is active - show game controls
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Navigate to actual game screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Game screen coming soon!')),
                  );
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Playing'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _currentGameCode = null;
                    _currentGameId = null;
                    _currentGame = null;
                    _players.clear();
                    _gameCodeController.clear();
                  });
                  _gameService.disconnect();
                },
                icon: const Icon(Icons.exit_to_app),
                label: const Text('Leave Game'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ],

            // Loading indicator
            if (_isLoading) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],

            // Error message
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.red.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade800),
                  ),
                ),
              ),
            ],

            const Spacer(),

            // Instructions
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to play online:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text('1. Enter your name'),
                    const Text('2. Create a new game or join with a game code'),
                    const Text('3. Wait for other players to join'),
                    const Text('4. Start playing when ready!'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}