import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_access.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'learning_screen.dart';
import 'premium_widgets.dart';
import 'tutorial_detail_screen.dart';

class TrainerDashboard extends StatefulWidget {
  const TrainerDashboard({super.key});

  @override
  State<TrainerDashboard> createState() => _TrainerDashboardState();
}

class _TrainerDashboardState extends State<TrainerDashboard> {
  User? _currentUser;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    setState(() => _currentUser = user);
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists && mounted) {
        setState(() => _userData = doc.data());
      }
    } catch (_) {}
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _trainerContentStream() {
    if (_currentUser == null) {
      return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    }
    return FirebaseFirestore.instance
        .collection('learning_tutorials')
        .where('instructorId', isEqualTo: _currentUser!.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return Scaffold(
        backgroundColor: AppColors.brandCanvas,
        appBar: AppBar(title: const Text('Espace Formateur')),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: AuthRequiredView(
            title: 'Espace reserve aux formateurs',
            message:
                'Connectez-vous pour publier des contenus, suivre vos cours et organiser votre catalogue.',
            icon: Icons.school_outlined,
          ),
        ),
      );
    }

    return DumuniScaffold(
      title: 'Espace Formateur',
      actions: [
        IconButton(
          tooltip: 'Bibliotheque',
          icon: const Icon(Icons.library_books_rounded),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const LearningScreen(userRole: 'formateur'),
              ),
            );
          },
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showPublishContentSheet,
        backgroundColor: AppColors.brandPrimary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Publier',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _trainerContentStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.brandPrimary),
            );
          }
          if (snapshot.hasError) {
            return const DumuniEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Impossible de charger vos contenus',
              message:
                  'Reessayez dans un instant pour retrouver votre catalogue formateur.',
            );
          }

          final docs = snapshot.data?.docs ?? const [];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
            children: [
              _TrainerHero(
                name: (_userData?['name'] ?? _currentUser?.email ?? 'Formateur')
                    .toString(),
                totalContents: docs.length,
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildStatsRow(docs),
              const SizedBox(height: AppSpacing.xl),
              const _DashboardSection(
                title: 'Catalogue',
                subtitle:
                    'Vos contenus sont presentes dans un format mobile plus net, plus rapide a scanner et plus coherent avec l experience apprenant.',
              ),
              const SizedBox(height: AppSpacing.md),
              if (docs.isEmpty)
                PremiumCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Aucun contenu publie pour le moment',
                        style: AppTextStyles.cardTitle,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                        'Ajoutez votre premier tutoriel, une technique ou une video pour lancer votre presence premium.',
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: PremiumButton(
                          label: 'Publier mon premier contenu',
                          icon: Icons.auto_stories_rounded,
                          onPressed: _showPublishContentSheet,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...docs.map((doc) => _buildContentCard(doc.id, doc.data())),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsRow(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final total = docs.length;
    final tutorials = docs
        .where((d) => (d.data()['category'] ?? '').toString() == 'Tutoriels')
        .length;
    final videos = docs
        .where((d) => (d.data()['type'] ?? '').toString() == 'video')
        .length;
    final avgRating = docs.isEmpty
        ? '0.0'
        : (docs
                    .map((d) => (d.data()['rating'] ?? 0).toDouble())
                    .fold<double>(0, (a, b) => a + b) /
                docs.length)
            .toStringAsFixed(1);

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.library_books_rounded,
            label: 'Contenus',
            value: '$total',
            accent: AppColors.brandPrimaryDark,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _StatCard(
            icon: Icons.play_circle_fill_rounded,
            label: 'Videos',
            value: '$videos',
            accent: AppColors.brandInfo,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _StatCard(
            icon: Icons.star_rounded,
            label: 'Note',
            value: avgRating,
            accent: AppColors.brandGold,
          ),
        ),
      ],
    );
  }

  Widget _buildContentCard(String docId, Map<String, dynamic> tutorial) {
    final title = (tutorial['title'] ?? 'Sans titre').toString();
    final description = (tutorial['description'] ?? '').toString();
    final image = (tutorial['image'] ?? '').toString();
    final category = (tutorial['category'] ?? 'Tutoriels').toString();
    final difficulty = (tutorial['difficulty'] ?? 'Debutant').toString();
    final duration = (tutorial['duration'] ?? '').toString().trim();
    final payload = {...tutorial, 'id': docId};

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: DumuniCard(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TutorialDetailScreen(tutorial: payload),
            ),
          );
        },
        padding: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 176,
                  width: double.infinity,
                  child: image.startsWith('http')
                      ? Image.network(
                          image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _imageFallback(),
                        )
                      : _imageFallback(),
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: _Pill(
                    label: category,
                    background: _categoryColor(category).withValues(alpha: 0.92),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: _Pill(
                    label: difficulty,
                    background: AppColors.brandInk.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.cardTitle),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    description,
                    style: AppTextStyles.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 16,
                        color: AppColors.brandMuted,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        duration.isEmpty ? 'Duree a completer' : duration,
                        style: AppTextStyles.meta,
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: AppColors.brandPrimary,
                      ),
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

  Widget _imageFallback() {
    return Container(
      color: AppColors.brandPrimarySoft,
      child: const Center(
        child: Icon(
          Icons.school_rounded,
          size: 42,
          color: AppColors.brandPrimary,
        ),
      ),
    );
  }

  void _showPublishContentSheet() {
    if (_currentUser == null) {
      return;
    }

    final titleController = TextEditingController();
    final descController = TextEditingController();
    final durationController = TextEditingController();
    final imageUrlController = TextEditingController();
    final videoUrlController = TextEditingController();
    String selectedCategory = 'Tutoriels';
    String selectedType = 'video';
    String selectedDifficulty = 'Debutant';
    bool isSaving = false;

    PremiumBottomSheet.show<void>(
      context,
      title: 'Publier un contenu',
      child: StatefulBuilder(
        builder: (context, setModalState) {
          Future<void> saveContent() async {
            if (titleController.text.trim().isEmpty ||
                descController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Titre et description sont obligatoires.'),
                  backgroundColor: AppColors.brandDanger,
                ),
              );
              return;
            }

            setModalState(() => isSaving = true);

            try {
              final instructorName =
                  (_userData?['name'] ?? _currentUser?.email ?? 'Formateur')
                      .toString();
              await FirebaseFirestore.instance.collection('learning_tutorials').add({
                'title': titleController.text.trim(),
                'description': descController.text.trim(),
                'category': selectedCategory,
                'difficulty': selectedDifficulty,
                'duration': durationController.text.trim(),
                'image': imageUrlController.text.trim(),
                'videoUrl': videoUrlController.text.trim(),
                'type': selectedType,
                'instructorId': _currentUser!.uid,
                'instructor': instructorName,
                'students': 0,
                'rating': 0.0,
                'lessons': 0,
                'createdAt': FieldValue.serverTimestamp(),
              });

              if (!mounted) {
                return;
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(
                  content: Text('Contenu publie avec succes !'),
                  backgroundColor: AppColors.brandLeaf,
                ),
              );
            } catch (_) {
              setModalState(() => isSaving = false);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Erreur lors de la publication du contenu.'),
                  backgroundColor: AppColors.brandDanger,
                ),
              );
            }
          }

          return Column(
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Titre du contenu',
                  hintText: 'Ex: Comment faire le To parfait',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(labelText: 'Categorie'),
                items: const ['Tutoriels', 'Techniques', 'Astuces', 'Videos']
                    .map(
                      (s) => DropdownMenuItem<String>(
                        value: s,
                        child: Text(s),
                      ),
                    )
                    .toList(),
                onChanged: (v) =>
                    setModalState(() => selectedCategory = v ?? selectedCategory),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: selectedDifficulty,
                decoration: const InputDecoration(labelText: 'Difficulte'),
                items: const ['Debutant', 'Intermediaire', 'Avance']
                    .map(
                      (s) => DropdownMenuItem<String>(
                        value: s,
                        child: Text(s),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setModalState(
                  () => selectedDifficulty = v ?? selectedDifficulty,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(value: 'video', child: Text('Video')),
                  DropdownMenuItem(value: 'tutorial', child: Text('Tutoriel')),
                  DropdownMenuItem(value: 'tips', child: Text('Astuce')),
                ],
                onChanged: (v) =>
                    setModalState(() => selectedType = v ?? selectedType),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: durationController,
                decoration: const InputDecoration(
                  labelText: 'Duree',
                  hintText: 'Ex: 25 min',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'Image',
                  hintText: 'URL de couverture',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (selectedType == 'video') ...[
                TextField(
                  controller: videoUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Lien video',
                    hintText: 'URL de la video',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              TextField(
                controller: descController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Expliquez la promesse et la valeur du contenu',
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: PremiumButton(
                  label: 'Publier maintenant',
                  icon: Icons.publish_rounded,
                  isLoading: isSaving,
                  onPressed: saveContent,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Tutoriels':
        return AppColors.brandLeaf;
      case 'Techniques':
        return AppColors.brandInfo;
      case 'Astuces':
        return AppColors.brandGold;
      case 'Videos':
      case 'Vidéos':
        return AppColors.brandPrimaryDark;
      default:
        return AppColors.brandPrimary;
    }
  }
}

class _TrainerHero extends StatelessWidget {
  final String name;
  final int totalContents;

  const _TrainerHero({
    required this.name,
    required this.totalContents,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: AppGradients.cta,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.floating,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Text(
              name.isEmpty ? 'F' : name[0].toUpperCase(),
              style: const TextStyle(
                color: AppColors.brandPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '$totalContents contenu${totalContents > 1 ? 's' : ''} publie${totalContents > 1 ? 's' : ''}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(
              Icons.verified_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardSection extends StatelessWidget {
  final String title;
  final String subtitle;

  const _DashboardSection({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(subtitle, style: AppTextStyles.meta),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(value, style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: AppTextStyles.meta),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color background;

  const _Pill({
    required this.label,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
