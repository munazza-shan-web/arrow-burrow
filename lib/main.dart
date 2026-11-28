import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_information.dart';
import 'levels.dart';
import 'puzzle.dart';

const ink = Color(0xff162720);
const panel = Color(0xff22392e);
const cream = Color(0xfff7ecd6);
const lime = Color(0xffd5ec91);
const moss = Color(0xffa8bca7);

void main() => runApp(const ArrowBurrow());

class ArrowBurrow extends StatelessWidget {
  const ArrowBurrow({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Arrow Burrow',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ink,
      colorScheme: ColorScheme.fromSeed(
        seedColor: lime,
        brightness: Brightness.dark,
        primary: lime,
        onPrimary: ink,
        surface: panel,
        onSurface: cream,
      ),
    ),
    home: const GameScreen(),
  );
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int level = 0;
  late Board board = puzzle.initial;
  final history = <Board>[];
  final cleared = <int>{};
  int? highlight;
  int? blocked;
  int? flying;
  int round = 0;
  String? message;

  Puzzle get puzzle => levels[level];
  bool get busy => flying != null;

  void load(int index) => setState(() {
    level = index;
    board = puzzle.initial;
    history.clear();
    highlight = blocked = flying = null;
    message = null;
    round++;
  });

  Future<void> launch(int cell) async {
    if (busy) return;
    final result = puzzle.launch(board, cell);
    if (result == null) {
      HapticFeedback.selectionClick();
      setState(() {
        blocked = cell;
        highlight = null;
        message = 'That path is blocked. Try another arrow.';
      });
      return;
    }
    setState(() {
      flying = cell;
      highlight = blocked = null;
      message = null;
    });
    final activeRound = round;
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted || activeRound != round) return;
    setState(() {
      history.add(board);
      board = result;
      flying = null;
      if (board.isEmpty) cleared.add(level);
    });
  }

  void undo() => setState(() {
    board = history.removeLast();
    highlight = blocked = null;
    message = null;
  });

  void showHint() {
    final next = puzzle.hint(board);
    setState(() {
      highlight = next;
      blocked = null;
      message = next == null
          ? 'No way out from here. Undo a move or restart.'
          : 'Launch the highlighted arrow.';
    });
  }

  Future<void> pickLevel() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose a level',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < levels.length; i++)
                    Tooltip(
                      message: levels[i].name,
                      child: ChoiceChip(
                        label: Text(
                          cleared.contains(i) ? '${i + 1} ✓' : '${i + 1}',
                        ),
                        selected: i == level,
                        onSelected: (_) => Navigator.pop(context, i),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted && selected != null && selected != level) load(selected);
  }

  String get moveSummary {
    final arrows = board.length;
    final moves = history.length;
    final arrowLabel = arrows == 1 ? 'arrow' : 'arrows';
    final moveLabel = moves == 1 ? 'move' : 'moves';
    return '$arrows $arrowLabel left  •  $moves $moveLabel';
  }

  String get instruction {
    if (message != null) return message!;
    if (board.isEmpty)
      return level == levels.length - 1
          ? 'You found the way out!'
          : 'Burrow cleared!';
    if (level == 0) return 'Tap an arrow to send it off the board.';
    if (level == 1)
      return 'Arrows beside the trail turn clockwise. Choose the order carefully.';
    return 'Clear every arrow. Rocks and other arrows can block the way.';
  }

  Widget buildBoard() => AspectRatio(
    aspectRatio: 1,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xff101f19),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xff3c5845)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final unit = constraints.maxWidth / puzzle.size;
            return ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                children: [
                  for (var cell = 0; cell < puzzle.size * puzzle.size; cell++)
                    Positioned(
                      left: (cell % puzzle.size) * unit + 3,
                      top: (cell ~/ puzzle.size) * unit + 3,
                      width: unit - 6,
                      height: unit - 6,
                      child: floorTile(cell, unit),
                    ),
                  for (final entry in board.entries)
                    arrowTile(entry.key, entry.value, unit),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget floorTile(int cell, double unit) {
    final rock = puzzle.symbol(cell) == '#';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: rock ? const Color(0xff4c4b42) : panel,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: rock
            ? Semantics(
                label: 'Rock',
                child: Icon(
                  Icons.terrain_rounded,
                  color: const Color(0xffc1ae8a),
                  size: unit * .43,
                ),
              )
            : Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Color(0xff4a6554),
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );
  }

  Widget arrowTile(int cell, int turns, double unit) {
    final direction = Direction.values[turns % 4];
    final isFlying = flying == cell;
    final isHint = highlight == cell;
    final offset = isFlying ? puzzle.size * unit : 0.0;
    final color = blocked == cell
        ? const Color(0xffffac88)
        : isHint
        ? const Color(0xffffd890)
        : lime;
    return AnimatedPositioned(
      key: ValueKey((round, cell)),
      duration: const Duration(milliseconds: 230),
      curve: Curves.easeInCubic,
      left: (cell % puzzle.size) * unit + 3 + offset * direction.dc,
      top: (cell ~/ puzzle.size) * unit + 3 + offset * direction.dr,
      width: unit - 6,
      height: unit - 6,
      child: Semantics(
        label:
            '${direction.label} arrow, row ${cell ~/ puzzle.size + 1}, column ${cell % puzzle.size + 1}${isHint ? ', hint' : ''}',
        button: true,
        enabled: !busy,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: busy ? null : () => launch(cell),
            child: Center(
              child: AnimatedRotation(
                turns: turns / 4,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.arrow_upward_rounded,
                  color: ink,
                  size: unit * .56,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset(
                  'assets/logo.png',
                  height: 86,
                  fit: BoxFit.contain,
                  semanticLabel: 'Arrow Burrow',
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LEVEL ${level + 1} / ${levels.length}',
                            style: const TextStyle(
                              color: moss,
                              fontSize: 11,
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            puzzle.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 23,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: busy ? null : pickLevel,
                      icon: const Icon(Icons.grid_view_rounded, size: 17),
                      label: const Text('Levels'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const InformationLinks(),
                const SizedBox(height: 8),
                buildBoard(),
                const SizedBox(height: 12),
                Text(
                  moveSummary,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: moss, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    instruction,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: cream),
                  ),
                ),
                const SizedBox(height: 12),
                if (board.isEmpty && level < levels.length - 1)
                  FilledButton.icon(
                    onPressed: () => load(level + 1),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Next level'),
                  ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: busy || history.isEmpty ? null : undo,
                      icon: const Icon(Icons.undo_rounded),
                      label: const Text('Undo'),
                    ),
                    TextButton.icon(
                      onPressed: busy ? null : () => load(level),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Restart'),
                    ),
                    TextButton.icon(
                      onPressed: busy || board.isEmpty ? null : showHint,
                      icon: const Icon(Icons.lightbulb_outline_rounded),
                      label: const Text('Hint'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
