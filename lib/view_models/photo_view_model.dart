import 'package:flutter/material.dart';
import '../models/photo.dart';
import '../services/api_service.dart';

enum ViewState { initial, loading, loaded, error }

class PhotoViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  final List<Photo> _photos = [];
  final List<Photo> _favorites = [];
  
  ViewState _state = ViewState.initial;
  String _errorMessage = '';
  int _page = 1;
  static const int _limit = 20;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  String _searchQuery = '';

  List<Photo> get photos {
    if (_searchQuery.isEmpty) {
      return _photos;
    }
    return _photos
        .where((photo) => photo.author.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  List<Photo> get favorites => _favorites;
  ViewState get state => _state;
  String get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;
  String get searchQuery => _searchQuery;

  Future<void> fetchInitialPhotos() async {
    _state = ViewState.loading;
    _errorMessage = '';
    _page = 1;
    _hasMore = true;
    notifyListeners();

    try {
      final fetched = await _apiService.fetchPhotos(page: _page, limit: _limit);
      _photos.clear();
      _photos.addAll(fetched);
      
      if (fetched.length < _limit) {
        _hasMore = false;
      }
      
      _state = ViewState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = ViewState.error;
    }
    notifyListeners();
  }

 
  Future<void> loadMorePhotos() async {
    if (_isLoadingMore || !_hasMore || _state == ViewState.loading) return;

    _isLoadingMore = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _page++;
      final fetched = await _apiService.fetchPhotos(page: _page, limit: _limit);
      
      if (fetched.isEmpty) {
        _hasMore = false;
      } else {
        _photos.addAll(fetched);
        if (fetched.length < _limit) {
          _hasMore = false;
        }
      }
    } catch (e) {
      _page--; 
      _errorMessage = 'Failed to load more photos. Tap to retry.';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  
  Future<void> refreshPhotos() async {
    _page = 1;
    _hasMore = true;
    _errorMessage = '';
    try {
      final fetched = await _apiService.fetchPhotos(page: _page, limit: _limit);
      _photos.clear();
      _photos.addAll(fetched);
      if (fetched.length < _limit) {
        _hasMore = false;
      }
      _state = ViewState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  
  void toggleFavorite(Photo photo) {
    final isFav = _favorites.any((element) => element.id == photo.id);
    if (isFav) {
      _favorites.removeWhere((element) => element.id == photo.id);
    } else {
      _favorites.add(photo);
    }
    notifyListeners();
  }

  bool isFavorite(Photo photo) {
    return _favorites.any((element) => element.id == photo.id);
  }
}
