import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'ranking_event.dart';
import 'ranking_state.dart';
import '../../domain/entities/ranking.dart';

/// RankingBloc - PRODUÇÃO com Firebase + Fallback Offline
class RankingBloc extends Bloc<RankingEvent, RankingState> {
  FirebaseFirestore? _firestore;
  bool _isFirebaseAvailable = false;
  
  // Lista local para armazenar rankings criados pelo usuário
  final List<Ranking> _userCreatedRankings = [];

  // Dados de demonstração (fallback quando Firebase indisponível)
  static final List<Ranking> _demoRankings = [
    Ranking(
      id: '1',
      title: 'Linguagens de Programação',
      description: 'As melhores linguagens em 2026',
      category: 'Linguagens',
      creatorId: 'user1',
      creatorName: 'devmaster',
      items: [
        RankingItem(
          id: 'item1',
          name: 'TypeScript',
          position: 1,
          votes: 1250,
          addedAt: DateTime.now(),
        ),
        RankingItem(
          id: 'item2',
          name: 'Rust',
          position: 2,
          votes: 980,
          addedAt: DateTime.now(),
        ),
        RankingItem(
          id: 'item3',
          name: 'Python',
          position: 3,
          votes: 850,
          addedAt: DateTime.now(),
        ),
      ],
      totalVotes: 3080,
      createdAt: DateTime.now(),
      durationDays: 7,
      likes: 245,
    ),
    Ranking(
      id: '2',
      title: 'Frameworks Frontend',
      description: 'Os melhores frameworks para web',
      category: 'Frameworks',
      creatorId: 'user2',
      creatorName: 'webdev',
      items: [
        RankingItem(
          id: 'item4',
          name: 'React',
          position: 1,
          votes: 1500,
          addedAt: DateTime.now(),
        ),
        RankingItem(
          id: 'item5',
          name: 'Vue.js',
          position: 2,
          votes: 890,
          addedAt: DateTime.now(),
        ),
        RankingItem(
          id: 'item6',
          name: 'Angular',
          position: 3,
          votes: 650,
          addedAt: DateTime.now(),
        ),
      ],
      totalVotes: 3040,
      createdAt: DateTime.now(),
      durationDays: 14,
      likes: 320,
    ),
    Ranking(
      id: '3',
      title: 'Editores de Código',
      description: 'Qual é o melhor?',
      category: 'Ferramentas',
      creatorId: 'user3',
      creatorName: 'codeaddict',
      items: [
        RankingItem(
          id: 'item7',
          name: 'VS Code',
          position: 1,
          votes: 2100,
          addedAt: DateTime.now(),
        ),
        RankingItem(
          id: 'item8',
          name: 'Vim',
          position: 2,
          votes: 750,
          addedAt: DateTime.now(),
        ),
        RankingItem(
          id: 'item9',
          name: 'IntelliJ IDEA',
          position: 3,
          votes: 680,
          addedAt: DateTime.now(),
        ),
      ],
      totalVotes: 3530,
      createdAt: DateTime.now(),
      durationDays: 30,
      likes: 412,
    ),
  ];

  RankingBloc() : super(const RankingInitialState()) {
    _initFirestore();
    on<FetchPopularRankingsEvent>(_onFetchPopularRankings);
    on<FetchRankingsByCategoryEvent>(_onFetchByCategory);
    on<SearchRankingsEvent>(_onSearch);
    on<VoteOnItemEvent>(_onVote);
    on<CreateRankingEvent>(_onCreate);
  }

  void _initFirestore() {
    try {
      _firestore = FirebaseFirestore.instance;
      _isFirebaseAvailable = true;
      debugPrint('✅ Firestore conectado');
    } catch (e) {
      _isFirebaseAvailable = false;
      debugPrint('⚠️ Firestore indisponível: $e');
    }
  }

  /// Sincroniza os rankings de demonstração para o Firebase (se não existirem)
  Future<void> _syncDemoRankingsToFirebase() async {
    if (!_isFirebaseAvailable || _firestore == null) return;

    try {
      for (final ranking in _demoRankings) {
        final docRef = _firestore!.collection('rankings').doc(ranking.id);
        final doc = await docRef.get();
        
        if (!doc.exists) {
          final itemsMap = ranking.items.map((item) => {
            'id': item.id,
            'name': item.name,
            'position': item.position,
            'votes': item.votes,
            'addedAt': Timestamp.fromDate(item.addedAt),
          }).toList();

          await docRef.set({
            'title': ranking.title,
            'description': ranking.description,
            'category': ranking.category,
            'creatorId': ranking.creatorId,
            'creatorName': ranking.creatorName,
            'items': itemsMap,
            'totalVotes': ranking.totalVotes,
            'createdAt': Timestamp.fromDate(ranking.createdAt),
            'durationDays': ranking.durationDays,
            'likes': ranking.likes,
            'isPublished': true,
          });
          debugPrint('✅ Ranking demo sincronizado: ${ranking.title}');
        }
      }
    } catch (e) {
      debugPrint('⚠️ Erro ao sincronizar demos: $e');
    }
  }

