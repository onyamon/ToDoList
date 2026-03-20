import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/todo_model.dart';
import '../services/todo_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TodoService _service = TodoService();
  final Uuid _uuid = const Uuid();

  List<TodoModel> _allTodos = [];
  bool _isLoading = true;

  static const Color primaryRed = Color(0xFFE53935);
  static const Color secondaryYellow = Color(0xFFFFD600);
  static const Color accentBlack = Color(0xFF111111);
  static const Color bgWhite = Color(0xFFFFFFFF);
  static const Color textGray = Color(0xFF666666);

  List<TodoModel> get _pending =>
      _allTodos.where((t) => !t.isCompleted).toList();
  List<TodoModel> get _completed =>
      _allTodos.where((t) => t.isCompleted).toList();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final todos = await _service.loadTodos();
    setState(() {
      _allTodos = todos;
      _isLoading = false;
    });
  }

  Future<void> _saveData() async {
    await _service.saveTodos(_allTodos);
  }

  void _addTodo(String title) {
    setState(() {
      _allTodos.add(TodoModel(
        id: _uuid.v4(),
        title: title,
        createdAt: DateTime.now(),
      ));
    });
    _saveData();
  }

  void _toggleTodo(String id) {
    setState(() {
      final i = _allTodos.indexWhere((t) => t.id == id);
      if (i != -1) _allTodos[i].isCompleted = !_allTodos[i].isCompleted;
    });
    _saveData();
  }

  void _deleteTodo(String id) {
    setState(() => _allTodos.removeWhere((t) => t.id == id));
    _saveData();
  }

  void _editTodo(String id, String newTitle) {
    setState(() {
      final i = _allTodos.indexWhere((t) => t.id == id);
      if (i != -1) _allTodos[i].title = newTitle;
    });
    _saveData();
  }

  // ── Glass Box Helper ──
Widget _glass({
    required Widget child,
    double opacity = 0.72,
    double radius = 20,
    EdgeInsets padding = const EdgeInsets.all(20),
    Color color = Colors.white,
    Border? border,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        children: [
          // Frosted layer 1 — white base
          Container(
            decoration: BoxDecoration(
              color: color.withOpacity(opacity),
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
          // Frosted layer 2 — subtle gradient shimmer
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.25),
                  Colors.white.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Border + shadow wrapper
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: border ??
                  Border.all(
                      color: Colors.white.withOpacity(0.55), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 28,
                  spreadRadius: 0,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: padding,
            child: child,
          ),
        ],
      ),
    );
  }

  // ============ DIALOGS ============

