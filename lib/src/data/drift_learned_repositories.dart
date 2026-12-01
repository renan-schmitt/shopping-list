import 'package:drift/drift.dart';
import 'package:lista_de_compras/src/data/database/app_database.dart';
import 'package:lista_de_compras/src/domain/repositories.dart';

/// Termos preferidos no banco local (plano §4.3), na tabela `preferred_term`.
class DriftPreferredTermRepository implements PreferredTermRepository {
  DriftPreferredTermRepository(this._database);

  final AppDatabase _database;

  @override
  Future<void> learn(String productId, String term) async {
    await _database
        .into(_database.preferredTerms)
        .insert(
          PreferredTermsCompanion.insert(productId: productId, term: term),
          mode: InsertMode.insertOrReplace,
        );
  }

  @override
  Future<Map<String, String>> preferredTerms(
    Iterable<String> productIds,
  ) async {
    final ids = productIds.toSet();
    if (ids.isEmpty) return const {};
    final rows = await (_database.select(
      _database.preferredTerms,
    )..where((t) => t.productId.isIn(ids))).get();
    return {for (final row in rows) row.productId: row.term};
  }
}

/// Seções escolhidas no banco local (plano §4.3), na tabela `section_choice`.
class DriftSectionChoiceRepository implements SectionChoiceRepository {
  DriftSectionChoiceRepository(this._database);

  final AppDatabase _database;

  @override
  Future<void> learn(String key, String sectionId) async {
    await _database
        .into(_database.sectionChoices)
        .insert(
          SectionChoicesCompanion.insert(productKey: key, sectionId: sectionId),
          mode: InsertMode.insertOrReplace,
        );
  }

  @override
  Future<Map<String, String>> choices() async {
    final rows = await _database.select(_database.sectionChoices).get();
    return {for (final row in rows) row.productKey: row.sectionId};
  }
}

/// O "Não" das sugestões no banco local (plano §4.3), na tabela `suggestion_dismissal`.
class DriftSuggestionDismissalRepository
    implements SuggestionDismissalRepository {
  DriftSuggestionDismissalRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<Map<String, DateTime>> observeDismissals() => _database
      .select(_database.suggestionDismissals)
      .watch()
      .map((rows) => {for (final row in rows) row.productKey: row.dismissedAt});

  @override
  Future<void> dismiss(String key, DateTime at) async {
    await _database
        .into(_database.suggestionDismissals)
        .insert(
          SuggestionDismissalsCompanion.insert(
            productKey: key,
            dismissedAt: at,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }
}