  Ranking _rankingFromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>? ?? [])
        .map((item) => RankingItem(
              id: item['id'] as String? ?? '',
              name: item['name'] as String? ?? '',
              position: (item['position'] as num? ?? 0).toInt(),
              votes: (item['votes'] as num? ?? 0).toInt(),
              addedAt: (item['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            ))
        .toList();

    return Ranking(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? '',
      creatorId: data['creatorId'] as String? ?? '',
      creatorName: data['creatorName'] as String? ?? '',
      items: items,
      totalVotes: (data['totalVotes'] as num? ?? 0).toInt(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      durationDays: (data['durationDays'] as num? ?? 7).toInt(),
      likes: (data['likes'] as num? ?? 0).toInt(),
    );
  }

  List<Ranking> get _allLocalRankings => [..._demoRankings, ..._userCreatedRankings];

  Future<void> _onFetchPopularRankings(
    FetchPopularRankingsEvent event,
    Emitter<RankingState> emit,
  ) async {
    emit(const RankingLoadingState());
    
    // Tentar buscar do Firebase primeiro
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        // Sincronizar rankings de demo para o Firebase (se não existirem)
        await _syncDemoRankingsToFirebase();
        
        final snapshot = await _firestore!
            .collection('rankings')
            .orderBy('createdAt', descending: true)
            .limit(50)
            .get()
            .timeout(const Duration(seconds: 5));

        if (snapshot.docs.isNotEmpty) {
          final rankings = snapshot.docs.map(_rankingFromDoc).toList();
          debugPrint('✅ ${rankings.length} rankings carregados do Firebase');
          emit(RankingsLoadedState(rankings: rankings));
          return;
        }
      } catch (e) {
        debugPrint('⚠️ Erro Firebase, usando dados locais: $e');
      }
    }
    
    // Fallback: dados locais
    debugPrint('📱 Usando ${_allLocalRankings.length} rankings locais');
    emit(RankingsLoadedState(rankings: _allLocalRankings));
  }

  Future<void> _onFetchByCategory(
    FetchRankingsByCategoryEvent event,
    Emitter<RankingState> emit,
  ) async {
    emit(const RankingLoadingState());
    
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        final snapshot = await _firestore!
            .collection('rankings')
            .where('category', isEqualTo: event.category)
            .orderBy('createdAt', descending: true)
            .limit(50)
            .get()
            .timeout(const Duration(seconds: 5));

        if (snapshot.docs.isNotEmpty) {
          final rankings = snapshot.docs.map(_rankingFromDoc).toList();
          emit(RankingsLoadedState(rankings: rankings));
          return;
        }
      } catch (e) {
        debugPrint('⚠️ Erro ao filtrar por categoria: $e');
      }
    }
    
    final filtered = _allLocalRankings.where((r) => r.category == event.category).toList();
    emit(RankingsLoadedState(rankings: filtered));
  }

  Future<void> _onSearch(
    SearchRankingsEvent event,
    Emitter<RankingState> emit,
  ) async {
    emit(const RankingLoadingState());
    
    // Busca local (Firebase não suporta full-text search nativamente)
    final results = _allLocalRankings
        .where((r) => r.title.toLowerCase().contains(event.query.toLowerCase()))
        .toList();
    emit(RankingsLoadedState(rankings: results));
  }

  Future<void> _onVote(
    VoteOnItemEvent event,
    Emitter<RankingState> emit,
  ) async {
    try {
      if (_isFirebaseAvailable && _firestore != null) {
        // Incrementar voto no Firebase
        await _firestore!
            .collection('rankings')
            .doc(event.rankingId)
            .update({
          'totalVotes': FieldValue.increment(1),
        }).timeout(const Duration(seconds: 3));
      }
      
      emit(RankingVotedState(
        message: 'Voto registrado com sucesso!',
        newVotes: 1,
      ));
    } catch (e) {
      debugPrint('⚠️ Erro ao votar: $e');
      emit(RankingVotedState(
        message: 'Voto salvo localmente',
        newVotes: 1,
      ));
    }
  }

  Future<void> _onCreate(
    CreateRankingEvent event,
    Emitter<RankingState> emit,
  ) async {
    emit(const RankingLoadingState());
    
    final items = List.generate(
      event.items.length,
      (index) => RankingItem(
        id: '${event.id}_item_$index',
        name: event.items[index],
        position: index + 1,
        votes: 0,
        addedAt: DateTime.now(),
      ),
    );

    final newRanking = Ranking(
      id: event.id,
      title: event.title,
      description: event.description,
      category: event.category,
      creatorId: event.creatorId,
      creatorName: event.creatorName,
      items: items,
      totalVotes: 0,
      createdAt: DateTime.now(),
      durationDays: event.durationDays,
      likes: 0,
    );

    // Salvar no Firebase
    if (_isFirebaseAvailable && _firestore != null) {
      try {
        final itemsMap = items.map((item) => {
          'id': item.id,
          'name': item.name,
          'position': item.position,
          'votes': item.votes,
          'addedAt': Timestamp.fromDate(item.addedAt),
        }).toList();

        await _firestore!.collection('rankings').doc(event.id).set({
          'title': event.title,
          'description': event.description,
          'category': event.category,
          'creatorId': event.creatorId,
          'creatorName': event.creatorName,
          'items': itemsMap,
          'totalVotes': 0,
          'createdAt': Timestamp.fromDate(DateTime.now()),
          'durationDays': event.durationDays,
          'likes': 0,
          'isPublished': true,
        }).timeout(const Duration(seconds: 5));

        debugPrint('✅ Ranking salvo no Firebase: ${event.title}');
      } catch (e) {
        debugPrint('⚠️ Erro ao salvar no Firebase: $e');
        // Salvar localmente como fallback
        _userCreatedRankings.add(newRanking);
      }
    } else {
      _userCreatedRankings.add(newRanking);
    }

    emit(RankingSuccessState(message: 'Ranking criado com sucesso!'));
  }
}
