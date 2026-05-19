import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'app_catalog_service.dart';
import 'app_theme.dart';
import 'tutorial_detail_screen.dart';
import 'cloudinary_service.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key, this.userRole});

  /// Si 'formateur', affiche le bouton "Publier un tutoriel".
  final String? userRole;

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  final AppCatalogService _catalogService = AppCatalogService();
  String _selectedCategory = 'Toutes';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      appBar: AppBar(
        title: const Text(
          'Apprentissage Culinaire',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () {
              // Mes cours sauvegardés
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(),
          StreamBuilder<List<String>>(
            stream: _catalogService.tutorialCategories(),
            builder: (context, snapshot) {
              final categories = AppCatalogService.withAllOption(
                snapshot.data ?? const [],
                allLabel: 'Toutes',
              );
              if (!categories.contains(_selectedCategory)) {
                _selectedCategory = 'Toutes';
              }
              return _buildCategoryFilter(categories);
            },
          ),
          Expanded(child: _buildTutorialsList()),
        ],
      ),
      floatingActionButton: widget.userRole == 'formateur'
          ? FloatingActionButton.extended(
              onPressed: _showPublishTutorialDialog,
              backgroundColor: AppColors.brandPrimary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Publier un tutoriel',
                  style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }

  void _showPublishTutorialDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final instructorController = TextEditingController();
    String selectedCategory = 'Tutoriels';
    String selectedDifficulty = 'Débutant';
    File? pickedImage;
    bool isUploading = false;
    final ImagePicker picker = ImagePicker();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20), topRight: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Publier un tutoriel',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Image Picker
                  GestureDetector(
                    onTap: () async {
                      final XFile? image =
                          await picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        setModalState(() => pickedImage = File(image.path));
                      }
                    },
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: pickedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child:
                                  Image.file(pickedImage!, fit: BoxFit.cover),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo,
                                    size: 40, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('Ajouter une image de couverture',
                                    style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Titre du cours',
                      hintText: 'Ex: Comment faire le Tô parfait',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: instructorController,
                    decoration: const InputDecoration(
                      labelText: 'Instructeur / Chef',
                      hintText: 'Ex: Maman Awa',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedCategory,
                          decoration: const InputDecoration(
                              labelText: 'Catégorie',
                              border: OutlineInputBorder()),
                          items: [
                            'Tutoriels',
                            'Techniques',
                            'Astuces',
                            'Vidéos'
                          ]
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (v) => setModalState(
                              () => selectedCategory = v ?? selectedCategory),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedDifficulty,
                          decoration: const InputDecoration(
                              labelText: 'Difficulté',
                              border: OutlineInputBorder()),
                          items: ['Débutant', 'Intermédiaire', 'Avancé']
                              .map((s) =>
                                  DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (v) => setModalState(() =>
                              selectedDifficulty = v ?? selectedDifficulty),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Décrivez brièvement votre tutoriel...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isUploading
                          ? null
                          : () async {
                              if (titleController.text.isEmpty ||
                                  descController.text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Veuillez remplir les champs obligatoires')),
                                );
                                return;
                              }

                              setModalState(() => isUploading = true);
                              try {
                                String imageUrl = '';
                                if (pickedImage != null) {
                                  imageUrl =
                                      await CloudinaryService.uploadImage(
                                    pickedImage!,
                                    folder: 'dumunifaso/tutorials',
                                  );
                                }

                                await FirebaseFirestore.instance
                                    .collection('learning_tutorials')
                                    .add({
                                  'title': titleController.text.trim(),
                                  'description': descController.text.trim(),
                                  'instructor':
                                      instructorController.text.trim().isEmpty
                                          ? 'Chef Inconnu'
                                          : instructorController.text.trim(),
                                  'category': selectedCategory,
                                  'difficulty': selectedDifficulty,
                                  'image': imageUrl,
                                  'type': selectedCategory == 'Vidéos'
                                      ? 'video'
                                      : 'tutorial',
                                  'duration': '',
                                  'lessons': 0,
                                  'rating': 5.0,
                                  'students': 0,
                                  'createdAt': FieldValue.serverTimestamp(),
                                  'steps':
                                      [], // On pourrait ajouter une gestion d'étapes plus tard
                                });

                                if (context.mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Tutoriel publié avec succès !'),
                                        backgroundColor: Colors.green),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text('Erreur : $e'),
                                        backgroundColor: Colors.red),
                                  );
                                }
                              } finally {
                                setModalState(() => isUploading = false);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFCD7F32),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isUploading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Publier'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('learning_tutorials')
            .snapshots(),
        builder: (context, snapshot) {
          int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(gradient: AppGradients.cta),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Devenez expert(e)',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  '$count cours disponibles • Apprenez des meilleurs chefs',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.school, color: Colors.white, size: 20),
                      SizedBox(width: 12),
                      Text(
                        'Formation authentique avec des experts locaux',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        });
  }

  Widget _buildCategoryFilter(List<String> categories) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) => _buildCategoryChip(categories[index]),
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = category),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandPrimary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              _categoryIcon(category),
              size: 18,
              color: isSelected ? Colors.white : AppColors.brandPrimary,
            ),
            const SizedBox(width: 8),
            Text(
              category,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF333333),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTutorialsList() {
    Query query = FirebaseFirestore.instance
        .collection('learning_tutorials')
        .orderBy('createdAt', descending: true);

    if (_selectedCategory != 'Toutes') {
      query = query.where('category', isEqualTo: _selectedCategory);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFFCD7F32)));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school_outlined, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('Aucun tutoriel disponible.',
                    style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          );
        }

        final tutorials = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tutorials.length,
          itemBuilder: (context, index) {
            final tutorialData =
                tutorials[index].data() as Map<String, dynamic>;
            tutorialData['id'] = tutorials[index].id;
            return _buildTutorialCard(tutorialData);
          },
        );
      },
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Tutoriels':
        return Icons.school;
      case 'Techniques':
        return Icons.construction;
      case 'Astuces':
        return Icons.lightbulb;
      case 'Videos':
      case 'Vidéos':
        return Icons.play_circle;
      default:
        return Icons.all_inclusive;
    }
  }

  Widget _buildTutorialCard(Map<String, dynamic> tutorial) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TutorialDetailScreen(tutorial: tutorial),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image avec badge
            Stack(
              children: [
                Hero(
                  tag: 'tutorial_img_${tutorial['id']}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                    child: tutorial['image'] != null &&
                            tutorial['image'].toString().isNotEmpty
                        ? Image.network(
                            tutorial['image'],
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _buildImagePlaceholder(),
                          )
                        : _buildImagePlaceholder(),
                  ),
                ),
                // Badge catégorie
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(tutorial['category'] ?? ''),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tutorial['category'] ?? 'Général',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                // Badge difficulté
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getDifficultyColor(tutorial['difficulty'] ?? ''),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tutorial['difficulty'] ?? 'Débutant',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                // Icône play pour vidéos
                if (tutorial['type'] == 'video')
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow,
                          color: Colors.white, size: 24),
                    ),
                  ),
              ],
            ),
            // Informations
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tutorial['title'] ?? '',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tutorial['description'] ?? '',
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF666666), height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: const Color(0xFFCD7F32),
                        child: Text(
                          (tutorial['instructor'] ?? 'C')[0].toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tutorial['instructor'] ?? 'Chef Inconnu',
                        style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF666666),
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildInfoChip(
                          Icons.access_time,
                          tutorial['duration'] ?? 'N/A',
                          const Color(0xFFCD7F32)),
                      const SizedBox(width: 12),
                      _buildInfoChip(Icons.play_lesson,
                          '${tutorial['lessons'] ?? 0} leçons', Colors.blue),
                      const SizedBox(width: 12),
                      Icon(Icons.star, size: 16, color: Colors.amber.shade700),
                      const SizedBox(width: 4),
                      Text(
                        '${tutorial['rating'] ?? 5.0}',
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF333333)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.people, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        '${tutorial['students'] ?? 0} élèves',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600),
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_ios,
                          size: 16, color: Color(0xFFCD7F32)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      height: 180,
      width: double.infinity,
      color: Colors.grey.shade200,
      child: const Icon(Icons.school, size: 60, color: Colors.grey),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                fontSize: 12, color: color, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Tutoriels':
        return const Color(0xFF4CAF50);
      case 'Techniques':
        return const Color(0xFF2196F3);
      case 'Astuces':
        return const Color(0xFFFFC107);
      case 'Vidéos':
        return const Color(0xFF9C27B0);
      default:
        return const Color(0xFFCD7F32);
    }
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Débutant':
        return Colors.green;
      case 'Intermédiaire':
        return Colors.orange;
      case 'Avancé':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
