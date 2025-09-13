import 'package:flutter/material.dart';
import '../../../models/category.dart';
import '../../../services/categories_service.dart';

class SubcategorySelectPage extends StatefulWidget {
  final Category category;
  final Set<String> initiallySelected;
  final ValueChanged<Set<String>> onDone;

  const SubcategorySelectPage({
    super.key,
    required this.category,
    required this.initiallySelected,
    required this.onDone,
  });

  @override
  State<SubcategorySelectPage> createState() => _SubcategorySelectPageState();
}

class _SubcategorySelectPageState extends State<SubcategorySelectPage> {
  final CategoriesService _categoriesService = CategoriesService();
  List<Subcategory> _subcategories = [];
  bool _loading = true;
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _selected.addAll(widget.initiallySelected);
    _load();
  }

  Future<void> _load() async {
    if (widget.category.id == null) {
      setState(() => _loading = false);
      return;
    }
    final subs = await _categoriesService.getSubcategories(widget.category.id!);
    setState(() {
      _subcategories = subs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final isVerySmall = height < 650;
    final topPush = isVerySmall ? 8.0 : 16.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Select Subcategory'),
        backgroundColor: const Color(0xFF5F299E),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        top: true,
        child: Padding(
          padding: EdgeInsets.only(top: topPush, left: 12, right: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Top decorative image (keeps design, centered)
              Image.asset(
                'assets/images/shape8.png',
                width: double.infinity,
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),

              // Title chip (centered)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF5F299E).withOpacity(0.1),
                      const Color(0xFF5F299E).withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: const Color(0xFFF7B440).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: const Text(
                  'Select Your Interest',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                    letterSpacing: 0.5,
                  ),
                ),
              ),

              const SizedBox(height: 4),
              Text(
                'Swipe to explore different career paths',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                ),
              ),

              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _subcategories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final s = _subcategories[index];
                    final selected = _selected.contains(s.id ?? '');
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (s.id == null) return;
                          // Single-select: clear previous and set only this one
                          _selected
                            ..clear()
                            ..add(s.id!);
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF5F299E)
                                : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: s.colorValue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                s.iconData,
                                color: Colors.blueGrey,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2D3748),
                                    ),
                                  ),
                                  if (s.description.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      s.description,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected
                                      ? const Color(0xFF5F299E)
                                      : Colors.grey[400]!,
                                  width: 2,
                                ),
                                color: selected
                                    ? const Color(0xFF5F299E)
                                    : Colors.transparent,
                              ),
                              child: selected
                                  ? const Icon(
                                Icons.check,
                                size: 14,
                                color: Colors.white,
                              )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(60, 0, 60, 24),
                height: 56,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: (_selected.isNotEmpty)
                      ? const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFF5F299E), Color(0xFF5F299E)],
                  )
                      : null,
                  color: (_selected.isEmpty) ? Colors.grey[300] : null,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _selected.isNotEmpty
                      ? [
                    BoxShadow(
                      color: const Color(
                        0xFFF7B440,
                      ).withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                      : null,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _selected.isNotEmpty
                        ? () {
                      widget.onDone(_selected);
                      Navigator.pop(context);
                    }
                        : null,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: _selected.isNotEmpty
                                  ? Colors.white
                                  : Colors.grey[500],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: _selected.isNotEmpty
                                ? Colors.white
                                : Colors.grey[500],
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
