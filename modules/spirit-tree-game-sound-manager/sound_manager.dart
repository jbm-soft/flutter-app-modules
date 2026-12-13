import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../models/game_state.dart';

class FlowTrackInfo {
  final String id;
  final String title;
  final String subtitle;
  final String assetPath;

  const FlowTrackInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.assetPath,
  });
}

class AmbienceTrackInfo {
  final String id;
  final String title;
  final String assetPath;

  const AmbienceTrackInfo({
    required this.id,
    required this.title,
    required this.assetPath,
  });
}

class SoundManager {
  static const List<FlowTrackInfo> bgmTracks = [
    FlowTrackInfo(
      id: 'sanctuary',
      title: '고요의 씨앗',
      subtitle: '잔잔한 태초의 선율',
      assetPath: 'audio/bgm_sanctuary.mp3',
    ),
    FlowTrackInfo(
      id: 'healing',
      title: '치유의 숲',
      subtitle: '따뜻한 피아노·패드 앰비언스',
      assetPath: 'audio/bgm_healing_flow.mp3',
    ),
    FlowTrackInfo(
      id: 'nebula',
      title: '성운의 표류',
      subtitle: '몽환적인 우주 신스 패드',
      assetPath: 'audio/bgm_nebula_drift.mp3',
    ),
    FlowTrackInfo(
      id: 'celestial',
      title: '천상의 승천',
      subtitle: '영롱한 리디안 하프 아르페지오',
      assetPath: 'audio/bgm_celestial_ascension.mp3',
    ),
  ];

  static const List<AmbienceTrackInfo> ambienceTracks = [
    AmbienceTrackInfo(
      id: 'none',
      title: '끔',
      assetPath: '',
    ),
    AmbienceTrackInfo(
      id: 'cosmic_wind',
      title: '우주 바람',
      assetPath: 'audio/amb_cosmic_wind.mp3',
    ),
    AmbienceTrackInfo(
      id: 'starry_rain',
      title: '별빛 밤비',
      assetPath: 'audio/amb_starry_rain.mp3',
    ),
  ];

  // Musical pentatonic phrase indices so taps sound like an interactive melody.
  static const List<int> _melodyPhrase = [
    0, 2, 4, 5, 4, 2, 1, 3,
    4, 6, 7, 5, 4, 2, 1, 0,
  ];

  AudioPlayer? _bgmA;
  AudioPlayer? _bgmB;
  AudioPlayer? _ambiencePlayer;
  final List<AudioPlayer> _sfxPool = [];

  bool _initialized = false;
  bool _disposed = false;
  bool _isPausedForLifecycle = false;
  bool _isPausedForAd = false;
  bool _usingA = true;
  int _sfxPoolIdx = 0;
  int _melodyStep = 0;
  int _fadeSeq = 0;

  String? _currentBgmAsset;
  String? _currentAmbienceId;
  SettingsState _settings = const SettingsState();
  int _stageIndex = 0;

  String get currentTrackId => _resolveTrackId(_settings.flowMusicMode, _stageIndex);

  FlowTrackInfo get currentTrack =>
      bgmTracks.firstWhere((t) => t.id == currentTrackId, orElse: () => bgmTracks.first);

  bool get isMusicOn => _settings.isMusicOn;

