import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum UserRole { client, admin, eboueur }

extension UserRoleExt on UserRole {
  String get label {
    switch (this) {
      case UserRole.client:
        return 'Client';
      case UserRole.admin:
        return 'Administrateur';
      case UserRole.eboueur:
        return 'Éboueur';
    }
  }
}

class AppUser {
  final String nom;
  final String telephone;
  final String motDePasse;
  final UserRole role;

  AppUser({
    required this.nom,
    required this.telephone,
    required this.motDePasse,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'telephone': telephone,
        'motDePasse': motDePasse,
        'role': role.name,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        nom: json['nom'] as String,
        telephone: json['telephone'] as String,
        motDePasse: json['motDePasse'] as String,
        role: UserRole.values.firstWhere(
          (e) => e.name == json['role'],
          orElse: () => UserRole.client,
        ),
      );
}

enum ServiceType { simple, vip, express }

extension ServiceTypeExt on ServiceType {
  String get label {
    switch (this) {
      case ServiceType.simple:
        return 'Simple';
      case ServiceType.vip:
        return 'VIP';
      case ServiceType.express:
        return 'Express';
    }
  }

  int get tarifFcfa {
    switch (this) {
      case ServiceType.simple:
        return 2000;
      case ServiceType.vip:
        return 4000;
      case ServiceType.express:
        return 5000;
    }
  }
}

class CollecteItem {
  final String id;
  final String adresse;
  final ServiceType service;
  final int montant;
  bool payee;
  bool collectee;
  String? incidentNote;

  CollecteItem({
    required this.id,
    required this.adresse,
    required this.service,
    required this.montant,
    this.payee = false,
    this.collectee = false,
    this.incidentNote,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'adresse': adresse,
        'service': service.name,
        'montant': montant,
        'payee': payee,
        'collectee': collectee,
        'incidentNote': incidentNote,
      };

  factory CollecteItem.fromJson(Map<String, dynamic> json) => CollecteItem(
        id: json['id'] as String,
        adresse: json['adresse'] as String,
        service: ServiceType.values.firstWhere(
          (e) => e.name == json['service'],
          orElse: () => ServiceType.simple,
        ),
        montant: json['montant'] as int,
        payee: json['payee'] as bool? ?? false,
        collectee: json['collectee'] as bool? ?? false,
        incidentNote: json['incidentNote'] as String?,
      );
}

class EcoCollecteStore extends ChangeNotifier {
  static const _itemsKey = 'ecocollecte_items_v4';
  static const _usersKey = 'ecocollecte_users_v4';

  final List<CollecteItem> _items = [];
  final List<AppUser> _users = [];
  AppUser? _currentUser;

  int _maxPoubellesParTournee = 5;
  final List<String> _journalLogs = [];

  List<CollecteItem> get items => List.unmodifiable(_items);
  AppUser? get currentUser => _currentUser;
  UserRole get currentRole => _currentUser?.role ?? UserRole.client;
  int get maxPoubellesParTournee => _maxPoubellesParTournee;
  List<String> get journalLogs => List.unmodifiable(_journalLogs);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    final rawUsers = prefs.getString(_usersKey);
    if (rawUsers != null && rawUsers.isNotEmpty) {
      final List<dynamic> decodedUsers = jsonDecode(rawUsers) as List<dynamic>;
      _users
        ..clear()
        ..addAll(decodedUsers.map((e) => AppUser.fromJson(e as Map<String, dynamic>)));
    }

    final rawItems = prefs.getString(_itemsKey);
    if (rawItems != null && rawItems.isNotEmpty) {
      final List<dynamic> decodedItems = jsonDecode(rawItems) as List<dynamic>;
      _items
        ..clear()
        ..addAll(decodedItems.map((e) => CollecteItem.fromJson(e as Map<String, dynamic>)));
    }

    _logAction('Application démarrée');
    notifyListeners();
  }

  String? login(String telephone, String motDePasse) {
    final tel = telephone.trim();
    if (tel.isEmpty || motDePasse.isEmpty) {
      return 'Veuillez saisir votre téléphone et votre mot de passe.';
    }

    final index = _users.indexWhere((u) => u.telephone == tel && u.motDePasse == motDePasse);
    if (index == -1) {
      _logAction('Échec de connexion pour le téléphone $tel');
      return 'Compte introuvable ou mot de passe incorrect.';
    }

    _currentUser = _users[index];
    _logAction('Connexion réussie (${_currentUser!.telephone})');
    notifyListeners();
    return null;
  }

  Future<String?> inscrireUtilisateur({
    required String nom,
    required String telephone,
    required String motDePasse,
    required UserRole role,
  }) async {
    final cleanNom = nom.trim();
    final cleanTel = telephone.trim();
    if (cleanNom.isEmpty || cleanTel.isEmpty || motDePasse.isEmpty) {
      return 'Veuillez remplir le nom, le téléphone et le mot de passe.';
    }
    if (_users.any((u) => u.telephone == cleanTel)) {
      return 'Ce numéro de téléphone est déjà enregistré.';
    }

    final nouveau = AppUser(
      nom: cleanNom,
      telephone: cleanTel,
      motDePasse: motDePasse,
      role: role,
    );
    _users.add(nouveau);
    _currentUser = nouveau;
    await _persistUsers();
    _logAction('Création de compte ($cleanTel) avec rôle ${role.label}');
    notifyListeners();
    return null;
  }

  void logout() {
    if (_currentUser != null) {
      _logAction('Déconnexion de ${_currentUser!.telephone}');
    }
    _currentUser = null;
    notifyListeners();
  }

  void setMaxPoubellesParTournee(int max) {
    _maxPoubellesParTournee = max;
    _logAction('Plafond tournée mis à $max poubelles (RG1)');
    notifyListeners();
  }

  Future<void> ajouterDemande(String adresse, ServiceType service) async {
    final item = CollecteItem(
      id: 'COL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      adresse: adresse.trim(),
      service: service,
      montant: service.tarifFcfa,
    );
    _items.insert(0, item);
    _logAction('Création demande ${item.id} (${service.label}) pour${adresse.trim()}');
    await _persistItems();
    notifyListeners();
  }

  Future<void> marquerPayee(String id) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index != -1) {
      _items[index].payee = true;
      _logAction('Paiement confirmé pour ${_items[index].id} (RG3)');
      await _persistItems();
      notifyListeners();
    }
  }

  Future<void> basculerCollectee(String id) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index != -1) {
      _items[index].collectee = !_items[index].collectee;
      _logAction(
        'Collecte ${_items[index].id} marquée comme ${_items[index].collectee ? "effectuée" : "non effectuée"}',
      );
      await _persistItems();
      notifyListeners();
    }
  }

  Future<void> signalerIncident(String id, String note) async {
    final index = _items.indexWhere((e) => e.id == id);
    if (index != -1) {
      _items[index].incidentNote = note;
      _logAction('Incident signalé sur ${_items[index].id} : $note');
      await _persistItems();
      notifyListeners();
    }
  }

  void _logAction(String message) {
    final timestamp = DateTime.now().toString().substring(11, 19);
    final auteur = _currentUser != null ? '${_currentUser!.telephone} (${currentRole.label})' : 'Invité';
    _journalLogs.insert(0, '[$timestamp] [$auteur]$message');
  }

  Future<void> _persistItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_itemsKey, jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  Future<void> _persistUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(_users.map((e) => e.toJson()).toList()));
  }
}