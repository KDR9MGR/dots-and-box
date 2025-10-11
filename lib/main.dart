import 'package:flutter/material.dart';
import 'supabase_config.dart';
import 'screens/online_game_screen.dart';

// Game move class for undo functionality
class GameMove {
  final int row;
  final int col;
  final bool isHorizontal;
  final int player;
  final List<BoxCompletion> completedBoxes;

  GameMove({
    required this.row,
    required this.col,
    required this.isHorizontal,
    required this.player,
    required this.completedBoxes,
  });
}

class BoxCompletion {
  final int row;
  final int col;
  final int player;

  BoxCompletion({required this.row, required this.col, required this.player});
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const DotsAndBoxesApp());
}

class DotsAndBoxesApp extends StatelessWidget {
  const DotsAndBoxesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dots and Boxes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.light,
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'SF Pro Display',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      ),
      home: const MainMenuScreen(),
    );
  }
}

// Player model to store player information
class Player {
  final String name;
  final Color color;
  final String initial;
  int score;

  Player({required this.name, required this.color, this.score = 0})
    : initial = name.isNotEmpty ? name[0].toUpperCase() : 'P';
}

// Main Menu Screen
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667EEA), Color(0xFF764BA2), Color(0xFF6366F1)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Game Title Section
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'DOTS & BOXES',
                            style: Theme.of(context).textTheme.headlineLarge
                                ?.copyWith(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 2,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 20.0,
                                      color: Colors.black.withOpacity(0.3),
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Connect the dots, claim the boxes!',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  fontSize: 18,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const Spacer(flex: 2),

                // Game Mode Options
                Column(
                  children: [
                    _buildModernMenuButton(
                      context,
                      'Play Online',
                      Icons.wifi_rounded,
                      const Color(0xFF10B981),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const OnlineGameScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildModernMenuButton(
                      context,
                      'Play Offline',
                      Icons.offline_bolt_rounded,
                      const Color(0xFFF59E0B),
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PlayerCountScreen(),
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(flex: 3),

                // Footer
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Choose your preferred game mode',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernMenuButton(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return Container(
      width: double.infinity,
      height: 72,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 24, color: Colors.white),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 18,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Coming Soon!'),
          content: const Text(
            'Online multiplayer feature is coming soon. Stay tuned for updates!',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}

// Player Count Selection Screen
class PlayerCountScreen extends StatefulWidget {
  const PlayerCountScreen({super.key});

  @override
  State<PlayerCountScreen> createState() => _PlayerCountScreenState();
}

class _PlayerCountScreenState extends State<PlayerCountScreen> {
  int selectedGridSize = 4; // Default grid size (4x4 boxes)
  int selectedPlayerCount = 2; // Default player count

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667EEA), Color(0xFF764BA2), Color(0xFF6366F1)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Header with back button
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Game Setup',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Grid Size Selection
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Grid Size',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Choose your challenge level',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildGridSizeOption(
                            4,
                            'Classic',
                            '4×4 boxes',
                            Icons.grid_4x4,
                          ),
                          _buildGridSizeOption(
                            6,
                            'Medium',
                            '6×6 boxes',
                            Icons.grid_view,
                          ),
                          _buildGridSizeOption(
                            8,
                            'Large',
                            '8×8 boxes',
                            Icons.apps,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Player Count Selection
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Players',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'How many players will join?',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: [2, 4].map((count) {
                          return _buildModernPlayerCountButton(context, count);
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Start Game Button
                Container(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlayerSetupScreen(
                          playerCount: selectedPlayerCount,
                          gridSize: selectedGridSize,
                        ),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF6366F1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 8,
                    ),
                    child: Text(
                      'Start Game',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridSizeOption(
    int gridSize,
    String title,
    String subtitle,
    IconData icon,
  ) {
    bool isSelected = selectedGridSize == gridSize;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedGridSize = gridSize;
        });
      },
      child: Container(
        width: 140,
        height: 120,
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withOpacity(0.25)
              : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.white.withOpacity(0.8)
                : Colors.white.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: Colors.white),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernPlayerCountButton(BuildContext context, int count) {
    bool isSelected = selectedPlayerCount == count;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPlayerCount = count;
        });
      },
      child: Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withOpacity(0.25)
              : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? Colors.white.withOpacity(0.8)
                : Colors.white.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '$count',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Players',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Player Setup Screen
class PlayerSetupScreen extends StatefulWidget {
  final int playerCount;
  final int gridSize;

  const PlayerSetupScreen({
    super.key,
    required this.playerCount,
    required this.gridSize,
  });

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  List<TextEditingController> nameControllers = [];
  List<Color> selectedColors = [];

  final List<Color> availableColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
  ];

  @override
  void initState() {
    super.initState();
    // Initialize controllers and default colors
    for (int i = 0; i < widget.playerCount; i++) {
      nameControllers.add(TextEditingController(text: 'Player ${i + 1}'));
      selectedColors.add(availableColors[i % availableColors.length]);
    }
  }

  @override
  void dispose() {
    for (var controller in nameControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667EEA), Color(0xFF764BA2), Color(0xFF6366F1)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with back button and title
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Setup Players',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          Text(
                            '${widget.playerCount} players • ${widget.gridSize}×${widget.gridSize} grid',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white.withOpacity(0.8),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Players list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: widget.playerCount,
                  itemBuilder: (context, index) {
                    return _buildModernPlayerSetupCard(index);
                  },
                ),
              ),

              // Start Game Button
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _startGame,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF6366F1),
                      elevation: 8,
                      shadowColor: Colors.black.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.play_arrow_rounded, size: 28),
                        const SizedBox(width: 8),
                        const Text(
                          'START GAME',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernPlayerSetupCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Player header with avatar
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: selectedColors[index],
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: selectedColors[index].withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    nameControllers[index].text.isNotEmpty
                        ? nameControllers[index].text[0].toUpperCase()
                        : 'P',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Player ${index + 1}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Choose your identity',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Name input
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: TextField(
              controller: nameControllers[index],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                labelText: 'Enter your name',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                prefixIcon: Icon(
                  Icons.person_rounded,
                  color: Colors.white.withOpacity(0.7),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
              onChanged: (value) => setState(() {}),
            ),
          ),

          const SizedBox(height: 20),

          // Color selection
          Text(
            'Choose Your Color',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: availableColors.map((color) {
              bool isSelected = selectedColors[index] == color;
              bool isUsedByOther =
                  selectedColors.contains(color) &&
                  selectedColors.indexOf(color) != index;

              return GestureDetector(
                onTap: isUsedByOther
                    ? null
                    : () {
                        setState(() {
                          selectedColors[index] = color;
                        });
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                      width: isSelected ? 4 : 2,
                    ),
                    boxShadow: [
                      if (isSelected)
                        BoxShadow(
                          color: color.withOpacity(0.5),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                    ],
                  ),
                  child: isUsedByOther
                      ? const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 24,
                        )
                      : isSelected
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 24,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),

          if (isUsedByOther(index)) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.5),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: Colors.orange.shade300,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Some colors are already taken',
                    style: TextStyle(
                      color: Colors.orange.shade300,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool isUsedByOther(int currentIndex) {
    for (int i = 0; i < selectedColors.length; i++) {
      if (i != currentIndex) {
        for (int j = i + 1; j < selectedColors.length; j++) {
          if (j != currentIndex && selectedColors[i] == selectedColors[j]) {
            return true;
          }
        }
      }
    }
    return false;
  }

  void _startGame() {
    // Validate that all players have names
    for (int i = 0; i < widget.playerCount; i++) {
      if (nameControllers[i].text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please enter a name for Player ${i + 1}')),
        );
        return;
      }
    }

    // Create player list
    List<Player> players = [];
    for (int i = 0; i < widget.playerCount; i++) {
      players.add(
        Player(name: nameControllers[i].text.trim(), color: selectedColors[i]),
      );
    }

    // Navigate to game screen
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) =>
            GameScreen(players: players, gridSize: widget.gridSize),
      ),
      (route) => false,
    );
  }
}

