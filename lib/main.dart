import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const PauliGame());
}

class PauliGame extends StatelessWidget {
  const PauliGame({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const StartPage(),
      theme: ThemeData(primarySwatch: Colors.blue),
    );
  }
}

class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  int highScore = 0;
  int selectedTime = 600; // default 10 menit

  @override
  void initState() {
    super.initState();
    loadHighScore();
  }

  Future<void> loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      highScore = prefs.getInt('highscore') ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/logo.png', height: 120),
              const SizedBox(height: 20),
              const Text(
                "Pauli & Kraepelin Game",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Text("High Score: $highScore",
                  style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 20),
              DropdownButton<int>(
                value: selectedTime,
                items: const [
                  DropdownMenuItem(value: 600, child: Text("10 menit")),
                  DropdownMenuItem(value: 1800, child: Text("30 menit")),
                ],
                onChanged: (val) {
                  setState(() {
                    selectedTime = val!;
                  });
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => GamePage(duration: selectedTime)),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  child: Text("Mulai Aplikasi", style: TextStyle(fontSize: 20)),
                ),
              ),
              const SizedBox(height: 15),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HowToPlayPage()),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  child: Text("Cara Main", style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GamePage extends StatefulWidget {
  final int duration;
  const GamePage({super.key, required this.duration});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late int timeLeft;
  late Timer timer;
  int num1 = 1;
  int num2 = 1;
  int correctAnswer = 0;
  int correct = 0;
  int total = 0;
  final random = Random();

  @override
  void initState() {
    super.initState();
    timeLeft = widget.duration;
    startTimer();
    generateQuestion();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        timeLeft--;
        if (timeLeft <= 0) {
          timer.cancel();
          endGame();
        }
      });
    });
  }

  void generateQuestion() {
    num1 = random.nextInt(9) + 1; // soal hanya 1-9
    num2 = random.nextInt(9) + 1;
    correctAnswer = (num1 + num2) % 10; // aturan Pauli
  }

  void checkAnswer(int answer) {
    setState(() {
      total++;
      if (answer == correctAnswer) correct++;
      generateQuestion();
    });
  }

  void endGame() async {
    final prefs = await SharedPreferences.getInstance();
    int highScore = prefs.getInt('highscore') ?? 0;
    if (correct > highScore) {
      await prefs.setInt('highscore', correct);
    }
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPage(correct: correct, total: total),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Sisa Waktu: ${formatTime(timeLeft)}",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            Text(
              "$num1        $num2",
              style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(
                10,
                    (i) => ElevatedButton(
                  onPressed: () => checkAnswer(i),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(20),
                      minimumSize: const Size(70, 70)),
                  child: Text("$i", style: const TextStyle(fontSize: 24)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text("Benar: $correct | Total: $total",
                style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.w500))
          ],
        ),
      ),
    );
  }

  String formatTime(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }
}

class ResultPage extends StatelessWidget {
  final int correct;
  final int total;
  const ResultPage({super.key, required this.correct, required this.total});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Hasil Akhir",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Text("Benar: $correct dari $total soal",
                  style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const StartPage()),
                        (route) => false,
                  );
                },
                child: const Text("Main Lagi", style: TextStyle(fontSize: 20)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HowToPlayPage extends StatelessWidget {
  const HowToPlayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Cara Main")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                "Cara Main Tes Pauli & Kraepelin:",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 15),
              Text(
                "1. Pilih durasi permainan (10 menit atau 30 menit).\n\n"
                    "2. Tekan tombol 'Mulai Aplikasi' untuk memulai tes.\n\n"
                    "3. Setiap soal akan menampilkan dua angka acak 1-9.\n\n"
                    "4. Hitung jumlahnya dan masukkan hasil MOD 10.\n"
                    "   Contoh: 7 + 5 = 12 → jawaban 2.\n\n"
                    "5. Jawaban tidak langsung menunjukkan benar/salah.\n\n"
                    "6. Setelah waktu habis, skor akan muncul berapa jawaban benar dari total soal.\n\n"
                    "7. Cobalah untuk memecahkan rekor High Score Anda!",
                style: TextStyle(fontSize: 18, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
