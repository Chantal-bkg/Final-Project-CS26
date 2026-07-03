import 'package:flutter/material.dart';

class TutorialDetailScreen extends StatefulWidget {
  final Map<String, dynamic> tutorial;

  const TutorialDetailScreen({super.key, required this.tutorial});

  @override
  State<TutorialDetailScreen> createState() => _TutorialDetailScreenState();
}

class _TutorialDetailScreenState extends State<TutorialDetailScreen> {
  final int _selectedLesson = 0;
  bool _isEnrolled = false;
  int _completedLessons = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTutorialHeader(),
                const SizedBox(height: 16),
                _buildInstructorInfo(),
                const SizedBox(height: 20),
                _buildProgressSection(),
                const SizedBox(height: 20),
                _buildContent(),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildAppBar() {
    final imageUrl = widget.tutorial['image'] as String? ?? '';
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      backgroundColor: const Color(0xFFED7F10),
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.school, size: 100, color: Colors.grey),
                    ),
                  )
                : Container(
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.school, size: 100, color: Colors.grey),
                  ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
            if (widget.tutorial['type'] == 'video' || widget.tutorial['type'] == null)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow, size: 48, color: Color(0xFFED7F10)),
                ),
              ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.bookmark_border, color: Colors.white),
          onPressed: () {
            // Sauvegarder le cours
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cours sauvegardé'),
                backgroundColor: Color(0xFF4CAF50),
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.share, color: Colors.white),
          onPressed: () {
            // Partager
          },
        ),
      ],
    );
  }

  Widget _buildTutorialHeader() {
    final category = widget.tutorial['category'] as String? ?? 'Tutoriels';
    final difficulty = widget.tutorial['difficulty'] as String? ?? 'Débutant';
    final title = widget.tutorial['title'] as String? ?? 'Sans titre';
    final description = widget.tutorial['description'] as String? ?? '';
    final rating = widget.tutorial['rating'] ?? 0.0;
    final students = widget.tutorial['students'] ?? 0;
    final duration = widget.tutorial['duration'] as String? ?? '—';

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getCategoryColor(category),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  category,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getDifficultyColor(difficulty),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  difficulty,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: const TextStyle(fontSize: 15, color: Color(0xFF666666), height: 1.6),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.star, size: 20, color: Colors.amber.shade700),
              const SizedBox(width: 4),
              Text(
                '$rating',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
              ),
              const SizedBox(width: 8),
              Text(
                '($students élèves)',
                style: const TextStyle(fontSize: 14, color: Color(0xFF999999)),
              ),
              const Spacer(),
              Icon(Icons.access_time, size: 18, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text(
                duration,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInstructorInfo() {
    final instructor = widget.tutorial['instructor'] as String? ?? 'Formateur';
    final instructorInitial = instructor.isNotEmpty ? instructor[0].toUpperCase() : 'F';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: const Color(0xFFED7F10),
            child: Text(
              instructorInitial,
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Votre instructeur',
                  style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                ),
                const SizedBox(height: 4),
                Text(
                  instructor,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Expert en cuisine traditionnelle',
                  style: TextStyle(fontSize: 12, color: Color(0xFF666666)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFED7F10).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.verified, color: Color(0xFFED7F10), size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    if (!_isEnrolled) return const SizedBox.shrink();

    final lessons = widget.tutorial['lessons'] as int? ?? 1;
    double progress = _completedLessons / lessons;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFED7F10), Color(0xFFC6690D)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFED7F10).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Votre progression',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '${(_completedLessons / lessons * 100).toInt()}%',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$_completedLessons/$lessons leçons complétées',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    // Pour les astuces, afficher directement la liste
    final type = widget.tutorial['type'] as String? ?? 'video';
    if (type == 'tips') {
      return _buildTipsList();
    }

    // Pour les autres, afficher les étapes/leçons
    return _buildLessonsList();
  }

  Widget _buildTipsList() {
    final tipsData = widget.tutorial['tips'] as List<dynamic>? ?? [];
    List<Map<String, dynamic>> tips = List<Map<String, dynamic>>.from(tipsData);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Astuces pratiques',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
          ),
        ),
        const SizedBox(height: 16),
        ...tips.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> tip = entry.value;
          return _buildTipCard(tip, index);
        }),
      ],
    );
  }

  Widget _buildTipCard(Map<String, dynamic> tip, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFED7F10).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(tip['icon'], color: const Color(0xFFED7F10), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFED7F10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '#${index + 1}',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tip['title'],
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  tip['description'],
                  style: const TextStyle(fontSize: 14, color: Color(0xFF666666), height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonsList() {
    final stepsData = widget.tutorial['steps'] as List<dynamic>? ?? [];
    List<Map<String, dynamic>> steps = List<Map<String, dynamic>>.from(stepsData);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Contenu du cours',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
          ),
        ),
        const SizedBox(height: 16),
        ...steps.asMap().entries.map((entry) {
          int index = entry.key;
          Map<String, dynamic> step = entry.value;
          return _buildLessonCard(step, index, index == steps.length - 1);
        }),
      ],
    );
  }

  Widget _buildLessonCard(Map<String, dynamic> step, int index, bool isLast) {
    bool isCompleted = _isEnrolled && index < _completedLessons;
    bool isActive = _isEnrolled && index == _completedLessons;

    return GestureDetector(
      onTap: () {
        if (_isEnrolled) {
          _showLessonDialog(step, index);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFED7F10).withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? const Color(0xFFED7F10) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Numéro/Status
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isCompleted
                    ? const Color(0xFF4CAF50)
                    : isActive
                    ? const Color(0xFFED7F10)
                    : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.grey.shade600,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step['title'],
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isActive ? const Color(0xFFED7F10) : const Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step['description'],
                    style: const TextStyle(fontSize: 13, color: Color(0xFF666666), height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        step['duration'],
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      if (step['tips'] != null) ...[
                        const SizedBox(width: 12),
                        const Icon(Icons.lightbulb, size: 14, color: Color(0xFFFFC107)),
                        const SizedBox(width: 4),
                        const Text(
                          'Astuce disponible',
                          style: TextStyle(fontSize: 12, color: Color(0xFFFFC107)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (_isEnrolled)
              Icon(
                isActive ? Icons.play_circle : Icons.lock_outline,
                color: isActive ? const Color(0xFFED7F10) : Colors.grey.shade400,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: _isEnrolled
          ? Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                // Télécharger le cours
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Téléchargement du cours...'),
                    backgroundColor: Color(0xFF4CAF50),
                  ),
                );
              },
              icon: const Icon(Icons.download),
              label: const Text('Télécharger'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFED7F10),
                side: const BorderSide(color: Color(0xFFED7F10)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: () {
                // Continuer le cours
                final totalLessons = widget.tutorial['lessons'] as int? ?? 1;
                if (_completedLessons < totalLessons) {
                  final steps = widget.tutorial['steps'] as List<dynamic>? ?? [];
                  if (_completedLessons < steps.length) {
                    _showLessonDialog(
                      steps[_completedLessons],
                      _completedLessons,
                    );
                  }
                }
              },
              icon: const Icon(Icons.play_arrow),
              label: Text(_completedLessons == 0 ? 'Commencer' : 'Continuer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFED7F10),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      )
          : ElevatedButton.icon(
        onPressed: () {
          setState(() {
            _isEnrolled = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Inscrit(e) au cours avec succès !'),
              backgroundColor: Color(0xFF4CAF50),
            ),
          );
        },
        icon: const Icon(Icons.school),
        label: const Text('S\'inscrire au cours - Gratuit'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFED7F10),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          minimumSize: const Size(double.infinity, 50),
        ),
      ),
    );
  }

  void _showLessonDialog(Map<String, dynamic> step, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFED7F10).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Text(
                '${index + 1}',
                style: const TextStyle(color: Color(0xFFED7F10), fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                step['title'],
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                step['description'],
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
              if (step['tips'] != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9E6),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFFC107)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb, color: Color(0xFFFFC107), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Astuce',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF8F00)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              step['tips'],
                              style: const TextStyle(fontSize: 13, color: Color(0xFF666666)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: Color(0xFFED7F10)),
                  const SizedBox(width: 4),
                  Text(
                    'Durée: ${step['duration']}',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF666666)),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final totalLessons = widget.tutorial['lessons'] as int? ?? 1;
                if (index == _completedLessons && _completedLessons < totalLessons) {
                  _completedLessons++;
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(' Leçon complétée !'),
                  backgroundColor: Color(0xFF4CAF50),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFED7F10),
            ),
            child: const Text('Marquer comme complété'),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String? category) {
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
        return const Color(0xFFED7F10);
    }
  }

  Color _getDifficultyColor(String? difficulty) {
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