// Enhanced Game Screen with multiplayer support
class GameScreen extends StatefulWidget {
  final List<Player> players;
  final int gridSize;

  const GameScreen({super.key, required this.players, required this.gridSize});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late int gridSize; // Dynamic grid size based on selection
  late int actualGridSize; // Grid size for boxes

  int currentPlayer = 0;
  late List<Player> players;

  // Grid state
  List<List<bool>> horizontalLines = [];
  List<List<bool>> verticalLines = [];
  List<List<int?>> boxOwners = []; // null = unclaimed, player index

  bool gameEnded = false;

  // Dot selection state
  Offset? selectedDot;

  // Undo functionality
  List<GameMove> moveHistory = [];

  // Turn indication
  bool showTurnIndicator = false;

  @override
  void initState() {
    super.initState();
    players = List.from(widget.players);
    // Initialize grid size from widget parameter
    actualGridSize = widget.gridSize; // This is the box grid size
    gridSize = actualGridSize + 1; // This is the dot grid size
    initializeGame();
  }

  void initializeGame() {
    // Initialize horizontal lines (actualGridSize+1 rows, actualGridSize columns)
    horizontalLines = List.generate(
      actualGridSize + 1,
      (i) => List.generate(actualGridSize, (j) => false),
    );

    // Initialize vertical lines (actualGridSize rows, actualGridSize+1 columns)
    verticalLines = List.generate(
      actualGridSize,
      (i) => List.generate(actualGridSize + 1, (j) => false),
    );

    // Initialize box owners
    boxOwners = List.generate(
      actualGridSize,
      (i) => List.generate(actualGridSize, (j) => null),
    );

    currentPlayer = 0;
    // Reset all player scores
    for (var player in players) {
      player.score = 0;
    }
    gameEnded = false;

    // Reset game state
    selectedDot = null;
    moveHistory.clear();
    showTurnIndicator = false;
  }

