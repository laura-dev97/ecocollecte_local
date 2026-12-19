import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_store.dart';
import 'offline_chatbot_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = EcoCollecteStore();
  await store.load();

  runApp(
    ChangeNotifierProvider.value(value: store, child: const EcoCollecteApp()),
  );
}

class EcoCollecteApp extends StatelessWidget {
  const EcoCollecteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoCollecte',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const RootGate(),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EcoCollecteStore>();
    if (store.currentUser == null) {
      return const LoginScreen();
    }
    return const MainNavigationScreen();
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isRegister = false;
  final _nomCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _mdpCtrl = TextEditingController();
  UserRole _selectedRole = UserRole.client;
  String? _errorMsg;

  @override
  void dispose() {
    _nomCtrl.dispose();
    _telCtrl.dispose();
    _mdpCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(EcoCollecteStore store) async {
    setState(() => _errorMsg = null);
    String? err;
    if (_isRegister) {
      err = await store.inscrireUtilisateur(
        nom: _nomCtrl.text,
        telephone: _telCtrl.text,
        motDePasse: _mdpCtrl.text,
        role: _selectedRole,
      );
    } else {
      err = store.login(_telCtrl.text, _mdpCtrl.text);
    }
    if (err != null && mounted) {
      setState(() => _errorMsg = err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<EcoCollecteStore>();

    return Scaffold(
      appBar: AppBar(title: const Text('EcoCollecte')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isRegister ? 'Créer un compte' : 'Connexion',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (_isRegister) ...[
                  TextField(
                    controller: _nomCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nom',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<UserRole>(
                    value: _selectedRole,
                    decoration: const InputDecoration(
                      labelText: 'Rôle',
                      border: OutlineInputBorder(),
                    ),
                    items: UserRole.values
                        .map(
                          (r) =>
                              DropdownMenuItem(value: r, child: Text(r.label)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedRole = v);
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                TextField(
                  controller: _telCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Téléphone',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _mdpCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(_errorMsg!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => _submit(store),
                  child: Text(
                    _isRegister ? 'Enregistrer le compte' : 'Se connecter',
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _isRegister = !_isRegister;
                    _errorMsg = null;
                  }),
                  child: Text(
                    _isRegister
                        ? 'Déjà un compte ? Se connecter'
                        : 'Pas encore de compte ? S’inscrire',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EcoCollecteStore>();

    return Scaffold(
      appBar: AppBar(
        title: Text('EcoCollecte — ${store.currentRole.label}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Assistant hors ligne',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => OfflineChatbotScreen(store: store),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () => store.logout(),
          ),
        ],
      ),
      body: _buildBodyForRole(store.currentRole),
    );
  }

  Widget _buildBodyForRole(UserRole role) {
    switch (role) {
      case UserRole.client:
        return const ClientInterface();
      case UserRole.admin:
        return const AdminInterface();
      case UserRole.eboueur:
        return const EboueurInterface();
    }
  }
}

class ClientInterface extends StatefulWidget {
  const ClientInterface({super.key});

  @override
  State<ClientInterface> createState() => _ClientInterfaceState();
}

class _ClientInterfaceState extends State<ClientInterface> {
  final _adresseCtrl = TextEditingController();
  ServiceType _selectedService = ServiceType.simple;

  @override
  void dispose() {
    _adresseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EcoCollecteStore>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Demander un service de collecte',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _adresseCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Adresse / Localisation poubelle',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<ServiceType>(
                    value: _selectedService,
                    decoration: const InputDecoration(
                      labelText: 'Choix du service',
                      border: OutlineInputBorder(),
                    ),
                    items: [ServiceType.simple, ServiceType.vip]
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text('${s.label} — ${s.tarifFcfa} FCFA'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedService = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () async {
                      if (_adresseCtrl.text.trim().isEmpty) return;
                      await store.ajouterDemande(
                        _adresseCtrl.text,
                        _selectedService,
                      );
                      _adresseCtrl.clear();
                    },
                    icon: const Icon(Icons.send),
                    label: const Text('Commander et Valider'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Mes Demandes et Paiements',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: store.items.length,
            itemBuilder: (context, idx) {
              final item = store.items[idx];
              return Card(
                child: ListTile(
                  title: Text('${item.adresse} (${item.service.label})'),
                  subtitle: Text(
                    '${item.montant} FCFA • ${item.payee ? "Payé (Validé)" : "En attente de paiement"}\nStatut : ${item.collectee ? "Collectée" : "En attente"}',
                  ),
                  trailing: item.payee
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : OutlinedButton(
                          onPressed: () => store.marquerPayee(item.id),
                          child: const Text('Payer'),
                        ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class AdminInterface extends StatefulWidget {
  const AdminInterface({super.key});

  @override
  State<AdminInterface> createState() => _AdminInterfaceState();
}

class _AdminInterfaceState extends State<AdminInterface> {
  final _expressAdresseCtrl = TextEditingController();

  @override
  void dispose() {
    _expressAdresseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EcoCollecteStore>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const TabBar(
          tabs: [
            Tab(
              icon: Icon(Icons.admin_panel_settings),
              text: 'Gestion & Express',
            ),
            Tab(icon: Icon(Icons.history), text: 'Journal (RG4)'),
          ],
        ),
        body: TabBarView(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Règle RG1 : Plafond par tournée',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Row(
                            children: [
                              Text(
                                'Max poubelles : ${store.maxPoubellesParTournee}',
                              ),
                              Expanded(
                                child: Slider(
                                  value: store.maxPoubellesParTournee
                                      .toDouble(),
                                  min: 1,
                                  max: 20,
                                  divisions: 19,
                                  onChanged: (v) => store
                                      .setMaxPoubellesParTournee(v.toInt()),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Enregistrer une demande Express (Appel/SMS)',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _expressAdresseCtrl,
                            decoration: const InputDecoration(
                              labelText:
                                  'Adresse du client Express (5 000 FCFA)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            onPressed: () async {
                              if (_expressAdresseCtrl.text.trim().isEmpty)
                                return;
                              await store.ajouterDemande(
                                _expressAdresseCtrl.text,
                                ServiceType.express,
                              );
                              _expressAdresseCtrl.clear();
                            },
                            icon: const Icon(Icons.phone_in_talk),
                            label: const Text('Créer demande Express'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Supervision des collectes',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: store.items.length,
                    itemBuilder: (context, idx) {
                      final item = store.items[idx];
                      return ListTile(
                        dense: true,
                        title: Text('${item.id} — ${item.adresse}'),
                        subtitle: Text(
                          'Type: ${item.service.label} | Payé: ${item.payee} | Collecté: ${item.collectee}',
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: store.journalLogs.length,
              itemBuilder: (context, idx) {
                return Text(
                  store.journalLogs[idx],
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class EboueurInterface extends StatelessWidget {
  const EboueurInterface({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EcoCollecteStore>();
    final tourneeItems = store.items
        .take(store.maxPoubellesParTournee)
        .toList();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          color: Colors.green.shade100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tournée du jour',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Plafond (RG1) : ${tourneeItems.length}/${store.maxPoubellesParTournee}',
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: tourneeItems.length,
            itemBuilder: (context, idx) {
              final item = tourneeItems[idx];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      CheckboxListTile(
                        value: item.collectee,
                        title: Text('${item.id} — ${item.adresse}'),
                        subtitle: Text(
                          'Service ${item.service.label} • ${item.payee ? "Payé" : "Non payé"}',
                        ),
                        onChanged: (_) => store.basculerCollectee(item.id),
                      ),
                      if (item.incidentNote != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 16, bottom: 8),
                          child: Text(
                            'Incident signalé : ${item.incidentNote}',
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () =>
                              _dialogIncident(context, store, item.id),
                          icon: const Icon(Icons.warning_amber, size: 18),
                          label: const Text(
                            'Signaler un incident',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _dialogIncident(
    BuildContext context,
    EcoCollecteStore store,
    String id,
  ) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Signaler un incident'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'Ex: Poubelle inaccessible, débordante...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.isNotEmpty) {
                store.signalerIncident(id, ctrl.text);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
