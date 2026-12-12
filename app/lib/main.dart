import 'package:material_ui/material_ui.dart';
import 'package:smart_sort/smart_sort.dart';

import 'levels.dart';

void main() => runApp(const SmartSortApp());

const _background = Color(0xFFF7F5FF);
const _primary = Color(0xFF7864F5);
const _ink = Color(0xFF26243B);
const _ballColors = <String, Color>{
  'red': Color(0xFFFF647C),
  'blue': Color(0xFF4C9BFF),
  'yellow': Color(0xFFFFD45A),
  'green': Color(0xFF49D49D),
  'purple': Color(0xFFA47CFF),
  'orange': Color(0xFFFF925C),
};

class SmartSortApp extends StatelessWidget {
  const SmartSortApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Smart Sort',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: _primary),
          scaffoldBackgroundColor: _background,
          useMaterial3: true,
        ),
        home: const _GameScreen(),
      );
}

class _GameScreen extends StatefulWidget {
  const _GameScreen();

  @override
  State<_GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<_GameScreen> {
  int _levelIndex = 0;
  int? _selected;
  late GameSession _session = GameSession.start(levels[_levelIndex]);

  void _tapContainer(int index) {
    if (_selected == null) {
      if (_session.board.containers[index].isEmpty) return;
      setState(() => _selected = index);
      return;
    }
    final source = _selected!;
    setState(() => _selected = null);
    if (source == index) return;
    final next = _session.tryMove(Move(source, index));
    if (next == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Choose an empty tube or one with the same top color.'),
        duration: Duration(milliseconds: 1200),
      ));
      return;
    }
    setState(() => _session = next);
    if (next.board.isSolved) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showVictory());
    }
  }

  void _showVictory() {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Puzzle complete!'),
        content: Text('Solved in ${_session.moveCount} moves.'),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(context);
                _restart();
              },
              child: const Text('Replay')),
          FilledButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _levelIndex = (_levelIndex + 1) % levels.length;
                  _selected = null;
                  _session = GameSession.start(levels[_levelIndex]);
                });
              },
              child: const Text('Next puzzle')),
        ],
      ),
    );
  }

  void _restart() => setState(() {
        _selected = null;
        _session = _session.restart();
      });

  void _undo() {
    final previous = _session.undo();
    if (previous == null) return;
    setState(() {
      _selected = null;
      _session = previous;
    });
  }

  @override
  Widget build(BuildContext context) {
    final board = _session.board;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _background,
        title: const Text('Smart Sort',
            style: TextStyle(
              color: _ink,
              fontWeight: FontWeight.bold,
            )),
        centerTitle: true,
      ),
      body: SafeArea(
          child: Column(children: [
        const SizedBox(height: 16),
        Text('PUZZLE ${_levelIndex + 1} / ${levels.length}',
            style: const TextStyle(
                color: _primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 2)),
        const SizedBox(height: 8),
        Text('${_session.moveCount} moves',
            style: const TextStyle(color: _ink, fontSize: 18)),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text('Tap a tube, then tap where its top ball should go.',
              textAlign: TextAlign.center),
        ),
        Expanded(
            child: Center(
                child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 18,
            runSpacing: 22,
            children: [
              for (var i = 0; i < board.length; i++)
                _Tube(
                  balls: board.containers[i],
                  selected: _selected == i,
                  onTap: () => _tapContainer(i),
                )
            ],
          ),
        ))),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Row(children: [
            Expanded(
                child: OutlinedButton.icon(
              onPressed: _session.history.isEmpty ? null : _undo,
              icon: const Icon(Icons.undo),
              label: const Text('Undo'),
            )),
            const SizedBox(width: 12),
            Expanded(
                child: FilledButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Restart'),
            )),
          ]),
        ),
      ])),
    );
  }
}

class _Tube extends StatelessWidget {
  const _Tube(
      {required this.balls, required this.selected, required this.onTap});

  final List<String> balls;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Tube with ${balls.isEmpty ? 'no balls' : balls.join(', ')}',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 68,
            height: 210,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                  color: selected ? _primary : const Color(0xFFCCCAEB),
                  width: selected ? 4 : 2),
              boxShadow: [
                BoxShadow(
                  color: _primary.withValues(alpha: selected ? 0.25 : 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                )
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (final color in balls.reversed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Container(
                      width: 46,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _ballColors[color],
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 4,
                              offset: const Offset(0, 3))
                        ],
                      ),
                    ),
                  )
              ],
            ),
          ),
        ),
      );
}
