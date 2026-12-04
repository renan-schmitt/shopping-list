import 'package:lista_de_compras/src/ads/ads.dart';
import 'package:lista_de_compras/src/appearance/appearance.dart';
import 'package:lista_de_compras/src/core/mutex.dart';
import 'package:lista_de_compras/src/rating/rating.dart';
import 'package:lista_de_compras/src/voice/voice.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferências simples do app (plano §4.3), carregadas na abertura: depois disso as leituras são
/// na hora. Deve existir uma só instância; no app, quem garante é o Riverpod.
Future<SharedPreferencesWithCache> createAppPreferences() =>
    SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );

/// [AdPreferences] nas preferências simples do app (plano §4.3); entram no backup com elas.
class SharedAdPreferences implements AdPreferences {
  SharedAdPreferences(this._preferences)
    : _state = BehaviorSubject.seeded(_read(_preferences));

  static const _firstUse = 'ads_first_use';
  static const _weekNoticeShownAt = 'ads_week_notice_shown_at';
  static const _personalized = 'ads_personalized';

  final SharedPreferencesWithCache _preferences;
  final BehaviorSubject<AdState> _state;
  final Mutex _mutex = Mutex();

  @override
  Stream<AdState> get state => _state.stream;

  @override
  Future<AdState> update(AdState Function(AdState) transform) =>
      _mutex.withLock(() async {
        final updated = transform(_read(_preferences));
        await _write(updated);
        _state.add(updated);
        return updated;
      });

  Future<void> _write(AdState state) async {
    await _setOrRemove(_firstUse, state.firstUse?.millisecondsSinceEpoch);
    await _setOrRemove(
      _weekNoticeShownAt,
      state.weekNoticeShownAt?.millisecondsSinceEpoch,
    );
    for (final moment in AdMoment.values) {
      await _preferences.setInt(_countKey(moment), state.counts[moment] ?? 0);
    }
    await _preferences.setBool(_personalized, state.personalized);
  }

  Future<void> _setOrRemove(String key, int? value) => value == null
      ? _preferences.remove(key)
      : _preferences.setInt(key, value);

  static AdState _read(SharedPreferencesWithCache preferences) {
    DateTime? instant(String key) {
      final millis = preferences.getInt(key);
      return millis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
    }

    return AdState(
      firstUse: instant(_firstUse),
      weekNoticeShownAt: instant(_weekNoticeShownAt),
      counts: {
        for (final moment in AdMoment.values)
          moment: preferences.getInt(_countKey(moment)) ?? 0,
      },
      personalized: preferences.getBool(_personalized) ?? true,
    );
  }

  static String _countKey(AdMoment moment) => switch (moment) {
    AdMoment.backFromAdd => 'ads_count_back_from_add',
    AdMoment.edit => 'ads_count_edit',
  };
}

/// [RatingPreferences] nas preferências simples do app (plano §4.3); entram no backup com elas.
class SharedRatingPreferences implements RatingPreferences {
  SharedRatingPreferences(this._preferences);

  static const _firstUse = 'rating_first_use';
  static const _finishedSinceAsked = 'rating_finished_since_asked';
  static const _lastAskedAt = 'rating_last_asked_at';
  static const _timesAsked = 'rating_times_asked';
  static const _rated = 'rating_rated';

  final SharedPreferencesWithCache _preferences;
  final Mutex _mutex = Mutex();

  @override
  Future<RatingState> update(RatingState Function(RatingState) transform) =>
      _mutex.withLock(() async {
        final updated = transform(_read());
        await _setInstant(_firstUse, updated.firstUse);
        await _preferences.setInt(
          _finishedSinceAsked,
          updated.finishedSinceAsked,
        );
        await _setInstant(_lastAskedAt, updated.lastAskedAt);
        await _preferences.setInt(_timesAsked, updated.timesAsked);
        await _preferences.setBool(_rated, updated.rated);
        return updated;
      });

  Future<void> _setInstant(String key, DateTime? value) => value == null
      ? _preferences.remove(key)
      : _preferences.setInt(key, value.millisecondsSinceEpoch);

  DateTime? _instant(String key) {
    final millis = _preferences.getInt(key);
    return millis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
  }

  RatingState _read() => RatingState(
    firstUse: _instant(_firstUse),
    finishedSinceAsked: _preferences.getInt(_finishedSinceAsked) ?? 0,
    lastAskedAt: _instant(_lastAskedAt),
    timesAsked: _preferences.getInt(_timesAsked) ?? 0,
    rated: _preferences.getBool(_rated) ?? false,
  );
}

/// [VoicePreferences] nas preferências simples do app (plano §4.3).
class SharedVoicePreferences implements VoicePreferences {
  SharedVoicePreferences(this._preferences);

  static const _noticeShown = 'voice_notice_shown';

  final SharedPreferencesWithCache _preferences;

  @override
  Future<bool> wasNoticeShown() async =>
      _preferences.getBool(_noticeShown) ?? false;

  @override
  Future<void> setNoticeShown() => _preferences.setBool(_noticeShown, true);
}

/// [AppearancePreferences] nas preferências simples do app (plano §4.3).
class SharedAppearancePreferences implements AppearancePreferences {
  SharedAppearancePreferences(this._preferences)
    : _state = BehaviorSubject.seeded(_read(_preferences));

  static const _fontSize = 'appearance_font_size';
  static const _accent = 'appearance_accent';

  final SharedPreferencesWithCache _preferences;
  final BehaviorSubject<AppearanceState> _state;
  final Mutex _mutex = Mutex();

  @override
  ValueStream<AppearanceState> get state => _state.stream;

  @override
  Future<void> update(AppearanceState Function(AppearanceState) transform) =>
      _mutex.withLock(() async {
        final updated = transform(_read(_preferences));
        await _preferences.setString(_fontSize, updated.fontSize.name);
        await _preferences.setString(_accent, updated.accent.name);
        _state.add(updated);
      });

  static AppearanceState _read(SharedPreferencesWithCache preferences) =>
      AppearanceState(
        fontSize:
            FontSizeChoice.values.asNameMap()[preferences.getString(
              _fontSize,
            )] ??
            FontSizeChoice.normal,
        accent:
            AccentChoice.values.asNameMap()[preferences.getString(_accent)] ??
            AccentChoice.green,
      );
}