void _showAddDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding:
            const EdgeInsets.symmetric(horizontal: 200, vertical: 240),
        child: _glass(
          color: Colors.white,
          opacity: 0.88,
          radius: 24,
          padding: const EdgeInsets.all(20),
          border: Border.all(
              color: primaryRed.withOpacity(0.25), width: 1.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header เล็กลง
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: primaryRed,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add_rounded,
                        color: bgWhite, size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Text('เพิ่มงานใหม่',
                      style: TextStyle(
                          color: accentBlack,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 14),
              // Input
              TextField(
                controller: controller,
                autofocus: true,
                style: const TextStyle(
                    color: accentBlack,
                    fontSize: 14,
                    fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  hintText: 'ชื่องานที่ต้องทำ...',
                  hintStyle: TextStyle(
                      color: Colors.grey[400], fontSize: 13),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide:
                        const BorderSide(color: primaryRed, width: 1.5),
                  ),
                  prefixIcon: const Icon(Icons.circle,
                      color: primaryRed, size: 8),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 12),
                  isDense: true,
                ),
                onSubmitted: (v) {
                  if (v.trim().isNotEmpty) {
                    _addTodo(v.trim());
                    Navigator.pop(ctx);
                  }
                },
              ),
              const SizedBox(height: 14),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                          side: BorderSide(
                              color: Colors.grey[300]!, width: 1.2),
                        ),
                      ),
                      child: const Text('ยกเลิก',
                          style: TextStyle(
                              color: textGray,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (controller.text.trim().isNotEmpty) {
                          _addTodo(controller.text.trim());
                          Navigator.pop(ctx);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryRed,
                        foregroundColor: bgWhite,
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50)),
                        elevation: 0,
                      ),
                      child: const Text('เพิ่มงาน',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

void _showEditDialog(TodoModel todo) {
    final controller = TextEditingController(text: todo.title);
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding:
            const EdgeInsets.symmetric(horizontal: 120, vertical: 260),
        child: _glass(
          color: Colors.white,
          opacity: 0.92,
          radius: 28,
          border: Border.all(
              color: secondaryYellow.withOpacity(0.5), width: 1.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: secondaryYellow,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.edit_rounded,
                        color: accentBlack, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text('แก้ไขงาน',
                      style: TextStyle(
                          color: accentBlack,
                          fontSize: 19,
                          fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                autofocus: true,
                style: const TextStyle(color: accentBlack),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: const BorderSide(
                        color: secondaryYellow, width: 2),
                  ),
                  prefixIcon: const Icon(Icons.circle,
                      color: secondaryYellow, size: 10),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 14),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                          side: BorderSide(
                              color: Colors.grey[300]!, width: 1.5),
                        ),
                      ),
                      child: const Text('ยกเลิก',
                          style: TextStyle(color: textGray)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (controller.text.trim().isNotEmpty) {
                          _editTodo(todo.id, controller.text.trim());
                          Navigator.pop(ctx);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: secondaryYellow,
                        foregroundColor: accentBlack,
                        padding:
                            const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50)),
                        elevation: 0,
                      ),
                      child: const Text('บันทึก',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

void _showDeleteConfirm(String id) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(
            horizontal: 120, vertical: 260),
        child: _glass(
          color: Colors.white,
          opacity: 0.95,
          radius: 20,
          padding: const EdgeInsets.all(20),
          border: Border.all(
              color: primaryRed.withOpacity(0.3), width: 1.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primaryRed.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_outline_rounded,
                    color: primaryRed, size: 22),
              ),
              const SizedBox(height: 10),
              const Text('ลบงานนี้?',
                  style: TextStyle(
                      color: accentBlack,
                      fontSize: 15,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('ไม่สามารถกู้คืนได้',
                  style: TextStyle(
                      color: Colors.grey[500], fontSize: 11)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                          side: BorderSide(
                              color: Colors.grey[300]!, width: 1.2),
                        ),
                      ),
                      child: const Text('ยกเลิก',
                          style: TextStyle(
                              color: textGray, fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _deleteTodo(id);
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryRed,
                        foregroundColor: bgWhite,
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50)),
                        elevation: 0,
                      ),
                      child: const Text('ลบ',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  // ============ BUILD ============

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── พื้นหลัง Mickey จางมาก ──
          Positioned.fill(
            child: Image.asset(
              'assets/images/mickey_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // ── White overlay ทำให้รูปจางลง ──
          Positioned.fill(
            child: Container(
              color: Colors.white.withOpacity(0.55),
            ),
          ),
          // ── Red tint นิดหน่อย ──
          Positioned.fill(
            child: Container(
              color: primaryRed.withOpacity(0.04),
            ),
          ),
          // ── UI Content ──
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: primaryRed))
                      : TabBarView(
                          controller: _tabController,
                          children: [
                            _buildList(_pending, false),
                            _buildList(_completed, true),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: _showAddDialog,
        backgroundColor: accentBlack,
        foregroundColor: bgWhite,
        elevation: 6,
        child: const Icon(Icons.add_rounded, size: 20),
      ),
    );
  }

  // ====== Header ======
  Widget _buildHeader() {
    final done = _completed.length;
    final total = _allTodos.length;
    final percent = total == 0 ? 0.0 : done / total;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: _glass(
        color: Colors.white,
        opacity: 0.78,
        radius: 24,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left: Mickey ears + Title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Mickey ears
                      Row(
                        children: [
                          Container(
                            width: 13,
                            height: 13,
                            decoration: const BoxDecoration(
                              color: accentBlack,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            width: 13,
                            height: 13,
                            decoration: const BoxDecoration(
                              color: accentBlack,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // ── เปลี่ยนจาก My Tasks เป็น TO DO LIST ──
                      const Text(
                        'TO DO LIST',
                        style: TextStyle(
                          color: accentBlack,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Stats row
                      Row(
                        children: [
                          _statChip(
                            label: 'ค้างอยู่',
                            value: '${_pending.length}',
                            color: primaryRed,
                          ),
                          const SizedBox(width: 8),
                          _statChip(
                            label: 'เสร็จแล้ว',
                            value: '$done',
                            color: const Color(0xFF43A047),
                          ),
                          const SizedBox(width: 8),
                          // Progress bar แทน % circle
                          const SizedBox.shrink(),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // ── Tab Bar ──
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.06),
                borderRadius: BorderRadius.circular(50),
              ),
              padding: const EdgeInsets.all(4),
              child: TabBar(
                controller: _tabController,
                labelColor: bgWhite,
                unselectedLabelColor: textGray,
                indicator: BoxDecoration(
                  color: accentBlack,
                  borderRadius: BorderRadius.circular(50),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13),
                unselectedLabelStyle:
                    const TextStyle(fontSize: 13),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.pending_actions_rounded,
                            size: 15),
                        const SizedBox(width: 6),
                        Text('ค้างอยู่ (${_pending.length})'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            size: 15),
                        const SizedBox(width: 6),
                        Text('เสร็จแล้ว ($done)'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // Stat chip เล็ก ๆ
  Widget _statChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            '$value $label',
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ====== List ======
 Widget _buildList(List<TodoModel> todos, bool isCompleted) {
    if (todos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey[300]!, width: 2),
              ),
              child: Icon(
                isCompleted
                    ? Icons.check_circle_outline_rounded
                    : Icons.inbox_outlined,
                size: 34,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isCompleted ? 'ยังไม่มีงานที่เสร็จ' : 'ไม่มีงานค้างอยู่!',
              style: const TextStyle(
                color: accentBlack,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isCompleted
                  ? 'ติ๊กงานเพื่อย้ายมาที่นี่'
                  : 'กด "+ เพิ่มงาน" เพื่อเริ่มต้น',
              style: const TextStyle(color: textGray, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      itemCount: todos.length,
      itemBuilder: (ctx, i) => _buildCard(todos[i]),
    );
  }

  // ====== Card ======
  Widget _buildCard(TodoModel todo) {
    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: primaryRed,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_rounded,
            color: bgWhite, size: 24),
      ),
      confirmDismiss: (_) async {
        bool confirmed = false;
        await showDialog(
          context: context,
          builder: (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
                horizontal: 40, vertical: 40),
            child: _glass(
              color: Colors.white,
              opacity: 0.93,
              radius: 24,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.delete_outline_rounded,
                      color: primaryRed, size: 40),
                  const SizedBox(height: 12),
                  const Text('ลบงานนี้?',
                      style: TextStyle(
                          color: accentBlack,
                          fontSize: 17,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(50),
                              side: BorderSide(
                                  color: Colors.grey[300]!,
                                  width: 1.5),
                            ),
                          ),
                          child: const Text('ยกเลิก',
                              style:
                                  TextStyle(color: textGray)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            confirmed = true;
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryRed,
                            foregroundColor: bgWhite,
                            padding: const EdgeInsets.symmetric(
                                vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(50)),
                            elevation: 0,
                          ),
                          child: const Text('ลบเลย',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        return confirmed;
      },
      onDismissed: (_) => _deleteTodo(todo.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: todo.isCompleted
              ? Colors.white.withOpacity(0.45)
              : Colors.white.withOpacity(0.78),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: todo.isCompleted
                ? Colors.grey.withOpacity(0.2)
                : Colors.white.withOpacity(0.6),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                  todo.isCompleted ? 0.03 : 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 8),
          leading: GestureDetector(
            onTap: () => _toggleTodo(todo.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    todo.isCompleted ? primaryRed : Colors.white,
                border: Border.all(
                  color: todo.isCompleted
                      ? primaryRed
                      : Colors.grey[350]!,
                  width: 2,
                ),
                boxShadow: todo.isCompleted
                    ? [
                        BoxShadow(
                          color: primaryRed.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : [],
              ),
              child: todo.isCompleted
                  ? const Icon(Icons.check_rounded,
                      color: bgWhite, size: 18)
                  : null,
            ),
          ),
          title: Text(
            todo.title,
            style: TextStyle(
              color: todo.isCompleted
                  ? Colors.grey[400]
                  : accentBlack,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              decoration: todo.isCompleted
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              decorationColor: Colors.grey[400],
              decorationThickness: 2,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: todo.isCompleted
                        ? Colors.grey[300]
                        : secondaryYellow,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  _formatDate(todo.createdAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: todo.isCompleted
                        ? Colors.grey[400]
                        : textGray,
                  ),
                ),
              ],
            ),
          ),
          trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!todo.isCompleted)
                  GestureDetector(
                    onTap: () => _showEditDialog(todo),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: secondaryYellow.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: secondaryYellow.withOpacity(0.4),
                            width: 1.2),
                      ),
                      child: const Icon(Icons.edit_rounded,
                          color: accentBlack, size: 15),
                    ),
                  ),
                if (!todo.isCompleted) const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _showDeleteConfirm(todo.id),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: primaryRed.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: primaryRed.withOpacity(0.3),
                          width: 1.2),
                    ),
                    child: const Icon(Icons.delete_rounded,
                        color: primaryRed, size: 15),
                  ),
                ),
              ],
            ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}  '
        '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}