import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'daily_menu_repository.dart';

class DailyMenuManagerScreen extends StatefulWidget {
  final String restaurantId;
  final String restaurantName;

  const DailyMenuManagerScreen({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  State<DailyMenuManagerScreen> createState() => _DailyMenuManagerScreenState();
}

class _DailyMenuManagerScreenState extends State<DailyMenuManagerScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DailyMenuRepository _dailyMenuRepository = DailyMenuRepository();

  DateTime _selectedDate = DateTime.now();
  List<Map<String, dynamic>> _menuItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDailyMenu();
  }

  Future<void> _loadDailyMenu() async {
    setState(() => _isLoading = true);

    try {
      final menu = await _dailyMenuRepository.getMenu(
        restaurantId: widget.restaurantId,
        date: _selectedDate,
      );
      if (!mounted) return;
      setState(() {
        _menuItems = menu?.items ?? [];
      });
    } catch (e) {
      debugPrint('Error loading daily menu: $e');
      if (!mounted) return;
      setState(() {
        _menuItems = [];
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(
          const Duration(days: 30)), // Permettre de voir le passé récent
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadDailyMenu();
    }
  }

  Future<void> _saveMenu() async {
    if (_menuItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ajoutez au moins un plat au menu'),
          backgroundColor: AppColors.brandGold,
        ),
      );
      return;
    }

    try {
      await _dailyMenuRepository.saveMenu(
        restaurantId: widget.restaurantId,
        date: _selectedDate,
        items: _menuItems,
        updatedBy: _auth.currentUser?.uid,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Menu enregistré avec succès!'),
            backgroundColor: AppColors.brandLeaf,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l\'enregistrement: $e'),
            backgroundColor: AppColors.brandDanger,
          ),
        );
      }
    }
  }

  void _showAddItemDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController(text: '0');
    final descriptionController = TextEditingController();
    String selectedCategory = 'Plat Principal';
    bool isAvailable = true;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter au menu du jour'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du plat',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Catégorie',
                  border: OutlineInputBorder(),
                ),
                items: [
                  'Entrée',
                  'Plat Principal',
                  'Accompagnement',
                  'Dessert',
                  'Boisson',
                ]
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        ))
                    .toList(),
                onChanged: (value) {
                  selectedCategory = value!;
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Prix (FCFA)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Ingrédients, allergènes, etc.',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Disponible'),
                value: isAvailable,
                onChanged: (value) {
                  isAvailable = value;
                },
                activeThumbColor: AppColors.brandPrimary,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isEmpty) return;

              final newItem = {
                'id': DateTime.now().millisecondsSinceEpoch.toString(),
                'name': nameController.text.trim(),
                'category': selectedCategory,
                'price': int.tryParse(priceController.text) ?? 0,
                'description': descriptionController.text.trim(),
                'available': isAvailable,
                'addedAt': Timestamp.now(),
              };

              setState(() {
                _menuItems.add(newItem);
              });

              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPrimary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _editMenuItem(int index) {
    final item = _menuItems[index];
    final nameController = TextEditingController(text: item['name']);
    final priceController =
        TextEditingController(text: item['price'].toString());
    final descriptionController =
        TextEditingController(text: item['description'] ?? '');
    String selectedCategory = item['category'] ?? 'Plat Principal';
    bool isAvailable = item['available'] ?? true;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le plat'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du plat',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Catégorie',
                  border: OutlineInputBorder(),
                ),
                items: [
                  'Entrée',
                  'Plat Principal',
                  'Accompagnement',
                  'Dessert',
                  'Boisson',
                ]
                    .map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        ))
                    .toList(),
                onChanged: (value) {
                  selectedCategory = value!;
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Prix (FCFA)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Disponible'),
                value: isAvailable,
                onChanged: (value) {
                  isAvailable = value;
                },
                activeThumbColor: AppColors.brandPrimary,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _menuItems[index] = {
                  ...item,
                  'name': nameController.text.trim(),
                  'category': selectedCategory,
                  'price': int.tryParse(priceController.text) ?? 0,
                  'description': descriptionController.text.trim(),
                  'available': isAvailable,
                  'updatedAt': Timestamp.now(),
                };
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPrimary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }

  void _deleteMenuItem(int index) {
    setState(() {
      _menuItems.removeAt(index);
    });
  }

  int _totalPrice() {
    return _menuItems.fold<int>(
      0,
      (total, item) {
        final price = item['price'];
        if (price is int) return total + price;
        if (price is num) return total + price.toInt();
        return total + (int.tryParse(price?.toString() ?? '') ?? 0);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final isToday = _selectedDate.year == today.year &&
        _selectedDate.month == today.month &&
        _selectedDate.day == today.day;

    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.brandPrimaryDark,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Menu Quotidien',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            Text(
              widget.restaurantName,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today, color: Colors.white),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left,
                      color: AppColors.brandPrimary),
                  onPressed: () {
                    setState(() {
                      _selectedDate =
                          _selectedDate.subtract(const Duration(days: 1));
                    });
                    _loadDailyMenu();
                  },
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        DateFormat('EEEE dd MMMM yyyy', 'fr_FR')
                            .format(_selectedDate),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      if (isToday)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.brandLeafSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            "Aujourd'hui",
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandLeaf),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right,
                      color: AppColors.brandPrimary),
                  onPressed: () {
                    setState(() {
                      _selectedDate =
                          _selectedDate.add(const Duration(days: 1));
                    });
                    _loadDailyMenu();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.brandPrimary))
                : _menuItems.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _menuItems.length,
                        itemBuilder: (context, index) =>
                            _buildMenuItem(_menuItems[index], index),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddItemDialog,
        backgroundColor: AppColors.brandPrimary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Ajouter un plat',
            style: TextStyle(color: Colors.white)),
      ),
      bottomNavigationBar: _menuItems.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.brandSurface,
                border:
                    const Border(top: BorderSide(color: AppColors.brandLine)),
                boxShadow: AppShadows.floating,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${_menuItems.length} plat(s)',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          'Total: ${_totalPrice()} FCFA',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.brandMuted),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _saveMenu,
                    icon: const Icon(Icons.save),
                    label: const Text('Enregistrer le menu'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandLeaf,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return DumuniEmptyState(
      icon: Icons.restaurant_menu_rounded,
      title: 'Aucun plat pour cette date',
      message:
          'Ajoutez le menu du jour pour qu’il soit visible instantanément via le QR code.',
      actionLabel: 'Ajouter un plat',
      onAction: _showAddItemDialog,
    );
  }

  Widget _buildMenuItem(Map<String, dynamic> item, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: () => _editMenuItem(index),
        leading: CircleAvatar(
          backgroundColor: AppColors.brandPrimarySoft,
          child: Text(
            (item['category'] ?? 'P')[0].toUpperCase(),
            style: const TextStyle(
                color: AppColors.brandPrimaryDark, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(item['name'] ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${item['price']} FCFA • ${item['category']}'),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: AppColors.brandDanger),
          onPressed: () => _deleteMenuItem(index),
        ),
      ),
    );
  }
}