  void undoLastMove() {
    if (moveHistory.isEmpty || gameEnded) return;

    setState(() {
      GameMove lastMove = moveHistory.removeLast();

      // Remove the line
      if (lastMove.isHorizontal) {
        horizontalLines[lastMove.row][lastMove.col] = false;
      } else {
        verticalLines[lastMove.row][lastMove.col] = false;
      }

      // Undo completed boxes
      for (BoxCompletion box in lastMove.completedBoxes) {
        boxOwners[box.row][box.col] = -1;
        players[box.player].score--;
      }

      // Restore previous player
      currentPlayer = lastMove.player;

      // Clear selection
      selectedDot = null;

      // Reset game end state
      gameEnded = false;
    });
  }

  void drawHorizontalLine(int row, int col) {
    if (horizontalLines[row][col] || gameEnded) return;

    setState(() {
      horizontalLines[row][col] = true;

      // Award 10 points for drawing a line
      players[currentPlayer].score += 10;

      // Record completed boxes for undo
      List<BoxCompletion> completedBoxes = [];
      bool boxCompleted = checkForCompletedBoxes(
        row,
        col,
        true,
        completedBoxes,
      );

      // Record this move
      moveHistory.add(
        GameMove(
          row: row,
          col: col,
          isHorizontal: true,
          player: currentPlayer,
          completedBoxes: completedBoxes,
        ),
      );

      if (!boxCompleted) {
        currentPlayer =
            (currentPlayer + 1) % players.length; // Switch to next player
        _showTurnIndicator();
      }

      checkGameEnd();
    });
  }

  void drawVerticalLine(int row, int col) {
    if (verticalLines[row][col] || gameEnded) return;

    setState(() {
      verticalLines[row][col] = true;

      // Award 10 points for drawing a line
      players[currentPlayer].score += 10;

      // Record completed boxes for undo
      List<BoxCompletion> completedBoxes = [];
      bool boxCompleted = checkForCompletedBoxes(
        row,
        col,
        false,
        completedBoxes,
      );

      // Record this move
      moveHistory.add(
        GameMove(
          row: row,
          col: col,
          isHorizontal: false,
          player: currentPlayer,
          completedBoxes: completedBoxes,
        ),
      );

      if (!boxCompleted) {
        currentPlayer =
            (currentPlayer + 1) % players.length; // Switch to next player
        _showTurnIndicator();
      }

      checkGameEnd();
    });
  }

