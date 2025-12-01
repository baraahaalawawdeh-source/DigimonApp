import 'package:flutter/foundation.dart';

import '../api/digimon_api.dart';
import '../model/digimon.dart';

class DigimonController extends ChangeNotifier {
  final DigimonApi api;

  DigimonController({required this.api});

  bool isLoading = false;
  String? errorMessage;

  List<Digimon> allDigimons = [];
  List<Digimon> visibleDigimons = [];

  int currentPage = 1;
  int pageSize = 4;

  bool isSearching = false;
  String currentQuery = '';

  final Set<String> selectedNames = {};

  bool isSelected(Digimon d) => selectedNames.contains(d.name);

  Future<void> loadDigimons() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      allDigimons = await api.fetchAllDigimons();

      if (allDigimons.isNotEmpty) {
        pageSize = (allDigimons.length / 10).ceil();
      } else {
        pageSize = 4;
      }

      isLoading = false;
      isSearching = false;
      currentQuery = '';
      currentPage = 1;
      applyPagination();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString();
      visibleDigimons = [];
    }

    notifyListeners();
  }

  void applyPagination() {
    if (allDigimons.isEmpty) {
      visibleDigimons = [];
      return;
    }

    final startIndex = (currentPage - 1) * pageSize;
    int endIndex = startIndex + pageSize;

    if (startIndex >= allDigimons.length) {
      currentPage = 1;
    }

    if (endIndex > allDigimons.length) {
      endIndex = allDigimons.length;
    }

    visibleDigimons = allDigimons.sublist(startIndex, endIndex);
  }

  int get totalPages {
    if (allDigimons.isEmpty) return 1;
    return (allDigimons.length / pageSize).ceil();
  }

  void goToNextPage() {
    if (!isSearching && currentPage < totalPages) {
      currentPage++;
      applyPagination();
      notifyListeners();
    }
  }

  void goToPreviousPage() {
    if (!isSearching && currentPage > 1) {
      currentPage--;
      applyPagination();
      notifyListeners();
    }
  }

  Future<void> searchByName(String query) async {
    currentQuery = query.trim();

    if (currentQuery.isEmpty) {
      isSearching = false;
      currentPage = 1;
      applyPagination();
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
        visibleDigimons = allDigimons
            .where((d) => d.name.toLowerCase().contains(lower))
            .toList();
      }
    } catch (_) {
      visibleDigimons = allDigimons
          .where((d) => d.name.toLowerCase().contains(lower))
          .toList();
    } finally {
      isLoading = false;
    }

    notifyListeners();
  }

  void toggleSelection(Digimon digimon) {
    if (selectedNames.contains(digimon.name)) {
      selectedNames.remove(digimon.name);
    } else {
      selectedNames.add(digimon.name);
    }
    notifyListeners();
  }
}