  Future<void> init() async {
    if (_initialized || _disposed || kIsWeb) return;
    try {
      final bgmContext = AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.gain,
        ),
      );
      final overlayContext = AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none,
        ),
      );

      _bgmA = AudioPlayer()..setReleaseMode(ReleaseMode.loop);
      _bgmB = AudioPlayer()..setReleaseMode(ReleaseMode.loop);
      _ambiencePlayer = AudioPlayer()..setReleaseMode(ReleaseMode.loop);
      await _bgmA?.setAudioContext(bgmContext);
      await _bgmB?.setAudioContext(bgmContext);
      await _ambiencePlayer?.setAudioContext(overlayContext);

      for (var i = 0; i < 4; i++) {
        final p = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
        await p.setAudioContext(overlayContext);
        _sfxPool.add(p);
      }
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  Future<void> syncWithGame(SettingsState settings, int stageIndex) async {
    _settings = settings;
    _stageIndex = stageIndex;
    if (!_initialized || _disposed || kIsWeb) return;
    if (_isPausedForLifecycle || _isPausedForAd) return;

    await _syncBgm();
    await _syncAmbience();
  }

  String _resolveTrackId(String mode, int stageIndex) {
    if (mode != 'auto') return mode;
    if (stageIndex <= 1) return 'sanctuary';
    if (stageIndex <= 4) return 'healing';
    if (stageIndex <= 7) return 'nebula';
    return 'celestial';
  }

  Future<void> _syncBgm() async {
    final active = _usingA ? _bgmA : _bgmB;
    final inactive = _usingA ? _bgmB : _bgmA;
    if (active == null || inactive == null) return;

    if (!_settings.isMusicOn || _settings.bgmVolume <= 0.01) {
      await _safeStop(active);
      await _safeStop(inactive);
      _currentBgmAsset = null;
      return;
    }

    final targetTrackId = _resolveTrackId(_settings.flowMusicMode, _stageIndex);
    final track = bgmTracks.firstWhere(
      (t) => t.id == targetTrackId,
      orElse: () => bgmTracks.first,
    );

    if (_currentBgmAsset == track.assetPath) {
      try {
        await active.setVolume(_settings.bgmVolume);
        if (active.state != PlayerState.playing) {
          await active.play(AssetSource(track.assetPath));
        }
      } catch (_) {}
      return;
    }

    if (_currentBgmAsset == null) {
      _currentBgmAsset = track.assetPath;
      try {
        await active.setVolume(_settings.bgmVolume);
        await active.play(AssetSource(track.assetPath));
      } catch (_) {}
      return;
    }

    // Smooth crossfade between tracks
    _currentBgmAsset = track.assetPath;
    final outgoing = active;
    final incoming = inactive;
    _usingA = !_usingA;
    final seq = ++_fadeSeq;

    try {
      await incoming.setVolume(0.0);
      await incoming.play(AssetSource(track.assetPath));
      const steps = 10;
      final targetVol = _settings.bgmVolume;
      for (var step = 1; step <= steps; step++) {
        if (_disposed || seq != _fadeSeq || _isPausedForLifecycle || _isPausedForAd) {
          return;
        }
        final ratio = step / steps;
        await incoming.setVolume(targetVol * ratio);
        await outgoing.setVolume(targetVol * (1.0 - ratio));
        await Future<void>.delayed(const Duration(milliseconds: 160));
      }
      await _safeStop(outgoing);
    } catch (_) {}
  }

  Future<void> _syncAmbience() async {
    final player = _ambiencePlayer;
    if (player == null) return;

    if (!_settings.isMusicOn ||
        _settings.ambienceType == 'none' ||
        _settings.ambienceVolume <= 0.01) {
      await _safeStop(player);
      _currentAmbienceId = null;
      return;
    }

    final amb = ambienceTracks.firstWhere(
      (a) => a.id == _settings.ambienceType,
      orElse: () => ambienceTracks[1],
    );
    if (amb.assetPath.isEmpty) {
      await _safeStop(player);
      _currentAmbienceId = null;
      return;
    }

    try {
      if (_currentAmbienceId != amb.id) {
        _currentAmbienceId = amb.id;
        await player.setVolume(_settings.ambienceVolume);
        await player.play(AssetSource(amb.assetPath));
      } else {
        await player.setVolume(_settings.ambienceVolume);
        if (player.state != PlayerState.playing) {
          await player.play(AssetSource(amb.assetPath));
        }
      }
    } catch (_) {}
  }

  void playTapChime() {
    if (!_settings.isSfxOn || _settings.sfxVolume <= 0.01) return;
    final noteIdx = _melodyPhrase[_melodyStep % _melodyPhrase.length];
    _melodyStep++;
    _playSfx('audio/chime_$noteIdx.wav', volumeScale: 0.65);
  }

  void playLevelUp() {
    if (!_settings.isSfxOn || _settings.sfxVolume <= 0.01) return;
    _playSfx('audio/levelup.wav', volumeScale: 0.75);
  }

  void playEvolution() {
    if (!_settings.isSfxOn || _settings.sfxVolume <= 0.01) return;
    _playSfx('audio/evolution.wav', volumeScale: 0.95);
  }

  void playShootingStar() {
    if (!_settings.isSfxOn || _settings.sfxVolume <= 0.01) return;
    _playSfx('audio/shooting_star.wav', volumeScale: 0.90);
  }

  void playEvent() {
    if (!_settings.isSfxOn || _settings.sfxVolume <= 0.01) return;
    _playSfx('audio/event.wav', volumeScale: 0.80);
  }

  void _playSfx(String assetPath, {double volumeScale = 1.0}) {
    if (!_initialized || _disposed || _sfxPool.isEmpty || kIsWeb) return;
    final player = _sfxPool[_sfxPoolIdx % _sfxPool.length];
    _sfxPoolIdx++;
    final vol = min(1.0, _settings.sfxVolume * volumeScale);
    unawaited(() async {
      try {
        await player.stop();
        await player.setVolume(vol);
        await player.play(AssetSource(assetPath));
      } catch (_) {}
    }());
  }

  Future<void> onAppPaused() async {
    _isPausedForLifecycle = true;
    await _pauseAllAmbient();
  }

  Future<void> onAppResumed() async {
    _isPausedForLifecycle = false;
    if (!_isPausedForAd) {
      await _resumeAllAmbient();
    }
  }

  Future<void> pauseForAd() async {
    _isPausedForAd = true;
    await _pauseAllAmbient();
  }

  Future<void> resumeAfterAd() async {
    _isPausedForAd = false;
    if (!_isPausedForLifecycle) {
      await _resumeAllAmbient();
    }
  }

  Future<void> _pauseAllAmbient() async {
    if (!_initialized || _disposed) return;
    _fadeSeq++;
    try {
      await _bgmA?.pause();
      await _bgmB?.pause();
      await _ambiencePlayer?.pause();
    } catch (_) {}
  }

  Future<void> _resumeAllAmbient() async {
    if (!_initialized || _disposed) return;
    await syncWithGame(_settings, _stageIndex);
  }

  Future<void> _safeStop(AudioPlayer player) async {
    try {
      if (player.state != PlayerState.stopped) {
        await player.stop();
      }
    } catch (_) {}
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _fadeSeq++;
    try {
      await _bgmA?.dispose();
      await _bgmB?.dispose();
      await _ambiencePlayer?.dispose();
      for (final p in _sfxPool) {
        await p.dispose();
      }
    } catch (_) {}
  }
}
