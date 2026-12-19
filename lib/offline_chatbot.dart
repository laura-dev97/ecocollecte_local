import 'app_store.dart';

class OfflineChatbot {
  static const _faqs = <_Faq>[
    _Faq(
      triggers: ['tarif', 'prix', 'combien', 'cout', 'couts'],
      answer:
          'Les tarifs enregistrés dans l’application sont : collecte Simple '
          '2 000 FCFA, VIP 4 000 FCFA et Express 5 000 FCFA.',
    ),
    _Faq(
      triggers: ['demander une collecte', 'commander', 'creer une demande'],
      answer:
          'Connectez-vous comme Client, saisissez l’adresse de collecte, '
          'choisissez Simple ou VIP, puis touchez « Commander et Valider ». '
          'La demande est enregistrée localement sur cet appareil.',
    ),
    _Faq(
      triggers: ['payer', 'paiement', 'payee', 'payer ma demande'],
      answer:
          'Dans « Mes Demandes et Paiements », touchez « Payer » pour marquer '
          'la demande comme payée dans l’application. Aucun paiement bancaire '
          'en ligne n’est effectué.',
    ),
    _Faq(
      triggers: ['statut', 'suivi', 'collectee', 'en attente'],
      answer:
          'Le statut de chaque demande apparaît dans « Mes Demandes et '
          'Paiements ». Il indique si le paiement est validé et si la collecte '
          'est en attente ou terminée.',
    ),
    _Faq(
      triggers: ['tournee', 'plafond', 'limite'],
      answer:
          'L’éboueur voit les demandes de la tournée du jour. Le plafond de '
          'demandes affichées est réglable par l’administrateur dans '
          '« Gestion & Express » (règle RG1).',
    ),
    _Faq(
      triggers: ['incident', 'probleme', 'signaler'],
      answer:
          'Dans la tournée, l’éboueur peut toucher « Signaler un incident » '
          'sur une demande et enregistrer une note, par exemple si une '
          'poubelle est inaccessible.',
    ),
    _Faq(
      triggers: ['role', 'client', 'administrateur', 'admin', 'eboueur'],
      answer:
          'L’application propose trois rôles : Client (créer et suivre ses '
          'demandes), Administrateur (superviser et créer une demande Express) '
          'et Éboueur (consulter la tournée et signaler les collectes ou incidents).',
    ),
    _Faq(
      triggers: ['hors ligne', 'sans internet', 'internet', 'connexion'],
      answer:
          'Oui. L’assistant et les données de l’application fonctionnent '
          'localement, sans serveur ni connexion Internet. Les données restent '
          'sur cet appareil et ne sont pas synchronisées.',
    ),
  ];

  static String answer(String question, EcoCollecteStore store) {
    final normalizedQuestion = _normalize(question);
    if (normalizedQuestion.isEmpty) {
      return 'Écrivez une question sur les collectes, les tarifs ou le fonctionnement de l’application.';
    }

    if (_containsAny(normalizedQuestion, ['mes demandes', 'mes collectes'])) {
      final total = store.items.length;
      final pending = store.items.where((item) => !item.collectee).length;
      final collected = total - pending;
      return 'L’application contient $total demande(s) enregistrée(s) sur cet '
          'appareil : $pending en attente de collecte et $collected collectée(s).';
    }

    _Faq? bestMatch;
    var bestScore = 0;
    for (final faq in _faqs) {
      for (final trigger in faq.triggers) {
        final normalizedTrigger = _normalize(trigger);
        if (_containsPhrase(normalizedQuestion, normalizedTrigger)) {
          final score = normalizedTrigger.split(' ').length;
          if (score > bestScore) {
            bestMatch = faq;
            bestScore = score;
          }
        }
      }
    }

    return bestMatch?.answer ??
        'Je n’ai pas trouvé de réponse locale à cette question. Essayez de '
            'demander les tarifs, comment créer une collecte, le suivi, les '
            'paiements, les tournées ou les incidents.';
  }

  static bool _containsAny(String text, List<String> phrases) {
    return phrases.any((phrase) => _containsPhrase(text, _normalize(phrase)));
  }

  static bool _containsPhrase(String text, String phrase) {
    return ' $text '.contains(' $phrase ');
  }

  static String _normalize(String value) {
    final normalized = value
        .toLowerCase()
        .replaceAll(RegExp('[àáâäãå]'), 'a')
        .replaceAll(RegExp('[èéêë]'), 'e')
        .replaceAll(RegExp('[ìíîï]'), 'i')
        .replaceAll(RegExp('[òóôöõ]'), 'o')
        .replaceAll(RegExp('[ùúûü]'), 'u')
        .replaceAll('ç', 'c')
        .replaceAll('œ', 'oe')
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
    return normalized
        .split(' ')
        .map(
          (word) => word.length > 3 && word.endsWith('s')
              ? word.substring(0, word.length - 1)
              : word,
        )
        .join(' ');
  }
}

class _Faq {
  const _Faq({required this.triggers, required this.answer});

  final List<String> triggers;
  final String answer;
}
