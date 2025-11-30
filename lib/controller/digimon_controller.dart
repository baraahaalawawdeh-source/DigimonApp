import 'package:flutter/foundation.dart';

import '../api/digimon_api.dart';
import '../model/digimon.dart';

class DigimonController extends ChangeNotifier {
  final DigimonApi api;

  DigimonController({required this.api});

  bool isLoading = false;
  String? errorMessage;

  List<Digimon> _allDigimons = [];
  List<Digimon> visibleDigimons = [];

  int currentPage = 1;
  int pageSize = 4;

  bool isSearching = false;
  String currentQuery = '';

  final Set<String> _selectedNames = {};

  bool isSelected(Digimon d) => _selectedNames.contains(d.name);

  Future<void> loadDigimons() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _allDigimons = await api.fetchAllDigimons();

      if (_allDigimons.isNotEmpty) {
        pageSize = (_allDigimons.length / 10).ceil();
      } else {
        pageSize = 4;
      }

      isLoading = false;
      isSearching = false;
      currentQuery = '';
      currentPage = 1;
      _applyPagination();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString();
      visibleDigimons = [];
    }

    notifyListeners();
  }

  void _applyPagination() {
    if (_allDigimons.isEmpty) {
      visibleDigimons = [];
      return;
    }

    final startIndex = (currentPage - 1) * pageSize;
    int endIndex = startIndex + pageSize;

    if (startIndex >= _allDigimons.length) {
      currentPage = 1;
    }

    if (endIndex > _allDigimons.length) {
      endIndex = _allDigimons.length;
    }

    visibleDigimons = _allDigimons.sublist(startIndex, endIndex);
  }

  int get totalPages {
    if (_allDigimons.isEmpty) return 1;
    return (_allDigimons.length / pageSize).ceil();
  }

  void goToNextPage() {
    if (!isSearching && currentPage < totalPages) {
      currentPage++;
      _applyPagination();
      notifyListeners();
    }
  }

  void goToPreviousPage() {
    if (!isSearching && currentPage > 1) {
      currentPage--;
      _applyPagination();
      notifyListeners();
    }
  }

  Future<void> searchByName(String query) async {
    currentQuery = query.trim();

    if (currentQuery.isEmpty) {
      isSearching = false;
      currentPage = 1;
      _applyPagination();
      notifyListeners();
      return;
    }

    isLoading = true;
    errorMessage = null;
    isSearching = true;
    currentPage = 1;
    notifyListeners();

    final lower = currentQuery.toLowerCase();

    try {
      final apiResults = await api.fetchDigimonsByName(lower);

      if (apiResults.isNotEmpty) {
        visibleDigimons = apiResults;
      } else {
        visibleDigimons = _allDigimons
            .where((d) => d.name.toLowerCase().contains(lower))
            .toList();
      }
    } catch (_) {
      visibleDigimons = _allDigimons
          .where((d) => d.name.toLowerCase().contains(lower))
          .toList();
    } finally {
      isLoading = false;
    }

    notifyListeners();
  }

  void toggleSelection(Digimon digimon) {
    if (_selectedNames.contains(digimon.name)) {
      _selectedNames.remove(digimon.name);
    } else {
      _selectedNames.add(digimon.name);
    }
    notifyListeners();
  }
}
