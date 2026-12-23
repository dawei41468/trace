import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/daily_puzzle.dart';
import '../data/daily_share.dart';
import '../data/levels.dart';
import '../data/worlds.dart';
import '../models/game_state.dart';
import '../models/level.dart';
import '../models/move_result.dart';
import '../providers/daily_provider.dart';
import '../providers/game_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/settings_provider.dart';
import '../theme.dart';
import '../widgets/campaign_complete_card.dart';
import '../widgets/game_controls.dart';
import '../widgets/ghost_demo_overlay.dart';
import '../widgets/star_hint_button.dart';
import '../widgets/star_rating.dart';
import '../widgets/trace_grid.dart';
import '../widgets/tutorial_hint.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, this.levelId, this.isDaily = false});

  final int? levelId;
  final bool isDaily;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _handledWin = false;
  bool _ghostDemoActive = false;
  bool _preparedVisit = false;
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _pulseAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.045), weight: 45),
          TweenSequenceItem(tween: Tween(begin: 1.045, end: 1.0), weight: 55),
        ]).animate(
          CurvedAnimation(parent: _pulseController, curve: Curves.easeOutCubic),
        );
    _pulseController.addListener(() {
      if (mounted) setState(() {});
    });
    _scheduleSyncLevel();
  }

  @override
  void didUpdateWidget(covariant GameScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.levelId != widget.levelId ||
        oldWidget.isDaily != widget.isDaily) {
      _handledWin = false;
      _ghostDemoActive = false;
      _preparedVisit = false;
      _pulseController.reset();
      _scheduleSyncLevel();
    }
  }

  void _scheduleSyncLevel() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) return;
      _syncLevel();
    });
  }

  Level? _resolvedLevel() {
    if (widget.isDaily) {
      return ref.read(dailyLevelProvider).asData?.value;
    }
    final progress = ref.read(progressProvider);
    final id = widget.levelId ?? progress.lastPlayed;
    return levelById(id);
  }

  void _syncLevel() {
    final level = _resolvedLevel();
    if (level == null) return;

    if (!widget.isDaily) {
      ref.read(progressProvider.notifier).setLastPlayed(level.id);
    }

    _prepareVisit(level);
  }

  void _prepareVisit(Level level) {
    if (_preparedVisit) return;
    _preparedVisit = true;
    final game = ref.read(gameProvider(level));
    if (!game.isWon) return;
    ref.read(gameProvider(level).notifier).reset();
    _handledWin = false;
    _pulseController.reset();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _haptic(void Function() feedback) {
    if (ref.read(settingsProvider).hapticsEnabled) {
      feedback();
    }
  }

  void _handleMove(MoveResult result) {
    switch (result) {
      case MoveResult.extended:
        _haptic(HapticFeedback.selectionClick);
        if (ref.read(settingsProvider).soundEnabled) {
          _audioPlayer.play(AssetSource('sounds/tap.wav'));
        }
        if (!widget.isDaily) _dismissTutorialIfNeeded();
      case MoveResult.backtracked:
        _haptic(HapticFeedback.selectionClick);
        if (ref.read(settingsProvider).soundEnabled) {
          _audioPlayer.play(AssetSource('sounds/backtrack.wav'));
        }
        if (!widget.isDaily) _dismissTutorialIfNeeded();
      case MoveResult.rejected:
        _haptic(HapticFeedback.lightImpact);
      case MoveResult.none:
        break;
    }
  }

  void _dismissTutorialIfNeeded() {
    if (!ref.read(progressProvider).tutorialDismissed) {
      ref.read(progressProvider.notifier).dismissTutorial();
    }
  }

  Future<void> _confirmReset() async {
    final level = _resolvedLevel();
    if (level == null) return;
    final palette = context.trace;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset path?'),
        content: const Text('Clear your current path and start over.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Reset', style: TextStyle(color: palette.accent)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _replay(level);
    }
  }

  void _replay(Level level) {
    ref.read(gameProvider(level).notifier).reset();
    _handledWin = false;
    _pulseController.reset();
  }

  Future<void> _copyDailyResult(int stars) async {
    final today = ref.read(todayDateProvider);
    await Clipboard.setData(ClipboardData(text: dailyShareText(today, stars)));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Result copied'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  bool _isWorldEnd(int levelId) =>
      levelId == 10 || levelId == 20 || levelId == 30;

  String? _worldCompleteMessage(int levelId) {
    if (!_isWorldEnd(levelId)) return null;
    final world = worldForLevel(levelId);
    return world == null ? null : '${world.title} complete!';
  }

  Future<void> _onWin(Level level, GameState gameState) async {
    if (_handledWin) return;
    _handledWin = true;

    if (widget.isDaily) {
      final today = ref.read(todayDateProvider);
      await ref
          .read(progressProvider.notifier)
          .recordDailyStars(today, gameState.starsEarned);
    } else {
      await ref
          .read(progressProvider.notifier)
          .recordStars(level.id, gameState.starsEarned);
      final nextId = level.id + 1;
      if (nextId <= kLevels.length) {
        await ref.read(progressProvider.notifier).unlockThrough(nextId);
      }
    }

    await _pulseController.forward(from: 0);
    _haptic(HapticFeedback.mediumImpact);

    final settings = ref.read(settingsProvider);
    if (settings.soundEnabled) {
      await _audioPlayer.play(AssetSource('sounds/solve.wav'));
    }
  }

  void _startGhostDemoIfNeeded() {
    if (_ghostDemoActive) return;
    _ghostDemoActive = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(settingsProvider.notifier).markGhostDemoSeen();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isDaily) {
      final daily = ref.watch(dailyLevelProvider);
      return daily.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, _) => Scaffold(
          body: Center(child: Text('Could not load today’s puzzle')),
        ),
        data: (level) {
          if (!_preparedVisit) {
            _scheduleSyncLevel();
          }
          return _buildGame(level);
        },
      );
    }

    final progress = ref.watch(progressProvider);
    final id = widget.levelId ?? progress.lastPlayed;
    final level = levelById(id);
    if (level == null) {
      return const Scaffold(body: Center(child: Text('Level not found')));
    }
    return _buildGame(level);
  }

  Widget _buildGame(Level level) {
    final progress = ref.watch(progressProvider);
    final settings = ref.watch(settingsProvider);
    final palette = context.trace;
    final watchedState = ref.watch(gameProvider(level));
    final gameState = (!_preparedVisit && watchedState.isWon)
        ? GameState.initial(level)
        : watchedState;
    final today = ref.watch(todayDateProvider);

    ref.listen<DateTime>(todayDateProvider, (previous, next) {
      if (!widget.isDaily || previous == next) return;
      setState(() {
        _handledWin = false;
        _ghostDemoActive = false;
        _preparedVisit = false;
      });
      _pulseController.reset();
      _scheduleSyncLevel();
    });

    ref.listen<GameState>(gameProvider(level), (previous, next) {
      if (next.isWon && !(previous?.isWon ?? false)) {
        _onWin(level, next);
      }
    });

    final showTutorial =
        !widget.isDaily &&
        level.id == 1 &&
        !progress.tutorialDismissed &&
        !gameState.isWon;

    final canShowGhostDemo =
        !widget.isDaily &&
        level.id == 1 &&
        !settings.ghostDemoSeen &&
        gameState.path.isEmpty &&
        !gameState.isWon;
    if (canShowGhostDemo) {
      _startGhostDemoIfNeeded();
    }
    final showGhostDemo =
        _ghostDemoActive && gameState.path.isEmpty && !gameState.isWon;

    final headerTitle = widget.isDaily ? 'Daily Puzzle' : 'Level ${level.id}';

    final headerSubtitle = widget.isDaily ? formatDailyDate(today) : null;

    final bestStars = widget.isDaily
        ? progress.dailyStarsFor(today)
        : progress.starsFor(level.id);

    final isCampaignFinale =
        !widget.isDaily && level.id == kLevels.length && gameState.isWon;
    final worldMessage = gameState.isWon
        ? _worldCompleteMessage(level.id)
        : null;

    final moveCount = gameState.path.length;
    final totalCells = level.playableCells;
    final nextLevelId = level.id + 1;
    final canAdvance =
        !widget.isDaily &&
        gameState.isWon &&
        nextLevelId <= kLevels.length &&
        progress.isUnlocked(nextLevelId);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Home',
                    onPressed: () => context.go('/'),
                  ),
                  if (!widget.isDaily)
                    IconButton(
                      icon: const Icon(Icons.grid_view_rounded),
                      tooltip: 'Levels',
                      onPressed: () => context.go('/levels'),
                    ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          headerTitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: palette.ink,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        if (headerSubtitle != null)
                          Text(
                            headerSubtitle,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: palette.muted),
                          ),
                        if (bestStars > 0 && !gameState.isWon)
                          StarRating(stars: bestStars, size: 14),
                      ],
                    ),
                  ),
                  const StarHintButton(),
                  IconButton(
                    icon: Icon(
                      settings.soundEnabled
                          ? Icons.volume_up_rounded
                          : Icons.volume_off_rounded,
                    ),
                    tooltip: 'Sound',
                    onPressed: () {
                      ref
                          .read(settingsProvider.notifier)
                          .setSoundEnabled(!settings.soundEnabled);
                    },
                  ),
                ],
              ),
            ),
            if (!gameState.isWon)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '$moveCount / $totalCells cells',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: palette.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            if (showTutorial) ...[
              const SizedBox(height: 8),
              TutorialHint(
                onDismiss: () =>
                    ref.read(progressProvider.notifier).dismissTutorial(),
              ),
            ],
            const SizedBox(height: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    TraceGrid(
                      level: level,
                      pulseScale: _pulseAnimation.value,
                      onMove: _handleMove,
                    ),
                    if (showGhostDemo)
                      GhostDemoOverlay(
                        level: level,
                        onFinished: () {
                          if (mounted) {
                            setState(() => _ghostDemoActive = false);
                          }
                        },
                      ),
                  ],
                ),
              ),
            ),
            if (gameState.isWon && isCampaignFinale)
              CampaignCompleteCard(
                stars: gameState.starsEarned,
                onReplay: () => _replay(level),
              )
            else if (gameState.isWon)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  children: [
                    Text(
                      _winMessage(level),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: palette.accent),
                    ),
                    if (worldMessage != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        worldMessage,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    StarRating(stars: gameState.starsEarned, size: 28),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            if (!gameState.isWon)
              GameControls(
                enabled: true,
                onUndo: () {
                  ref.read(gameProvider(level).notifier).undo();
                  if (!widget.isDaily) _dismissTutorialIfNeeded();
                },
                onReset: _confirmReset,
              ),
            if (gameState.isWon && !isCampaignFinale)
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Home'),
                    ),
                    TextButton(
                      onPressed: () => _replay(level),
                      child: const Text('Replay'),
                    ),
                    if (canAdvance)
                      TextButton(
                        onPressed: () => context.go('/play?level=$nextLevelId'),
                        child: const Text('Next level'),
                      ),
                    if (widget.isDaily)
                      TextButton.icon(
                        onPressed: () =>
                            _copyDailyResult(gameState.starsEarned),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Copy result'),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _winMessage(Level level) {
    if (widget.isDaily) return 'Daily complete';
    if (level.id >= kLevels.length) return 'Campaign complete';
    return 'Level complete';
  }
}
