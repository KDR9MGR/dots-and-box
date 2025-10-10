import 'dart:async';
import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'database_service.dart';

class OnlineGameService {
  static final OnlineGameService _instance = OnlineGameService._internal();
  factory OnlineGameService() => _instance;
  OnlineGameService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;
  final DatabaseService _databaseService = DatabaseService();
  final Uuid _uuid = const Uuid();

  StreamSubscription? _gameSubscription;
  StreamSubscription? _movesSubscription;
  StreamSubscription? _playersSubscription;
  StreamSubscription? _boxesSubscription;

  // Game state callbacks
  Function(GameData)? onGameUpdated;
  Function(List<GamePlayer>)? onPlayersUpdated;
  Function(List<OnlineGameMove>)? onMovesUpdated;
  Function(List<GameBox>)? onBoxesUpdated;
  Function(String)? onError;

  // Create a new online game
  Future<String?> createGame({
    required String playerName,
    required String playerColor,
    int gridSize = 4,
    int maxPlayers = 2,
  }) async {
    try {
      final gameCode = _generateGameCode();
      
      final gameData = GameData(
        id: _uuid.v4(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'waiting',
        gridSize: gridSize,
        currentPlayer: 0,
        gameCode: gameCode,
        maxPlayers: maxPlayers,
        createdBy: _uuid.v4(), // In a real app, this would be the user's ID
      );

      // Create the game
      await _databaseService.createGame(gameData);

      // Add the creator as the first player
      final player = GamePlayer(
        id: _uuid.v4(),
        gameId: gameData.id,
        playerName: playerName,
        playerColor: playerColor,
        playerIndex: 0,
        score: 0,
        joinedAt: DateTime.now(),
      );

      await _databaseService.addPlayer(player);

      return gameCode;
    } catch (e) {
      onError?.call('Failed to create game: $e');
      return null;
    }
  }

  // Join an existing game
  Future<bool> joinGame({
    required String gameCode,
    required String playerName,
    required String playerColor,
  }) async {
    try {
      // Find the game by code
      final game = await _databaseService.getGameByCode(gameCode);
      if (game == null) {
        onError?.call('Game not found');
        return false;
      }

      if (game.status != 'waiting') {
        onError?.call('Game is not accepting new players');
        return false;
      }

      // Get current players
      final players = await _databaseService.getGamePlayers(game.id);
      if (players.length >= game.maxPlayers) {
        onError?.call('Game is full');
        return false;
      }

      // Add the new player
      final player = GamePlayer(
        id: _uuid.v4(),
        gameId: game.id,
        playerName: playerName,
        playerColor: playerColor,
        playerIndex: players.length,
        score: 0,
        joinedAt: DateTime.now(),
      );

      await _databaseService.addPlayer(player);

      // If we have enough players, start the game
      if (players.length + 1 >= 2) {
        await _databaseService.updateGameStatus(game.id, 'in_progress');
      }

      return true;
    } catch (e) {
      onError?.call('Failed to join game: $e');
      return false;
    }
  }

  // Subscribe to game updates
  Future<void> subscribeToGame(String gameId) async {
    try {
      // Subscribe to game updates
      _gameSubscription = _supabase
          .from('games')
          .stream(primaryKey: ['id'])
          .eq('id', gameId)
          .listen((data) {
            if (data.isNotEmpty) {
              final gameData = GameData.fromMap(data.first);
              onGameUpdated?.call(gameData);
            }
          });

      // Subscribe to players updates
      _playersSubscription = _supabase
          .from('game_players')
          .stream(primaryKey: ['id'])
          .eq('game_id', gameId)
          .order('player_index')
          .listen((data) {
            final players = data.map((item) => GamePlayer.fromMap(item)).toList();
            onPlayersUpdated?.call(players);
          });

      // Subscribe to moves updates
      _movesSubscription = _supabase
          .from('game_moves')
          .stream(primaryKey: ['id'])
          .eq('game_id', gameId)
          .order('move_number')
          .listen((data) {
            final moves = data.map((item) => OnlineGameMove.fromMap(item)).toList();
            onMovesUpdated?.call(moves);
          });

      // Subscribe to boxes updates
      _boxesSubscription = _supabase
          .from('game_boxes')
          .stream(primaryKey: ['id'])
          .eq('game_id', gameId)
          .listen((data) {
            final boxes = data.map((item) => GameBox.fromMap(item)).toList();
            onBoxesUpdated?.call(boxes);
          });

    } catch (e) {
      onError?.call('Failed to subscribe to game: $e');
    }
  }

  // Make a move in the game
  Future<bool> makeMove({
    required String gameId,
    required int playerIndex,
    required String moveType,
    required int row,
    required int col,
  }) async {
    try {
      // Get current move count
      final moves = await _databaseService.getGameMoves(gameId);
      final moveNumber = moves.length + 1;

      final move = OnlineGameMove(
        id: _uuid.v4(),
        gameId: gameId,
        playerIndex: playerIndex,
        moveType: moveType,
        rowPosition: row,
        colPosition: col,
        createdAt: DateTime.now(),
        moveNumber: moveNumber,
      );

      await _databaseService.addMove(move);
      return true;
    } catch (e) {
      onError?.call('Failed to make move: $e');
      return false;
    }
  }

  // Complete a box
  Future<bool> completeBox({
    required String gameId,
    required int row,
    required int col,
    required int ownerPlayerIndex,
  }) async {
    try {
      final box = GameBox(
        id: _uuid.v4(),
        gameId: gameId,
        rowPosition: row,
        colPosition: col,
        ownerPlayerIndex: ownerPlayerIndex,
        completedAt: DateTime.now(),
      );

      await _databaseService.addBox(box);
      return true;
    } catch (e) {
      onError?.call('Failed to complete box: $e');
      return false;
    }
  }

  // Update player score
  Future<bool> updatePlayerScore({
    required String gameId,
    required int playerIndex,
    required int newScore,
  }) async {
    try {
      await _databaseService.updatePlayerScore(gameId, playerIndex, newScore);
      return true;
    } catch (e) {
      onError?.call('Failed to update score: $e');
      return false;
    }
  }

  // Update current player turn
  Future<bool> updateCurrentPlayer({
    required String gameId,
    required int currentPlayer,
  }) async {
    try {
      await _databaseService.updateCurrentPlayer(gameId, currentPlayer);
      return true;
    } catch (e) {
      onError?.call('Failed to update current player: $e');
      return false;
    }
  }

  // End the game
  Future<bool> endGame({
    required String gameId,
    String? winnerId,
  }) async {
    try {
      await _databaseService.updateGameStatus(gameId, 'completed');
      if (winnerId != null) {
        await _databaseService.updateGameWinner(gameId, winnerId);
      }
      return true;
    } catch (e) {
      onError?.call('Failed to end game: $e');
      return false;
    }
  }

  // Get available games to join
  Future<List<GameData>> getAvailableGames() async {
    try {
      return await _databaseService.getAvailableGames();
    } catch (e) {
      onError?.call('Failed to get available games: $e');
      return [];
    }
  }

  // Disconnect from game
  void disconnect() {
    _gameSubscription?.cancel();
    _movesSubscription?.cancel();
    _playersSubscription?.cancel();
    _boxesSubscription?.cancel();
  }

  // Generate a random game code
  String _generateGameCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(Iterable.generate(
        6, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }

  // Dispose resources
  void dispose() {
    disconnect();
  }
}