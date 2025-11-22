import 'package:flutter/material.dart';

class MemoryCard {
  final String path;
  bool isFaceUp;
  bool isMatchUp;

  MemoryCard({
    required this.path,
    this.isFaceUp = false,
    this.isMatchUp = false,
  });
}

List<String> imgs = [
  "lib/images/cat.jpg",
  "lib/images/dog.jpg",
  "lib/images/duck.jpg",
  "lib/images/hamster.jpg",
  "lib/images/ladybug.jpg",
  "lib/images/meerkat.jpg",
  "lib/images/parrot.jpg",
  "lib/images/squirrel.jpg",
];

List<MemoryCard> generateCards(int totalCards) {
  int pairs = totalCards ~/ 2;
  List<String> needed = imgs.take(pairs).toList();
  List<String> allImages = [...needed, ...needed];
  allImages.shuffle();
  return allImages.map((i) => MemoryCard(path: i)).toList();
}

class MemoryGamePage extends StatefulWidget {
  final int totalCards;

  const MemoryGamePage({super.key, required this.totalCards});

  @override
  _MemoryGamePageState createState() => _MemoryGamePageState();
}

class _MemoryGamePageState extends State<MemoryGamePage> {
  late List<MemoryCard> cards = [];
  int? firstCardIndex;
  bool wait = false;

  int get crossAxisCount => 4;

  @override
  void initState() {
    super.initState();
    cards = generateCards(widget.totalCards);
  }

  void restartGame() {
    setState(() {
      cards = generateCards(widget.totalCards);
      firstCardIndex = null;
      wait = false;
    });
  }

  Color getTileColor(int index) {
    return index % 2 == 0 ? Colors.green[300]! : Colors.purple[300]!;
  }

  void checkWin() {
    if (cards.every((c) => c.isMatchUp)) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("🎉 You won!"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                restartGame();
              },
              child: const Text("Play Again"),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Memory Game"),
        backgroundColor: Colors.teal,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: restartGame,
          ),
        ],
      ),
      body: Center(
        child: SizedBox(
          width: 400,
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: cards.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              MemoryCard card = cards[index];

              return GestureDetector(
                onTap: () {
                  if (wait || card.isFaceUp || card.isMatchUp) return;

                  setState(() => card.isFaceUp = true);

                  if (firstCardIndex == null) {
                    firstCardIndex = index;
                  } else {
                    wait = true;
                    MemoryCard first = cards[firstCardIndex!];

                    if (first.path == card.path) {
                      setState(() {
                        first.isMatchUp = true;
                        card.isMatchUp = true;
                      });
                      firstCardIndex = null;
                      wait = false;
                      checkWin();
                    } else {
                      Future.delayed(const Duration(milliseconds: 800), () {
                        setState(() {
                          first.isFaceUp = false;
                          card.isFaceUp = false;
                        });
                        firstCardIndex = null;
                        wait = false;
                      });
                    }
                  }
                },
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: card.isFaceUp || card.isMatchUp
                      ? Card(
                    key: ValueKey(card.path),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        card.path,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                      : Card(
                    key: ValueKey("back-$index"),
                    child: Container(
                      decoration: BoxDecoration(
                        color: getTileColor(index),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
