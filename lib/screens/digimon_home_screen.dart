import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../controller/digimon_controller.dart';
import '../model/digimon.dart';

class DigimonHomeScreen extends StatefulWidget {
  const DigimonHomeScreen({super.key});

  @override
  State<DigimonHomeScreen> createState() => _DigimonHomeScreenState();
}

class _DigimonHomeScreenState extends State<DigimonHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DigimonController>().loadDigimons();
    });

    _searchFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DigimonController>();

    final bool isSearchActive = _searchFocusNode.hasFocus;
    final Color searchBorderColor = isSearchActive
        ? const Color(0xFF1E88E5)
        : const Color(0xFFDB2515);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 428),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 35),
                  Center(
                    child: SizedBox(
                      width: 295,
                      height: 30,
                      child: const FittedBox(
                        fit: BoxFit.contain,
                        child: Text(
                          'DIGIMON',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 65,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF6B700E),
                            height: 18 / 65,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 45),
                  Align(
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: 344,
                      height: 53,
                      child: Row(
                        children: [
                          Container(
                            width: 262,
                            height: 45,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF8FF),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: searchBorderColor,
                                width: 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x33000000),
                                  offset: Offset(0, 1),
                                  blurRadius: 2,
                                ),
                                BoxShadow(
                                  color: Color(0x1A000000),
                                  offset: Offset(0, 0.1),
                                  blurRadius: 0.3,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            alignment: Alignment.centerLeft,
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocusNode,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF757575),
                              ),
                              decoration: const InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: 'DIGIMON NAME',
                                hintStyle: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF757575),
                                ),
                              ),
                              onSubmitted: (value) {
                                controller.searchByName(value);
                              },
                            ),
                          ),
                          const SizedBox(width: 15),
                          GestureDetector(
                            onTap: () {
                              controller.searchByName(_searchController.text);
                              FocusScope.of(context).unfocus();
                            },
                            child: Container(
                              width: 67,
                              height: 53,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF8FF),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: searchBorderColor,
                                  width: 2,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x33000000),
                                    offset: Offset(0, 1),
                                    blurRadius: 2,
                                  ),
                                  BoxShadow(
                                    color: Color(0x1A000000),
                                    offset: Offset(0, 0.1),
                                    blurRadius: 0.3,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/icons/search_racket.png',
                                  width: 36,
                                  height: 36,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        if (controller.isLoading) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          );
                        }

                        if (controller.errorMessage != null) {
                          return Center(
                            child: Text(
                              controller.errorMessage!,
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }

                        if (controller.visibleDigimons.isEmpty) {
                          return const Center(
                            child: Text(
                              'No Digimon found.',
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.only(bottom: 50, top: 8),
                          itemCount: controller.visibleDigimons.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 45),
                          itemBuilder: (context, index) {
                            final digimon = controller.visibleDigimons[index];
                            final isSelected = controller.isSelected(digimon);

                            return Align(
                              alignment: Alignment.center,
                              child: _buildDigimonCard(
                                digimon,
                                isSelected,
                                controller,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12, top: 8),
                      width: 199,
                      height: 40,
                      decoration: const BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x0D101828),
                            offset: Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _PageSegment(
                              isFirst: true,
                              isLast: false,
                              backgroundColor: Colors.white,
                              onTap:
                                  controller.currentPage > 1 &&
                                      !controller.isSearching
                                  ? controller.goToPreviousPage
                                  : null,
                              child: SvgPicture.asset(
                                'assets/icons/arrow_left.svg',
                                width: 16,
                                height: 16,
                                colorFilter: ColorFilter.mode(
                                  controller.currentPage > 1 &&
                                          !controller.isSearching
                                      ? const Color(0xFF101828)
                                      : const Color(0xFFCDD2E0),
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: _PageSegment(
                              isFirst: false,
                              isLast: false,
                              backgroundColor: const Color(0xFFF9FAFB),
                              child: Center(
                                child: Text(
                                  controller.currentPage.toString(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'Roboto',
                                    color: Color(0xFF101828),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: _PageSegment(
                              isFirst: false,
                              isLast: true,
                              backgroundColor: Colors.white,
                              onTap:
                                  (!controller.isSearching &&
                                      controller.currentPage <
                                          controller.totalPages)
                                  ? controller.goToNextPage
                                  : null,
                              child: SvgPicture.asset(
                                'assets/icons/arrow_right.svg',
                                width: 16,
                                height: 16,
                                colorFilter: ColorFilter.mode(
                                  (!controller.isSearching &&
                                          controller.currentPage <
                                              controller.totalPages)
                                      ? const Color(0xFF101828)
                                      : const Color(0xFFCDD2E0),
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDigimonCard(
    Digimon digimon,
    bool isSelected,
    DigimonController controller,
  ) {
    final Color shadowColor = isSelected
        ? const Color(0xC4DB2515)
        : const Color(0xC4646A0D);

    return GestureDetector(
      onTap: () => controller.toggleSelection(digimon),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: 344,
          height: 372,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  offset: const Offset(0, 30),
                  blurRadius: 42,
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                const SizedBox(height: 21),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    digimon.name.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                      height: 18 / 40,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: 217,
                      child: Image.network(
                        digimon.img,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(Icons.error),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    digimon.level.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                      height: 18 / 24,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageSegment extends StatelessWidget {
  final Widget child;
  final bool isFirst;
  final bool isLast;
  final Color backgroundColor;
  final VoidCallback? onTap;

  const _PageSegment({
    required this.child,
    required this.backgroundColor,
    this.isFirst = false,
    this.isLast = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.only(
      topLeft: isFirst ? const Radius.circular(8) : Radius.zero,
      bottomLeft: isFirst ? const Radius.circular(8) : Radius.zero,
      topRight: isLast ? const Radius.circular(8) : Radius.zero,
      bottomRight: isLast ? const Radius.circular(8) : Radius.zero,
    );

    final segment = Container(
      height: 40,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Center(child: child),
    );

    if (onTap == null) return segment;

    return GestureDetector(onTap: onTap, child: segment);
  }
}
