import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

// Model classes for game data
class GameData {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String status;
  final int gridSize;
  final int currentPlayer;
  final String? winnerId;
  final String gameCode;
  final int maxPlayers;
  final String createdBy;

  GameData({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    required this.gridSize,
    required this.currentPlayer,
    this.winnerId,
    required this.gameCode,
    required this.maxPlayers,
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'status': status,
      'grid_size': gridSize,
      'current_player': currentPlayer,
      'winner_id': winnerId,
      'game_code': gameCode,
      'max_players': maxPlayers,
      'created_by': createdBy,
    };
  }

  factory GameData.fromMap(Map<String, dynamic> map) {
    return GameData(
      id: map['id'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      status: map['status'],
      gridSize: map['grid_size'],
      currentPlayer: map['current_player'],
      winnerId: map['winner_id'],
      gameCode: map['game_code'],
      maxPlayers: map['max_players'],
      createdBy: map['created_by'],
    );
  }
}

class GamePlayer {
  final String id;
  final String gameId;
  final String playerName;
  final String playerColor;
  final int playerIndex;
  final int score;
  final DateTime joinedAt;

  GamePlayer({
    required this.id,
    required this.gameId,
    required this.playerName,
    required this.playerColor,
    required this.playerIndex,
    required this.score,
    required this.joinedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'game_id': gameId,
      'player_name': playerName,
      'player_color': playerColor,
      'player_index': playerIndex,
      'score': score,
      'joined_at': joinedAt.toIso8601String(),
    };
  }

  factory GamePlayer.fromMap(Map<String, dynamic> map) {
    return GamePlayer(
      id: map['id'],
      gameId: map['game_id'],
      playerName: map['player_name'],
      playerColor: map['player_color'],
      playerIndex: map['player_index'],
      score: map['score'],
      joinedAt: DateTime.parse(map['joined_at']),
    );
  }
}

class OnlineGameMove {
  final String id;
  final String gameId;
  final int playerIndex;
  final String moveType;
  final int rowPosition;
  final int colPosition;
  final DateTime createdAt;
  final int moveNumber;

  OnlineGameMove({
    required this.id,
    required this.gameId,
    required this.playerIndex,
    required this.moveType,
    required this.rowPosition,
    required this.colPosition,
    required this.createdAt,
    required this.moveNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'game_id': gameId,
      'player_index': playerIndex,
      'move_type': moveType,
      'row_position': rowPosition,
      'col_position': colPosition,
      'created_at': createdAt.toIso8601String(),
      'move_number': moveNumber,
    };
  }

  factory OnlineGameMove.fromMap(Map<String, dynamic> map) {
    return OnlineGameMove(
      id: map['id'],
      gameId: map['game_id'],
      playerIndex: map['player_index'],
      moveType: map['move_type'],
      rowPosition: map['row_position'],
      colPosition: map['col_position'],
      createdAt: DateTime.parse(map['created_at']),
      moveNumber: map['move_number'],
    );
  }
}

class GameBox {
  final String id;
  final String gameId;
  final int rowPosition;
  final int colPosition;
  final int ownerPlayerIndex;
  final DateTime completedAt;

  GameBox({
    required this.id,
    required this.gameId,
    required this.rowPosition,
    required this.colPosition,
    required this.ownerPlayerIndex,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'game_id': gameId,
      'row_position': rowPosition,
      'col_position': colPosition,
      'owner_player_index': ownerPlayerIndex,
      'completed_at': completedAt.toIso8601String(),
    };
  }

  factory GameBox.fromMap(Map<String, dynamic> map) {
    return GameBox(
      id: map['id'],
      gameId: map['game_id'],
      rowPosition: map['row_position'],
      colPosition: map['col_position'],
      ownerPlayerIndex: map['owner_player_index'],
      completedAt: DateTime.parse(map['completed_at']),
    );
  }
}

class DatabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Create a new game
  Future<void> createGame(GameData gameData) async {
    try {
      await _supabase.from('games').insert(gameData.toMap());
    } catch (e) {
      throw Exception('Failed to create game: $e');
    }
  }

  // Get game by code
  Future<GameData?> getGameByCode(String gameCode) async {
    try {
      final response = await _supabase
          .from('games')
          .select()
          .eq('game_code', gameCode)
          .single();

      return GameData.fromMap(response);
    } catch (e) {
      return null;
    }
  }

  // Get game players
  Future<List<GamePlayer>> getGamePlayers(String gameId) async {
    try {
      final response = await _supabase
          .from('game_players')
          .select()
          .eq('game_id', gameId)
          .order('player_index');

      return response.map((data) => GamePlayer.fromMap(data)).toList();
    } catch (e) {
      throw Exception('Failed to get game players: $e');
    }
  }

  // Add a player to the game
  Future<void> addPlayer(GamePlayer player) async {
    try {
      await _supabase.from('game_players').insert(player.toMap());
    } catch (e) {
      throw Exception('Failed to add player: $e');
    }
  }

  // Add a move to the game
  Future<void> addMove(OnlineGameMove move) async {
    try {
      await _supabase.from('game_moves').insert(move.toMap());
    } catch (e) {
      throw Exception('Failed to add move: $e');
    }
  }

  // Get game moves
  Future<List<OnlineGameMove>> getGameMoves(String gameId) async {
    try {
      final response = await _supabase
          .from('game_moves')
          .select()
          .eq('game_id', gameId)
          .order('move_number');

      return response.map((data) => OnlineGameMove.fromMap(data)).toList();
    } catch (e) {
      throw Exception('Failed to get game moves: $e');
    }
  }

  // Add a completed box
  Future<void> addBox(GameBox box) async {
    try {
      await _supabase.from('game_boxes').insert(box.toMap());
    } catch (e) {
      throw Exception('Failed to add box: $e');
    }
  }

  // Update player score
  Future<void> updatePlayerScore(String gameId, int playerIndex, int newScore) async {
    try {
      await _supabase
          .from('game_players')
          .update({'score': newScore})
          .eq('game_id', gameId)
          .eq('player_index', playerIndex);
    } catch (e) {
      throw Exception('Failed to update player score: $e');
    }
  }

  // Update current player
  Future<void> updateCurrentPlayer(String gameId, int currentPlayer) async {
    try {
      await _supabase
          .from('games')
          .update({'current_player': currentPlayer})
          .eq('id', gameId);
    } catch (e) {
      throw Exception('Failed to update current player: $e');
    }
  }

  // Update game status
  Future<void> updateGameStatus(String gameId, String status) async {
    try {
      await _supabase
          .from('games')
          .update({'status': status})
          .eq('id', gameId);
    } catch (e) {
      throw Exception('Failed to update game status: $e');
    }
  }

  // Update game winner
  Future<void> updateGameWinner(String gameId, String winnerId) async {
    try {
      await _supabase
          .from('games')
          .update({'winner_id': winnerId})
          .eq('id', gameId);
    } catch (e) {
      throw Exception('Failed to update game winner: $e');
    }
  }

  // Get available games
  Future<List<GameData>> getAvailableGames() async {
    try {
      final response = await _supabase
          .from('games')
          .select()
          .eq('status', 'waiting')
          .order('created_at', ascending: false);

      return response.map((data) => GameData.fromMap(data)).toList();
    } catch (e) {
      throw Exception('Failed to get available games: $e');
    }
  }
}