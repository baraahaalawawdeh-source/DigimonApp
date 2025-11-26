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

  // pagination
  int currentPage = 1;
  final int pageSize = 4; // 4 كروت في الصفحة

  // search
  bool isSearching = false;
  String currentQuery = '';

  // الكروت اللي تحولت للّون الأحمر
  final Set<String> _selectedNames = {};

  bool isSelected(Digimon d) => _selectedNames.contains(d.name);

  Future<void> loadDigimons() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _allDigimons = await api.fetchAllDigimons();
      isLoading = false;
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
    if (isSearching && currentQuery.isNotEmpty) {
      _applySearch(currentQuery);
      return;
    }

    isSearching = false;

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

  void searchByName(String query) {
    currentQuery = query.trim();

    if (currentQuery.isEmpty) {
      isSearching = false;
      currentPage = 1;
      _applyPagination();
    } else {
      isSearching = true;
      _applySearch(currentQuery);
    }

    notifyListeners();
  }

  void _applySearch(String query) {
    final lower = query.toLowerCase();
    visibleDigimons = _allDigimons
        .where((d) => d.name.toLowerCase().contains(lower))
        .toList();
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
