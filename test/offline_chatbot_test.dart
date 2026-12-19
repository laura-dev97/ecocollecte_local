import 'package:flutter_test/flutter_test.dart';
import 'package:ecocollecte_local/app_store.dart';
import 'package:ecocollecte_local/offline_chatbot.dart';

void main() {
  final store = EcoCollecteStore();

  test('répond aux questions de tarifs en ignorant les accents', () {
    final response = OfflineChatbot.answer('Quels sont les tarifs ?', store);

    expect(response, contains('2 000 FCFA'));
    expect(response, contains('4 000 FCFA'));
    expect(response, contains('5 000 FCFA'));
  });

  test('explique comment créer une demande', () {
    final response = OfflineChatbot.answer('Comment commander ?', store);

    expect(response, contains('Connectez-vous comme Client'));
  });

  test('ne fabrique pas de réponse pour une question inconnue', () {
    final response = OfflineChatbot.answer('Quelle est la météo ?', store);

    expect(response, contains('Je n’ai pas trouvé de réponse locale'));
  });
}
