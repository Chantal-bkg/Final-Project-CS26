import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_catalog_service.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'my_reservations_screen.dart';
import 'reservation_service.dart';

class ReservationScreen extends StatefulWidget {
  final Map<String, dynamic> restaurant;

  const ReservationScreen({super.key, required this.restaurant});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  final ReservationService _reservationService = ReservationService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _quantityController =
      TextEditingController(text: '1');
  final TextEditingController _specialRequestsController =
      TextEditingController();

  Map<String, dynamic>? _selectedDish;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedTime = '19:00';
  bool _isLoading = false;

  List<String> get _availableTimes =>
      AppCatalogService.reservationSlotsFor(_selectedDate);

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _nameController.text = user.displayName ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _quantityController.dispose();
    _specialRequestsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      appBar: AppBar(title: const Text('Réserver un plat')),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              children: [
                _buildRestaurantPreview(),
                const SizedBox(height: AppSpacing.space20),
                _buildStepCard(
                  step: '1',
                  title: 'Choisissez votre plat',
                  child: Column(
                    children: [
                      _buildDishSelection(),
                      const SizedBox(height: AppSpacing.space12),
                      Row(
                        children: [
                          Expanded(
                            child: _SelectionTile(
                              icon: Icons.calendar_today_rounded,
                              label: 'Date',
                              value: DateFormat(
                                'dd MMM yyyy',
                                'fr_FR',
                              ).format(_selectedDate),
                              onTap: _selectDate,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SelectionTile(
                              icon: Icons.access_time_rounded,
                              label: 'Heure',
                              value: _selectedTime,
                              onTap: _selectTime,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                _buildStepCard(
                  step: '2',
                  title: 'Confirmez votre réservation',
                  child: Column(
                    children: [
                      _buildQuantityField(),
                      const SizedBox(height: 12),
                      _buildField(
                        label: 'Nom complet',
                        controller: _nameController,
                        icon: Icons.person_rounded,
                      ),
                      const SizedBox(height: 12),
                      _buildField(
                        label: 'Telephone',
                        controller: _phoneController,
                        icon: Icons.phone_rounded,
                        keyboardType: TextInputType.phone,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                _buildStepCard(
                  step: '3',
                  title: 'Personnalisez la reservation',
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _specialRequestsController,
                        minLines: 3,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Demandes particulieres',
                          hintText: 'Allergies, anniversaire, emplacement...',
                          prefixIcon: Icon(Icons.edit_note_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.space16),
                        decoration: BoxDecoration(
                          color: AppColors.brandLeafSoft,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radius12),
                        ),
                        child: const Text(
                          'Statut initial: en attente de confirmation par le restaurant.',
                          style: TextStyle(
                            color: AppColors.brandLeaf,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                _buildSummaryCard(),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: AppColors.brandInk.withValues(alpha: 0.18),
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.brandPrimary,
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildRestaurantPreview() {
    final name = (widget.restaurant['name'] ??
            widget.restaurant['business_name'] ??
            'Restaurant')
        .toString();
    final image = (widget.restaurant['image'] ?? '').toString();

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.surface,
        borderRadius: BorderRadius.circular(AppRadius.radius16),
        border: Border.all(color: AppColors.brandLine),
      ),
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.radius12),
            child: SizedBox(
              width: 82,
              height: 82,
              child: image.startsWith('http')
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _previewFallback(),
                    )
                  : _previewFallback(),
            ),
          ),
          const SizedBox(width: AppSpacing.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.cardTitle),
                const SizedBox(height: 6),
                Text(
                  '${widget.restaurant['city'] ?? 'Burkina Faso'} • ${widget.restaurant['specialty'] ?? 'Cuisine locale'}',
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 10),
                _StatusLine(
                  icon: Icons.verified_rounded,
                  text: 'Recapitulatif clair avant confirmation',
                  color: AppColors.brandLeaf,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewFallback() {
    return Container(
      color: AppColors.brandPrimarySoft,
      child: const Icon(
        Icons.storefront_rounded,
        size: 34,
        color: AppColors.brandPrimaryDark,
      ),
    );
  }

  Widget _buildDishSelection() {
    final restaurantId = widget.restaurant['id'].toString();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('dishes')
          .where('restaurantId', isEqualTo: restaurantId)
          .where('available', isEqualTo: true)
          .limit(6)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final docs = snapshot.data?.docs ?? const [];
        if (docs.isEmpty) {
          return const Text(
            'Aucun plat disponible pour le moment. Consultez le menu du restaurant.',
            style: AppTextStyles.body,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_selectedDish != null)
              DumuniCard(
                padding: const EdgeInsets.all(AppSpacing.space12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedDish!['name']?.toString() ??
                                'Plat sélectionné',
                            style: AppTextStyles.cardTitle,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_selectedDish!['price'] ?? 0} FCFA',
                            style: AppTextStyles.price,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Text(
                      'Sélectionné',
                      style: AppTextStyles.meta.copyWith(
                        color: AppColors.brandPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.space12),
            ...docs.map((doc) {
              final dish = Map<String, dynamic>.from(
                doc.data() as Map<String, dynamic>,
              )..['id'] = doc.id;
              final isSelected =
                  _selectedDish != null && _selectedDish!['id'] == dish['id'];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.radius16),
                  onTap: () {
                    setState(() => _selectedDish = dish);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.space12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.brandPrimarySoft
                          : AppColors.brandCanvas,
                      borderRadius: BorderRadius.circular(AppRadius.radius16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.brandPrimary
                            : AppColors.brandLine,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dish['name']?.toString() ?? 'Plat',
                                style: AppTextStyles.cardTitle,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                dish['description']?.toString() ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.body,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space12),
                        Text(
                          '${dish['price'] ?? 0} FCFA',
                          style: AppTextStyles.price,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        );
      },
    );
  }

  Widget _buildStepCard({
    required String step,
    required String title,
    required Widget child,
  }) {
    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.brandPrimarySoft,
                child: Text(
                  step,
                  style: const TextStyle(
                    color: AppColors.brandPrimaryDark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(title, style: AppTextStyles.cardTitle),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          child,
        ],
      ),
    );
  }

  Widget _buildQuantityField() {
    return TextFormField(
      controller: _quantityController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Quantité',
        hintText: '1',
        prefixIcon: Icon(Icons.restaurant_menu_rounded),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Champ requis';
        final quantity = int.tryParse(value);
        if (quantity == null || quantity < 1 || quantity > 20) {
          return 'Entrez un nombre entre 1 et 20';
        }
        return null;
      },
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Champ requis' : null,
    );
  }

  Widget _buildSummaryCard() {
    final quantity = int.tryParse(_quantityController.text) ?? 1;
    final dateLabel = DateFormat('EEEE dd MMMM', 'fr_FR').format(_selectedDate);
    final restaurantName = (widget.restaurant['name'] ??
            widget.restaurant['business_name'] ??
            'Restaurant')
        .toString();
    final dishName = _selectedDish?['name']?.toString() ?? 'Plat sélectionné';

    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recapitulatif avant confirmation',
              style: AppTextStyles.cardTitle),
          const SizedBox(height: AppSpacing.space16),
          _SummaryRow(label: 'Plat', value: dishName),
          _SummaryRow(label: 'Restaurant', value: restaurantName),
          _SummaryRow(label: 'Quand', value: '$dateLabel a $_selectedTime'),
          _SummaryRow(label: 'Quantité', value: '$quantity article(s)'),
          _SummaryRow(
            label: 'Contact',
            value: _phoneController.text.isEmpty
                ? 'A completer'
                : _phoneController.text,
          ),
          if (_specialRequestsController.text.trim().isNotEmpty)
            _SummaryRow(
              label: 'Notes',
              value: _specialRequestsController.text.trim(),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.brandSurface,
          border: const Border(top: BorderSide(color: AppColors.brandLine)),
          boxShadow: AppShadows.floating,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.lock_clock_rounded,
                  size: 18,
                  color: AppColors.brandMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Réservation en attente de validation par le restaurant.',
                    style: AppTextStyles.meta.copyWith(fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: DumuniPrimaryButton(
                label: 'Verifier et confirmer',
                icon: Icons.check_circle_outline_rounded,
                onPressed: _isLoading ? null : _submitReservation,
                isLoading: _isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandPrimary,
              onPrimary: Colors.white,
              surface: AppColors.brandSurface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        if (!_availableTimes.contains(_selectedTime)) {
          _selectedTime = _availableTimes.first;
        }
      });
    }
  }

  void _selectTime() {
    DumuniBottomSheet.show<void>(
      context,
      title: 'Selectionnez une heure',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 1.8,
        ),
        itemCount: _availableTimes.length,
        itemBuilder: (context, index) {
          final time = _availableTimes[index];
          final isSelected = time == _selectedTime;
          return InkWell(
            borderRadius: BorderRadius.circular(AppRadius.radius12),
            onTap: () {
              setState(() => _selectedTime = time);
              Navigator.pop(context);
            },
            child: Container(
              decoration: BoxDecoration(
                color:
                    isSelected ? AppColors.brandPrimary : AppColors.brandCanvas,
                borderRadius: BorderRadius.circular(AppRadius.radius12),
                border: Border.all(
                  color:
                      isSelected ? AppColors.brandPrimary : AppColors.brandLine,
                ),
              ),
              child: Center(
                child: Text(
                  time,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.brandInk,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _submitReservation() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDish == null) {
      _showErrorDialog(
        title: 'Plat requis',
        message:
            'Veuillez sélectionner un plat avant de confirmer votre réservation.',
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showErrorDialog(
        title: 'Connexion requise',
        message: 'Veuillez vous connecter pour finaliser la réservation.',
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _reservationService.createReservation(
        restaurantId: widget.restaurant['id'].toString(),
        restaurantName: (widget.restaurant['name'] ??
                widget.restaurant['business_name'] ??
                'Restaurant')
            .toString(),
        date: _selectedDate,
        time: _selectedTime,
        guests: int.parse(_quantityController.text),
        contactPhone: _phoneController.text.trim(),
        specialRequests: _specialRequestsController.text.trim(),
        selectedDishes: [
          _selectedDish!['name']?.toString() ?? 'Plat reservé',
        ],
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result['success'] == true) {
        _showSuccessDialog(result['qrCode']?.toString() ?? '');
      } else {
        _showErrorDialog(
          title: 'Reservation impossible',
          message: result['message']?.toString() ?? 'Une erreur est survenue.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorDialog(
        title: 'Erreur',
        message: 'Une erreur est survenue: $e',
      );
    }
  }

  void _showSuccessDialog(String qrCode) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.brandSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.radius24),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.brandLeaf,
                size: 28,
              ),
              SizedBox(width: 10),
              Expanded(child: Text('Réservation enregistrée')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Votre réservation a bien été transmise. Vous retrouverez son statut dans Mes reservations.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.space16),
                decoration: BoxDecoration(
                  color: AppColors.brandPrimarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.radius12),
                ),
                child: Text(
                  'Code de reservation: $qrCode',
                  style: const TextStyle(
                    color: AppColors.brandPrimaryDark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Plus tard'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MyReservationsScreen(),
                  ),
                );
              },
              child: const Text('Voir mes reservations'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog({
    required String title,
    required String message,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.radius24),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.brandDanger,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title)),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }
}

class _SelectionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _SelectionTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.radius12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.space16),
        decoration: BoxDecoration(
          color: AppColors.brandCanvas,
          borderRadius: BorderRadius.circular(AppRadius.radius12),
          border: Border.all(color: AppColors.brandLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.brandPrimaryDark),
            const SizedBox(height: 12),
            Text(label, style: AppTextStyles.meta),
            const SizedBox(height: 4),
            Text(value, style: AppTextStyles.cardTitle),
          ],
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _StatusLine({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(label, style: AppTextStyles.meta),
          ),
          Expanded(child: Text(value, style: AppTextStyles.body)),
        ],
      ),
    );
  }
}