  void _showTurnIndicator() {
    setState(() {
      showTurnIndicator = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          showTurnIndicator = false;
        });
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _showFoulMessage(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.red, size: 28),
              SizedBox(width: 8),
              Text(
                'FOUL!',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          content: Text(message, style: TextStyle(fontSize: 16)),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: Colors.red, width: 2),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  bool checkForCompletedBoxes(
    int row,
    int col,
    bool isHorizontal, [
    List<BoxCompletion>? completedBoxes,
  ]) {
    bool anyBoxCompleted = false;

    if (isHorizontal) {
      // Check boxes above and below this horizontal line
      if (row > 0) {
        if (isBoxComplete(row - 1, col)) {
          boxOwners[row - 1][col] = currentPlayer;
          players[currentPlayer].score += 25; // 25 points for completing a box
          completedBoxes?.add(
            BoxCompletion(row: row - 1, col: col, player: currentPlayer),
          );
          anyBoxCompleted = true;
        }
      }
      if (row < actualGridSize) {
        if (isBoxComplete(row, col)) {
          boxOwners[row][col] = currentPlayer;
          players[currentPlayer].score += 25; // 25 points for completing a box
          completedBoxes?.add(
            BoxCompletion(row: row, col: col, player: currentPlayer),
          );
          anyBoxCompleted = true;
        }
      }
    } else {
      // Check boxes left and right of this vertical line
      if (col > 0) {
        if (isBoxComplete(row, col - 1)) {
          boxOwners[row][col - 1] = currentPlayer;
          players[currentPlayer].score += 25; // 25 points for completing a box
          completedBoxes?.add(
            BoxCompletion(row: row, col: col - 1, player: currentPlayer),
          );
          anyBoxCompleted = true;
        }
      }
      if (col < actualGridSize) {
        if (isBoxComplete(row, col)) {
          boxOwners[row][col] = currentPlayer;
          players[currentPlayer].score += 25; // 25 points for completing a box
          completedBoxes?.add(
            BoxCompletion(row: row, col: col, player: currentPlayer),
          );
          anyBoxCompleted = true;
        }
      }
    }

    return anyBoxCompleted;
  }

  bool isBoxComplete(int row, int col) {
    if (row < 0 || row >= actualGridSize || col < 0 || col >= actualGridSize) {
      return false;
    }

    return horizontalLines[row][col] && // top
        horizontalLines[row + 1][col] && // bottom
        verticalLines[row][col] && // left
        verticalLines[row][col + 1]; // right
  }

  void checkGameEnd() {
    int totalBoxes = actualGridSize * actualGridSize;
    int completedBoxes = 0;

    // Count actual completed boxes from boxOwners array
    for (int row = 0; row < actualGridSize; row++) {
      for (int col = 0; col < actualGridSize; col++) {
        if (boxOwners[row][col] != null) {
          completedBoxes++;
        }
      }
    }

    if (completedBoxes == totalBoxes) {
      gameEnded = true;
      // Show winner screen after a short delay
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _showWinnerScreen();
        }
      });
    }
  }

  void resetGame() {
    setState(() {
      initializeGame();
    });
  }

  String getWinner() {
    if (players.isEmpty) return "No players";

    int maxScore = players.map((p) => p.score).reduce((a, b) => a > b ? a : b);
    List<Player> winners = players.where((p) => p.score == maxScore).toList();

    if (winners.length == 1) {
      return winners.first.name;
    } else if (winners.length == players.length) {
      return "It's a tie!";
    } else {
      return "Tie between: ${winners.map((p) => p.name).join(', ')}";
    }
  }

  Map<int, int> getBoxesClaimed() {
    Map<int, int> boxesClaimed = {};

    // Initialize all players with 0 boxes
    for (int i = 0; i < players.length; i++) {
      boxesClaimed[i] = 0;
    }

    // Count boxes for each player
    for (int row = 0; row < actualGridSize; row++) {
      for (int col = 0; col < actualGridSize; col++) {
        if (boxOwners[row][col] != null) {
          boxesClaimed[boxOwners[row][col]!] =
              (boxesClaimed[boxOwners[row][col]!] ?? 0) + 1;
        }
      }
    }

    return boxesClaimed;
  }

  void _showWinnerScreen() {
    final boxesClaimed = getBoxesClaimed();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WinnerShowcaseScreen(
          players: players,
          boxesClaimed: boxesClaimed,
          onPlayAgain: () {
            Navigator.of(context).pop();
            resetGame();
          },
          onMainMenu: () {
            Navigator.of(context).pop();
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const PlayerCountScreen(),
              ),
              (route) => false,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667EEA), Color(0xFF764BA2), Color(0xFF6366F1)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Modern Header
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_rounded,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MainMenuScreen(),
                            ),
                            (route) => false,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Dots & Boxes',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 24,
                            ),
                      ),
                    ),
                  ],
                ),
              ),

              // Score and player info
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceEvenly,
                  spacing: 12,
                  runSpacing: 12,
                  children: players.asMap().entries.map((entry) {
                    int index = entry.key;
                    Player player = entry.value;
                    return _buildModernPlayerInfo(
                      player,
                      currentPlayer == index && !gameEnded,
                    );
                  }).toList(),
                ),
              ),

              // Game grid
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      child: CustomPaint(
                        painter: GameGridPainter(
                          horizontalLines: horizontalLines,
                          verticalLines: verticalLines,
                          boxOwners: boxOwners,
                          players: players,
                          onHorizontalLineTap: drawHorizontalLine,
                          onVerticalLineTap: drawVerticalLine,
                          actualGridSize: actualGridSize,
                          selectedDot: selectedDot,
                        ),
                        child: GestureDetector(
                          onTap: () {
                            // Handle taps on the grid - we'll use onTapDown for position
                          },
                          onTapDown: (details) {
                            // Handle taps on the grid
                            final RenderBox renderBox =
                                context.findRenderObject() as RenderBox;
                            final localPosition = renderBox.globalToLocal(
                              details.globalPosition,
                            );
                            handleGridTap(localPosition, renderBox.size);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Turn indicator and instructions
              if (!gameEnded)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: players[currentPlayer].color,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            "${players[currentPlayer].name}'s Turn",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        selectedDot == null
                            ? "Tap a dot to start drawing a line"
                            : "Tap an adjacent dot to complete the line",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (showTurnIndicator)
                        Container(
                          margin: const EdgeInsets.only(top: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: players[currentPlayer].color,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: players[currentPlayer].color.withOpacity(
                                  0.3,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Text(
                            "Turn switched!",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

              // Game controls
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildModernGameButton(
                          onPressed: moveHistory.isNotEmpty && !gameEnded
                              ? undoLastMove
                              : null,
                          icon: Icons.undo_rounded,
                          label: 'Undo',
                          color: const Color(0xFFF59E0B),
                        ),
                        _buildModernGameButton(
                          onPressed: resetGame,
                          icon: Icons.refresh_rounded,
                          label: 'New Game',
                          color: const Color(0xFF3B82F6),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernPlayerInfo(Player player, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.white.withOpacity(0.25)
            : Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive
              ? Colors.white.withOpacity(0.6)
              : Colors.white.withOpacity(0.3),
          width: isActive ? 2 : 1,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: Colors.white.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: player.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            player.name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Score: ${player.score}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernGameButton({
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  void handleGridTap(Offset localPosition, Size size) {
    if (gameEnded) return;

    // Use the same grid calculation logic as GameGridPainter for consistency
    final int gridDots = actualGridSize + 1; // Number of dots in each direction
    final double availableSize = size.width < size.height
        ? size.width
        : size.height;
    final double cellSize = availableSize / gridDots;
    final double totalGridSize = cellSize * (gridDots - 1); // Total grid size

    // Center the grid within the canvas (exact same as GameGridPainter)
    final double offsetX = (size.width - totalGridSize) / 2;
    final double offsetY = (size.height - totalGridSize) / 2;

    // Adjust tap position to account for grid centering
    final double x = localPosition.dx - offsetX;
    final double y = localPosition.dy - offsetY;

    // Enhanced coordinate calculation with sub-pixel precision
    final double preciseX = x / cellSize;
    final double preciseY = y / cellSize;
    
    // Calculate which dot was tapped with improved precision using proper rounding
    final int dotX = (preciseX + 0.5).floor();
    final int dotY = (preciseY + 0.5).floor();

    // Check if tap is close enough to a dot (using grid-relative coordinates)
    final double dotCenterX = dotX * cellSize;
    final double dotCenterY = dotY * cellSize;
    final double distance = ((x - dotCenterX) * (x - dotCenterX) + (y - dotCenterY) * (y - dotCenterY));

    // Enhanced adaptive tap radius based on grid size and screen density
    // Smaller radius for larger grids to prevent accidental taps
    final double baseTapRadius = cellSize * 0.4; // Base radius
    final double gridSizeMultiplier = actualGridSize <= 4 
        ? 1.0 
        : actualGridSize <= 6 
        ? 0.85 
        : 0.7; // Reduce radius for larger grids
    
    // Additional scaling based on cell size to maintain consistent feel
    final double cellSizeMultiplier = cellSize < 40 ? 0.8 : cellSize > 80 ? 1.2 : 1.0;
    
    final double dotTapRadius = baseTapRadius * gridSizeMultiplier * cellSizeMultiplier;

    if (distance > dotTapRadius * dotTapRadius) return; // Tap too far from dot

    // Ensure dot is within grid bounds (dots go from 0 to actualGridSize inclusive)
    if (dotX < 0 || dotX > actualGridSize || dotY < 0 || dotY > actualGridSize)
      return;

    final Offset tappedDot = Offset(dotX.toDouble(), dotY.toDouble());

    setState(() {
      if (selectedDot == null) {
        // First dot selection
        selectedDot = tappedDot;
        _showMessage("Dot selected! Tap an adjacent dot to draw a line.");
      } else if (selectedDot == tappedDot) {
        // FOUL: Same dot selected twice
        _showFoulMessage("Invalid move: Cannot select the same dot twice!");
        // Keep the dot selected to show the foul
      } else {
        // Second dot selection - try to draw line
        if (_canDrawLineBetweenDots(selectedDot!, tappedDot)) {
          _drawLineBetweenDots(selectedDot!, tappedDot);
          selectedDot = null; // Clear selection after successful line
        } else {
          // Invalid connection attempt
          _showFoulMessage(
            "Invalid move: Dots must be adjacent (horizontal or vertical only)!",
          );
          selectedDot = tappedDot; // Select the new dot instead
        }
      }
    });
  }

  bool _canDrawLineBetweenDots(Offset dot1, Offset dot2) {
    final int x1 = dot1.dx.toInt();
    final int y1 = dot1.dy.toInt();
    final int x2 = dot2.dx.toInt();
    final int y2 = dot2.dy.toInt();

    // Check if dots are adjacent (horizontal or vertical, no diagonal)
    final int deltaX = (x2 - x1).abs();
    final int deltaY = (y2 - y1).abs();

    return (deltaX == 1 && deltaY == 0) || (deltaX == 0 && deltaY == 1);
  }

  void _drawLineBetweenDots(Offset dot1, Offset dot2) {
    final int x1 = dot1.dx.toInt();
    final int y1 = dot1.dy.toInt();
    final int x2 = dot2.dx.toInt();
    final int y2 = dot2.dy.toInt();

    if (x1 == x2) {
      // Vertical line between dots
      final int row = [y1, y2].reduce((a, b) => a < b ? a : b);
      final int col = x1;
      // Ensure bounds are correct for vertical lines (actualGridSize rows, actualGridSize+1 columns)
      if (col >= 0 &&
          col <= actualGridSize &&
          row >= 0 &&
          row < actualGridSize) {
        // Check if line doesn't already exist before drawing
        if (!verticalLines[row][col]) {
          drawVerticalLine(row, col);
        }
      }
    } else if (y1 == y2) {
      // Horizontal line between dots
      final int row = y1;
      final int col = [x1, x2].reduce((a, b) => a < b ? a : b);
      // Ensure bounds are correct for horizontal lines (actualGridSize+1 rows, actualGridSize columns)
      if (row >= 0 &&
          row <= actualGridSize &&
          col >= 0 &&
          col < actualGridSize) {
        // Check if line doesn't already exist before drawing
        if (!horizontalLines[row][col]) {
          drawHorizontalLine(row, col);
        }
      }
    }
  }
}

class PlayerInfo extends StatelessWidget {
  final String name;
  final int score;
  final Color color;
  final bool isActive;

  const PlayerInfo({
    super.key,
    required this.name,
    required this.score,
    required this.color,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.2) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? color : Colors.grey,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text('Score: $score', style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}

class GameGridPainter extends CustomPainter {
  final List<List<bool>> horizontalLines;
  final List<List<bool>> verticalLines;
  final List<List<int?>> boxOwners;
  final List<Player> players;
  final Function(int, int) onHorizontalLineTap;
  final Function(int, int) onVerticalLineTap;
  final int actualGridSize;
  final Offset? selectedDot;

  GameGridPainter({
    required this.horizontalLines,
    required this.verticalLines,
    required this.boxOwners,
    required this.players,
    required this.onHorizontalLineTap,
    required this.onVerticalLineTap,
    required this.actualGridSize,
    this.selectedDot,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate grid dimensions and centering (exact same as handleGridTap)
    final int gridDots = actualGridSize + 1; // Number of dots in each direction
    final double availableSize = size.width < size.height
        ? size.width
        : size.height;
    final double cellSize = availableSize / gridDots;
    final double totalGridSize = cellSize * (gridDots - 1); // Total grid size

    // Center the grid within the canvas (exact same as handleGridTap)
    final double offsetX = (size.width - totalGridSize) / 2;
    final double offsetY = (size.height - totalGridSize) / 2;

    // Paint for dots
    final dotPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    // Calculate adaptive line widths based on grid size
    final double baseLineWidth = cellSize * 0.06; // Base line width relative to cell
    final double adaptiveLineWidth = (baseLineWidth < 2 ? 2 : baseLineWidth > 4 ? 4 : baseLineWidth);
    final double potentialLineWidth = adaptiveLineWidth * 0.7;

    // Paint for lines with adaptive width
    final linePaint = Paint()
      ..color = Colors.black
      ..strokeWidth = adaptiveLineWidth
      ..style = PaintingStyle.stroke;

    // Paint for potential lines (lighter) with adaptive width
    final potentialLinePaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = potentialLineWidth
      ..style = PaintingStyle.stroke;

    // Paint for selected dot - enhanced visibility
    final selectedDotPaint = Paint()
      ..color = Colors.orange
      ..style = PaintingStyle.fill;

    // Calculate adaptive stroke widths for visual elements
    final double adaptiveRingWidth = adaptiveLineWidth * 1.2;
    final double adaptiveOuterRingWidth = adaptiveLineWidth * 2.0;
    final double adaptiveValidConnectionLineWidth = adaptiveLineWidth * 1.8;

    final selectedDotRingPaint = Paint()
      ..color = Colors.orange
      ..strokeWidth = adaptiveRingWidth
      ..style = PaintingStyle.stroke;

    final selectedDotOuterRingPaint = Paint()
      ..color = Colors.orange.withOpacity(0.3)
      ..strokeWidth = adaptiveOuterRingWidth
      ..style = PaintingStyle.stroke;

    // Paint for valid connection dots - enhanced visibility
    final validConnectionDotPaint = Paint()
      ..color = Colors.lightGreen
      ..style = PaintingStyle.fill;

    final validConnectionRingPaint = Paint()
      ..color = Colors.green
      ..strokeWidth = adaptiveRingWidth
      ..style = PaintingStyle.stroke;

    // Paint for valid connection lines - enhanced visibility with adaptive width
    final validConnectionLinePaint = Paint()
      ..color = Colors.orange.withOpacity(0.7)
      ..strokeWidth = adaptiveValidConnectionLineWidth
      ..style = PaintingStyle.stroke;

    // Calculate adaptive dot sizes based on grid size and cell size
    final double baseDotSize = cellSize * 0.08; // Base dot size relative to cell
    final double normalDotRadius = (baseDotSize < 3 ? 3 : baseDotSize > 6 ? 6 : baseDotSize);
    final double selectedDotRadius = normalDotRadius * 1.8;
    final double selectedRingRadius = normalDotRadius * 2.2;
    final double selectedOuterRingRadius = normalDotRadius * 2.8;
    final double validConnectionDotRadius = normalDotRadius * 1.5;
    final double validConnectionRingRadius = normalDotRadius * 1.8;

    // Draw dots
    for (int i = 0; i <= actualGridSize; i++) {
      for (int j = 0; j <= actualGridSize; j++) {
        final double x = offsetX + j * cellSize;
        final double y = offsetY + i * cellSize;

        // Check if this is the selected dot
        bool isSelected =
            selectedDot != null &&
            selectedDot!.dx.toInt() == j &&
            selectedDot!.dy.toInt() == i;

        // Check if this is a valid connection from selected dot
        bool isValidConnection = false;
        if (selectedDot != null && !isSelected) {
          final int selectedX = selectedDot!.dx.toInt();
          final int selectedY = selectedDot!.dy.toInt();
          final int deltaX = (j - selectedX).abs();
          final int deltaY = (i - selectedY).abs();
          isValidConnection =
              (deltaX == 1 && deltaY == 0) || (deltaX == 0 && deltaY == 1);
        }

        if (isSelected) {
          // Draw selected dot with enhanced highlighting scaled to grid size
          canvas.drawCircle(Offset(x, y), selectedOuterRingRadius, selectedDotOuterRingPaint);
          canvas.drawCircle(Offset(x, y), selectedRingRadius, selectedDotRingPaint);
          canvas.drawCircle(Offset(x, y), selectedDotRadius, selectedDotPaint);
        } else if (isValidConnection) {
          // Draw valid connection dot with green highlight scaled to grid size
          canvas.drawCircle(Offset(x, y), validConnectionRingRadius, validConnectionRingPaint);
          canvas.drawCircle(Offset(x, y), validConnectionDotRadius, validConnectionDotPaint);
        } else {
          // Draw normal dot with adaptive size
          canvas.drawCircle(Offset(x, y), normalDotRadius, dotPaint);
        }
      }
    }

    // Note: Removed general potential line drawing to prevent confusion
    // Only specific potential lines are shown when a dot is selected

    // Draw potential lines (when a dot is selected)
    if (selectedDot != null) {
      final int selectedX = selectedDot!.dx.toInt();
      final int selectedY = selectedDot!.dy.toInt();

      // Draw potential horizontal lines to valid connections
      if (selectedX > 0) {
        // Check if line doesn't already exist
        bool lineExists = horizontalLines[selectedY][selectedX - 1];
        if (!lineExists) {
          canvas.drawLine(
            Offset(
              offsetX + (selectedX - 1) * cellSize,
              offsetY + selectedY * cellSize,
            ),
            Offset(
              offsetX + selectedX * cellSize,
              offsetY + selectedY * cellSize,
            ),
            validConnectionLinePaint,
          );
        }
      }
      if (selectedX < actualGridSize) {
        // Check if line doesn't already exist
        bool lineExists = horizontalLines[selectedY][selectedX];
        if (!lineExists) {
          canvas.drawLine(
            Offset(
              offsetX + selectedX * cellSize,
              offsetY + selectedY * cellSize,
            ),
            Offset(
              offsetX + (selectedX + 1) * cellSize,
              offsetY + selectedY * cellSize,
            ),
            validConnectionLinePaint,
          );
        }
      }

      // Draw potential vertical lines to valid connections
      if (selectedY > 0) {
        // Check if line doesn't already exist
        bool lineExists = verticalLines[selectedY - 1][selectedX];
        if (!lineExists) {
          canvas.drawLine(
            Offset(
              offsetX + selectedX * cellSize,
              offsetY + (selectedY - 1) * cellSize,
            ),
            Offset(
              offsetX + selectedX * cellSize,
              offsetY + selectedY * cellSize,
            ),
            validConnectionLinePaint,
          );
        }
      }
      if (selectedY < actualGridSize) {
        // Check if line doesn't already exist
        bool lineExists = verticalLines[selectedY][selectedX];
        if (!lineExists) {
          canvas.drawLine(
            Offset(
              offsetX + selectedX * cellSize,
              offsetY + selectedY * cellSize,
            ),
            Offset(
              offsetX + selectedX * cellSize,
              offsetY + (selectedY + 1) * cellSize,
            ),
            validConnectionLinePaint,
          );
        }
      }
    }

    // Calculate adaptive dot clearance based on dot size
    final double dotClearance = normalDotRadius + 1;

    // Draw actual horizontal lines with improved positioning
    for (int i = 0; i <= actualGridSize; i++) {
      for (int j = 0; j < actualGridSize; j++) {
        if (horizontalLines[i][j]) {
          final double startX = offsetX + j * cellSize + dotClearance;
          final double endX = offsetX + (j + 1) * cellSize - dotClearance;
          final double y = offsetY + i * cellSize;
          canvas.drawLine(Offset(startX, y), Offset(endX, y), linePaint);
        }
      }
    }

    // Draw actual vertical lines with improved positioning
    for (int i = 0; i < actualGridSize; i++) {
      for (int j = 0; j <= actualGridSize; j++) {
        if (verticalLines[i][j]) {
          final double x = offsetX + j * cellSize;
          final double startY = offsetY + i * cellSize + dotClearance;
          final double endY = offsetY + (i + 1) * cellSize - dotClearance;
          canvas.drawLine(Offset(x, startY), Offset(x, endY), linePaint);
        }
      }
    }

    // Draw completed boxes
    for (int i = 0; i < boxOwners.length; i++) {
      for (int j = 0; j < boxOwners.length; j++) {
        if (boxOwners[i][j] != null) {
          final playerIndex = boxOwners[i][j]!;
          final player = players[playerIndex];

          final boxPaint = Paint()
            ..color = player.color.withOpacity(0.3)
            ..style = PaintingStyle.fill;

          final double left = offsetX + j * cellSize + 8;
          final double top = offsetY + i * cellSize + 8;
          final double right = offsetX + (j + 1) * cellSize - 8;
          final double bottom = offsetY + (i + 1) * cellSize - 8;

          canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), boxPaint);

          // Draw player initial in the center of the box
          final textPainter = TextPainter(
            text: TextSpan(
              text: player.initial,
              style: TextStyle(
                color: player.color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            textDirection: TextDirection.ltr,
          );
          textPainter.layout();

          final double centerX = (left + right) / 2 - textPainter.width / 2;
          final double centerY = (top + bottom) / 2 - textPainter.height / 2;

          textPainter.paint(canvas, Offset(centerX, centerY));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Winner Showcase Screen
class WinnerShowcaseScreen extends StatelessWidget {
  final List<Player> players;
  final Map<int, int> boxesClaimed;
  final VoidCallback onPlayAgain;
  final VoidCallback onMainMenu;

  const WinnerShowcaseScreen({
    super.key,
    required this.players,
    required this.boxesClaimed,
    required this.onPlayAgain,
    required this.onMainMenu,
  });

  @override
  Widget build(BuildContext context) {
    // Sort players by score (highest first)
    List<MapEntry<int, Player>> sortedPlayers = players.asMap().entries.toList()
      ..sort((a, b) => b.value.score.compareTo(a.value.score));

    final winner = sortedPlayers.first.value;
    final winnerIndex = sortedPlayers.first.key;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade800,
              Colors.blue.shade800,
              Colors.indigo.shade900,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Trophy Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.amber, width: 2),
                ),
                child: Icon(Icons.emoji_events, size: 48, color: Colors.amber),
              ),
              const SizedBox(height: 16),

              // Game Over Title
              Text(
                'GAME OVER!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),

              // Winner Announcement
              Text(
                '🎉 ${winner.name} Wins! 🎉',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.amber,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Final Scores
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Final Scores',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...sortedPlayers.asMap().entries.map((entry) {
                      final rank = entry.key + 1;
                      final playerIndex = entry.value.key;
                      final player = entry.value.value;
                      final boxes = boxesClaimed[playerIndex] ?? 0;
                      final isWinner = rank == 1;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isWinner
                              ? Colors.amber.withOpacity(0.2)
                              : Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isWinner
                                ? Colors.amber.withOpacity(0.5)
                                : Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            // Rank
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isWinner ? Colors.amber : Colors.grey,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '$rank',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Player color indicator
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: player.color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Player info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    player.name,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    '$boxes boxes claimed',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Score
                            Text(
                              '${player.score}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: isWinner ? Colors.amber : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onMainMenu,
                      icon: const Icon(Icons.home),
                      label: const Text('Main Menu'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onPlayAgain,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Play Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
