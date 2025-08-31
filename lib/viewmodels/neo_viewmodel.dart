
import 'package:flutter/material.dart';
import '../models/neo_item.dart';
import '../services/nasa_api_service.dart';

class NeoViewModel extends ChangeNotifier {
  final NasaApiService _apiService = NasaApiService();

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  List<NEOItem> _feedItems = [];
  List<NEOItem> get feedItems => _feedItems;

  NEOItem? _lookupResult;
  NEOItem? get lookupResult => _lookupResult;

  List<NEOItem> _browseItems = [];
  List<NEOItem> get browseItems => _browseItems;

  int _browsePage = 0;
  int get browsePage => _browsePage;

  int? _browseTotalPages;
  int? get browseTotalPages => _browseTotalPages;

  DateTime _selectedFeedDate = DateTime(2024, 1, 1);
  DateTime get selectedFeedDate => _selectedFeedDate;

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  void setSelectedFeedDate(DateTime date) {
    _selectedFeedDate = date;
    notifyListeners();
  }

  Future<void> fetchFeed() async {
    _setLoading(true);
    _setError(null);
    try {
      _feedItems = await _apiService.fetchFeed(_selectedFeedDate);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> lookupAsteroid(String id) async {
    _setLoading(true);
    _setError(null);
    _lookupResult = null;
    try {
      _lookupResult = await _apiService.lookupAsteroid(id);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> browseAsteroids({int? goTo}) async {
    final targetPage = goTo ?? _browsePage;
    _setLoading(true);
    _setError(null);
    if (goTo != null) {
      _browseItems = [];
    }

    try {
      final result = await _apiService.browseAsteroids(targetPage);
      _browseItems = result['items'] as List<NEOItem>;
      _browseTotalPages = result['totalPages'] as int?;
      _browsePage = targetPage;
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
}
