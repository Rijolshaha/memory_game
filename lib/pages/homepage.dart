import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Rasmlar (kamida 8 ta rasm bo‘lishi tavsiya qilinadi)
  List<String> allImages = [
    "assets/images/img.png",
    "assets/images/img_1.png",
    "assets/images/img_2.png",
    "assets/images/img_3.png",
    "assets/images/img_4.png",
    "assets/images/img_5.png",
    "assets/images/img_6.png",
    "assets/images/img_7.png",
  ];

  late List<String> gameData;
  List<bool> cardFlipped = [];
  List<bool> cardMatched = [];

  int? firstIndex;
  bool waiting = false;

  int level = 1;

  @override
  void initState() {
    super.initState();
    startLevel();
  }

  void startLevel() {
    int pairs = 4 + (level - 1) * 2; // Level 1: 4 juft, Level 2:6 juft
    List<String> levelImages = allImages.sublist(0, pairs);
    gameData = [...levelImages, ...levelImages];
    gameData.shuffle(Random());

    cardFlipped = List.generate(gameData.length, (_) => false);
    cardMatched = List.generate(gameData.length, (_) => false);
    firstIndex = null;
    waiting = false;

    setState(() {});
  }

  void onCardTap(int index) {
    if (waiting) return;
    if (cardFlipped[index] || cardMatched[index]) return;

    setState(() {
      cardFlipped[index] = true;
    });

    if (firstIndex == null) {
      firstIndex = index;
    } else {
      waiting = true;

      Future.delayed(Duration(milliseconds: 800), () {
        if (gameData[firstIndex!] == gameData[index]) {
          cardMatched[firstIndex!] = true;
          cardMatched[index] = true;
        } else {
          cardFlipped[firstIndex!] = false;
          cardFlipped[index] = false;
        }

        firstIndex = null;
        waiting = false;
        setState(() {});

        // Level tugadi yoki yo‘q tekshirish
        if (!cardMatched.contains(false)) {
          // Level tugadi
          Future.delayed(Duration(milliseconds: 300), () {
            showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) {
                  return AlertDialog(
                    title: Text("Level $level tugadi!"),
                    content: Text("Keyingi levelga o‘tasiz."),
                    actions: [
                      TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            level++;
                            startLevel();
                          },
                          child: Text("Keyingi Level"))
                    ],
                  );
                });
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigoAccent,
      appBar: AppBar(
        title: Text("Memory Game - Level $level"),
        backgroundColor: Colors.indigoAccent,
        foregroundColor: Colors.white,
      ),
      body: GridView.builder(
        padding: EdgeInsets.all(12),
        itemCount: gameData.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => onCardTap(index),
            child: Card(
              elevation: 12,
              shadowColor: Colors.black54,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              clipBehavior: Clip.antiAlias,
              child: AspectRatio(
                aspectRatio: 1,
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 400),
                  transitionBuilder: (widget, animation) {
                    final rotate =
                    Tween(begin: pi, end: 0.0).animate(animation);

                    return AnimatedBuilder(
                      animation: rotate,
                      child: widget,
                      builder: (context, child) {
                        double tilt =
                            ((rotate.value - pi / 2).abs() - pi / 2) / 200;

                        return Transform(
                          transform: Matrix4.rotationY(rotate.value)
                            ..setEntry(3, 0, tilt),
                          alignment: Alignment.center,
                          child: child,
                        );
                      },
                    );
                  },
                  child: cardFlipped[index] || cardMatched[index]
                      ? ClipRRect(
                    key: ValueKey(true),
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      gameData[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  )
                      : Container(
                    key: ValueKey(false),
                    decoration: BoxDecoration(
                      color: Colors.indigo,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.help_outline,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
