import 'package:shared_preferences/shared_preferences.dart';

class ScoreService {
  ScoreService._();
  static final instance = ScoreService._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  String _key(String gameId) => 'best_$gameId';

  Future<int> best(String gameId) async {
    await init();
    return _prefs!.getInt(_key(gameId)) ?? 0;
  }

  Future<void> saveBest(String gameId, int score) async {
    await init();
    final current = _prefs!.getInt(_key(gameId)) ?? 0;
    if (score > current) {
      await _prefs!.setInt(_key(gameId), score);
    }
  }

  Future<int> totalBest() async {
    await init();
    const ids = [
      'snake', 'flappy', '2048', 'pop_it', 'memory',
      'color', 'dino', 'brick', 'tic_tac_toe',
    ];
    var sum = 0;
    for (final id in ids) {
      sum += _prefs!.getInt(_key(id)) ?? 0;
    }
    return sum;
  }
}
