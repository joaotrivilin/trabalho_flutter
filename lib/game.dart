import 'dart:collection';
import 'dart:math';
import 'package:flutter/material.dart';

enum HitType { none, hit, partial, miss }

typedef Letter = ({String char, HitType type});

class Game {
  Game() {
    resetGame();
  }

  late List<Word> _guesses;
  late Word _wordToGuess;

  UnmodifiableListView<Word> get guesses =>
      UnmodifiableListView(_guesses);

  int get activeIndex =>
      _guesses.indexWhere((w) => w.isEmpty);

  int get guessesRemaining =>
      activeIndex == -1 ? 0 : 5 - activeIndex;

  bool get didWin {
    final used = _guesses.where((w) => w.isNotEmpty).toList();
    if (used.isEmpty) return false;
    return used.last.every((l) => l.type == HitType.hit);
  }

  bool get didLose => guessesRemaining == 0 && !didWin;

  void resetGame() {
    _wordToGuess = Word.random();
    _guesses = List.generate(5, (_) => Word.empty());
  }

  Word guess(String input) {
    final result =
        Word.fromString(input).evaluate(_wordToGuess);

    final i = activeIndex;
    if (i != -1) _guesses[i] = result;

    return result;
  }
}

class Word with IterableMixin<Letter> {
  Word(this._letters);

  factory Word.empty() =>
      Word(List.generate(5, (_) => (char: "", type: HitType.none)));

  factory Word.fromString(String input) => Word(
        input
            .toLowerCase()
            .split('')
            .map((c) => (char: c, type: HitType.none))
            .toList(),
      );

  factory Word.random() {
    const sample = [
      "casa",
      "terra",
      "amigo",
      "piano",
      "tempo",
      "livro",
      "festa",
      "sonho",
      "nuvem",
      "jogar",
    ];

    return Word.fromString(
      sample[Random().nextInt(sample.length)],
    );
  }

  final List<Letter> _letters;

  bool get isEmpty =>
      _letters.every((l) => l.char.isEmpty);

  @override
  Iterator<Letter> get iterator => _letters.iterator;

  Letter operator [](int i) => _letters[i];

  void operator []=(int i, Letter value) {
    _letters[i] = value;
  }

  Word evaluate(Word target) {
    final result = Word.fromString(toString());

    for (int i = 0; i < 5; i++) {
      if (this[i].char == target[i].char) {
        result[i] =
            (char: this[i].char, type: HitType.hit);
      }
    }

    for (int i = 0; i < 5; i++) {
      if (result[i].type == HitType.hit) continue;

      bool found = false;

      for (int j = 0; j < 5; j++) {
        if (this[i].char == target[j].char &&
            result[j].type != HitType.hit) {
          found = true;
        }
      }

      result[i] = (
        char: this[i].char,
        type: found ? HitType.partial : HitType.miss
      );
    }

    return result;
  }

  @override
  String toString() =>
      _letters.map((e) => e.char).join();
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final Game game = Game();
  String currentInput = "";

  void addLetter(String l) {
    if (currentInput.length < 5) {
      setState(() => currentInput += l);
    }
  }

  void removeLetter() {
    if (currentInput.isNotEmpty) {
      setState(() {
        currentInput =
            currentInput.substring(0, currentInput.length - 1);
      });
    }
  }

  void submit() {
    if (currentInput.length != 5) return;

    setState(() {
      game.guess(currentInput);
      currentInput = "";
    });
  }

  Color getColor(HitType t) {
    switch (t) {
      case HitType.hit:
        return Colors.green;
      case HitType.partial:
        return Colors.orange;
      case HitType.miss:
        return Colors.grey.shade400;
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    final guesses = game.guesses;

    return Column(
      children: [
        const SizedBox(height: 20),

        const Text(
          "TERMO",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),

        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            setState(() {
              game.resetGame();
              currentInput = "";
            });
          },
        ),

        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (row) {
              final isActive = row == game.activeIndex;
              final word = guesses[row];

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (col) {
                  String char = "";
                  HitType type = HitType.none;

                  if (!word.isEmpty) {
                    char = word[col].char;
                    type = word[col].type;
                  } else if (isActive &&
                      col < currentInput.length) {
                    char = currentInput[col];
                  }

                  return AnimatedContainer(
                    duration:
                        const Duration(milliseconds: 250),
                    margin: const EdgeInsets.all(4),
                    width: 60,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: getColor(type),
                      border: Border.all(
                          color: Colors.black12),
                    ),
                    child: Text(
                      char.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  );
                }),
              );
            }),
          ),
        ),

        Keyboard(
          onKey: addLetter,
          onDelete: removeLetter,
          onEnter: submit,
        ),

        const SizedBox(height: 10),
      ],
    );
  }
}

class Keyboard extends StatelessWidget {
  const Keyboard({
    super.key,
    required this.onKey,
    required this.onDelete,
    required this.onEnter,
  });

  final Function(String) onKey;
  final VoidCallback onDelete;
  final VoidCallback onEnter;

  Widget buildKey(String l) => Padding(
        padding: const EdgeInsets.all(3),
        child: ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.grey.shade200,
    foregroundColor: Colors.black,
    padding: const EdgeInsets.all(14),
  ),
  onPressed: () => onKey(l),
  child: Text(l),
),
        );
      

  @override
  Widget build(BuildContext context) {
    const List<String> keyboardRows = [
  "QWERTYUIOP",
  "ASDFGHJKL",
  "ZXCVBNM"
];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: keyboardRows[0].split('').map(buildKey).toList(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: keyboardRows[1].split('').map(buildKey).toList(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: onEnter,
              child: const Text("ENTER"),
            ),
            ...keyboardRows[2].split('').map(buildKey),
            ElevatedButton(
              onPressed: onDelete,
              child: const Text("⌫"),
            ),
          ],
        ),
      ],
    );
  }
}