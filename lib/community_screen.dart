import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'app_access.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'recipe_detail_screen.dart';
import 'cloudinary_service.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _selectedTab = 0;
  String _activeFilter = 'Tout';
  final TextEditingController _postController = TextEditingController();
  final Map<String, TextEditingController> _commentControllers = {};

  final List<String> _filters = [
    'Tout',
    'Plats',
    'Recettes',
    'Recommandations'
  ];

  User? _currentUser;
  Map<String, dynamic>? _userData;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() => _currentUser = user);
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists && mounted) {
        setState(() => _userData = doc.data());
      }
    }
  }

  @override
  void dispose() {
    _postController.dispose();
    for (var controller in _commentControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _getCommentController(String postId) {
    if (!_commentControllers.containsKey(postId)) {
      _commentControllers[postId] = TextEditingController();
    }
    return _commentControllers[postId]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      appBar: AppBar(
        title: const Text('Communaute'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildTabBar(),
          if (_selectedTab == 0) _buildFilterBar(),
          Expanded(
            child: _selectedTab == 0 ? _buildPostsTab() : _buildGroupsTab(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.brandLeaf,
        onPressed: () {
          if (!AppAccess.requireSignedIn(
            context,
            message: 'Connectez-vous pour publier dans la communaute.',
          )) {
            return;
          }
          _showCreatePostDialog();
        },
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Partager',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.brandSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.brandLine),
      ),
      child: Row(
        children: [
          _buildTabItem(0, 'Fil d\'actualité', Icons.rss_feed_rounded),
          _buildTabItem(1, 'Groupes', Icons.groups_rounded),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, String label, IconData icon) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.brandLeafSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  color: isSelected ? AppColors.brandLeaf : AppColors.brandMuted,
                  size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: isSelected ? AppColors.brandLeaf : AppColors.brandMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: DumuniFilterChips(
          options: _filters,
          selected: _activeFilter,
          onSelected: (value) => setState(() => _activeFilter = value),
        ),
      ),
    );
  }

  Widget _buildPostsTab() {
    Query query = FirebaseFirestore.instance
        .collection('community_posts')
        .orderBy('createdAt', descending: true);

    if (_activeFilter != 'Tout') {
      String type = '';
      if (_activeFilter == 'Plats') {
        type = 'dish';
      } else if (_activeFilter == 'Recettes')
        type = 'recipe';
      else if (_activeFilter == 'Recommandations') type = 'recommendation';

      if (type.isNotEmpty) {
        query = query.where('type', isEqualTo: type);
      }
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2E7D32)));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const DumuniEmptyState(
            icon: Icons.auto_awesome_rounded,
            title: 'La communaute attend le premier partage',
            message:
                'Publiez un plat, une recette ou une recommandation pour lancer la conversation.',
          );
        }

        final posts = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final postData = posts[index].data() as Map<String, dynamic>;
            postData['id'] = posts[index].id;
            return _buildPostCard(postData);
          },
        );
      },
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    final List likedBy = post['likedBy'] ?? [];
    final bool isLiked =
        _currentUser != null && likedBy.contains(_currentUser!.uid);
    final String postId = post['id'];
    final TextEditingController commentController =
        _getCommentController(postId);

    return DumuniCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.brandLeaf.withValues(alpha: 0.3),
                        width: 1.5),
                  ),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.brandLeafSoft,
                    backgroundImage: post['avatar'] != null &&
                            post['avatar'].toString().isNotEmpty
                        ? NetworkImage(post['avatar'])
                        : null,
                    child: post['avatar'] == null ||
                            post['avatar'].toString().isEmpty
                        ? Text(post['user']?[0].toUpperCase() ?? 'D',
                            style: const TextStyle(
                                color: AppColors.brandLeaf,
                                fontWeight: FontWeight.bold))
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            post['user'] ?? 'Anonyme',
                            style: AppTextStyles.subtitle,
                          ),
                          const SizedBox(width: 8),
                          _buildPostBadge(post['type'] ?? 'general'),
                        ],
                      ),
                      Text(
                          post['createdAt'] != null
                              ? _formatTimestamp(post['createdAt'] as Timestamp)
                              : 'Récemment',
                          style: TextStyle(
                              color: AppColors.brandMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                IconButton(
                    icon: const Icon(Icons.more_vert_rounded, size: 20),
                    onPressed: () {}),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              post['content'] ?? '',
              style: AppTextStyles.body.copyWith(height: 1.5),
            ),
          ),
          if (post['location'] != null &&
              post['location'].toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  const Icon(Icons.location_on_rounded,
                      size: 14, color: AppColors.brandPrimaryDark),
                  const SizedBox(width: 4),
                  Text(post['location'],
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.brandPrimaryDark,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          if (post['image'] != null && post['image'].toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  post['image'],
                  width: double.infinity,
                  height: 280,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 200,
                    color: Colors.grey[100],
                    child: const Icon(Icons.image_not_supported_rounded,
                        size: 40, color: Colors.grey),
                  ),
                ),
              ),
            ),
          if (post['type'] == 'recipe')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RecipeDetailScreen(
                        recipe: {
                          'id': post['recipe_id'] ?? post['id'],
                          'name': post['recipe_name'] ?? 'Recette',
                          'image': post['image'],
                          'author': post['user'],
                        },
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.restaurant_menu_rounded, size: 18),
                label: const Text('Voir la recette complète'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandLeafSoft,
                  foregroundColor: AppColors.brandLeaf,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: Row(
              children: [
                _buildInteractionButton(
                  isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_outline_rounded,
                  '${likedBy.length}',
                  isLiked ? AppColors.brandDanger : AppColors.brandMuted,
                  () => _toggleLike(postId, likedBy),
                ),
                const SizedBox(width: 20),
                _buildInteractionButton(
                  Icons.chat_bubble_outline_rounded,
                  '${post['comments_count'] ?? 0}',
                  AppColors.brandInfo,
                  () {},
                ),
                const Spacer(),
                IconButton(
                    icon: const Icon(Icons.share_rounded,
                        size: 20, color: Colors.grey),
                    onPressed: () {}),
                IconButton(
                    icon: const Icon(Icons.bookmark_outline_rounded,
                        size: 20, color: Colors.grey),
                    onPressed: () {}),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: AppColors.brandLeafSoft,
                  backgroundImage: _userData?['avatar'] != null
                      ? NetworkImage(_userData?['avatar'])
                      : null,
                  child: _userData?['avatar'] == null
                      ? Text(_userData?['name']?[0].toUpperCase() ?? 'D',
                          style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.brandLeaf,
                              fontWeight: FontWeight.bold))
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.brandPrimarySoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TextField(
                      controller: commentController,
                      onSubmitted: (value) => _addComment(postId, value),
                      style: const TextStyle(fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Votre avis...',
                        hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send_rounded,
                      size: 20, color: AppColors.brandLeaf),
                  onPressed: () => _addComment(postId, commentController.text),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleLike(String postId, List likedBy) async {
    final user = _currentUser;
    if (user == null) return;

    final docRef =
        FirebaseFirestore.instance.collection('community_posts').doc(postId);
    if (likedBy.contains(user.uid)) {
      await docRef.update({
        'likedBy': FieldValue.arrayRemove([user.uid])
      });
    } else {
      await docRef.update({
        'likedBy': FieldValue.arrayUnion([user.uid])
      });
    }
  }

  Future<void> _addComment(String postId, String text) async {
    if (text.trim().isEmpty || _currentUser == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('community_posts')
          .doc(postId)
          .collection('comments')
          .add({
        'userId': _currentUser!.uid,
        'user': _userData?['name'] ?? 'Anonyme',
        'avatar': _userData?['avatar'] ?? '',
        'text': text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('community_posts')
          .doc(postId)
          .update({
        'comments_count': FieldValue.increment(1),
      });

      _getCommentController(postId).clear();
    } catch (e) {
      debugPrint('Erreur lors de l\'ajout du commentaire: $e');
    }
  }

  String _formatTimestamp(Timestamp timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp.toDate());

    if (difference.inMinutes < 60) {
      return 'Il y a ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Il y a ${difference.inHours} h';
    } else {
      return 'Il y a ${difference.inDays} j';
    }
  }

  Widget _buildPostBadge(String type) {
    Color color;
    String label;
    IconData icon;

    switch (type) {
      case 'recipe':
        color = const Color(0xFF2E7D32);
        label = 'Recette';
        icon = Icons.menu_book_rounded;
        break;
      case 'dish':
        color = Colors.orange[800]!;
        label = 'Plat';
        icon = Icons.restaurant_rounded;
        break;
      case 'recommendation':
        color = const Color(0xFFD81B60);
        label = 'Avis';
        icon = Icons.star_rounded;
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 10, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildInteractionButton(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance.collection('community_groups').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF2E7D32)));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
              child: Text('Aucun groupe disponible pour le moment.'));
        }

        final groups = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: groups.length,
          itemBuilder: (context, index) {
            final groupData = groups[index].data() as Map<String, dynamic>;
            final groupId = groups[index].id;
            final List members = groupData['members'] ?? [];
            final bool isMember =
                _currentUser != null && members.contains(_currentUser!.uid);

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEEEEEE)),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.brandInk.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 2)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                        groupData['image'] ??
                            'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=200',
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover),
                  ),
                ),
                title: Text(groupData['name'] ?? 'Groupe',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16)),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.people_rounded,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('${members.length} membres',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                trailing: ElevatedButton(
                  onPressed: isMember ? null : () => _joinGroup(groupId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isMember ? Colors.grey[200] : AppColors.brandLeaf,
                    foregroundColor: isMember ? Colors.grey[600] : Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(isMember ? 'Membre' : 'Rejoindre',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _joinGroup(String groupId) async {
    final user = _currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('community_groups')
          .doc(groupId)
          .update({
        'members': FieldValue.arrayUnion([user.uid]),
        'members_count': FieldValue.increment(1),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Bienvenue dans le groupe !'),
              backgroundColor: AppColors.brandLeaf),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showCreatePostDialog() {
    String selectedType = 'dish';
    File? pickedImage;
    String? pickedLocation;
    bool isUploading = false;
    final TextEditingController restaurantNameController =
        TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          decoration: const BoxDecoration(
            color: AppColors.brandSurface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Nouveau Partage',
                        style: AppTextStyles.sectionTitle),
                    IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildTypeSelector(
                        setModalState,
                        'dish',
                        'Plat',
                        Icons.restaurant_menu_rounded,
                        selectedType == 'dish', (type) {
                      setModalState(() => selectedType = type);
                    }),
                    _buildTypeSelector(
                        setModalState,
                        'recipe',
                        'Recette',
                        Icons.menu_book_rounded,
                        selectedType == 'recipe', (type) {
                      setModalState(() => selectedType = type);
                    }),
                    _buildTypeSelector(
                        setModalState,
                        'recommendation',
                        'Avis',
                        Icons.star_rounded,
                        selectedType == 'recommendation', (type) {
                      setModalState(() => selectedType = type);
                    }),
                  ],
                ),
                const SizedBox(height: 24),
                if (pickedImage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    height: 140,
                    width: 140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: DecorationImage(
                          image: FileImage(pickedImage!), fit: BoxFit.cover),
                      border:
                          Border.all(color: AppColors.brandLeaf, width: 2),
                    ),
                    child: Align(
                      alignment: Alignment.topRight,
                      child: GestureDetector(
                        onTap: () => setModalState(() => pickedImage = null),
                        child: const CircleAvatar(
                            radius: 12,
                            backgroundColor: AppColors.brandDanger,
                            child: Icon(Icons.close,
                                size: 16, color: Colors.white)),
                      ),
                    ),
                  ),
                if (selectedType == 'recommendation')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: restaurantNameController,
                      decoration: InputDecoration(
                        hintText: 'Nom du restaurant...',
                        prefixIcon: const Icon(Icons.storefront_rounded,
                            color: AppColors.brandLeaf),
                        filled: true,
                        fillColor: AppColors.brandPrimarySoft,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                TextField(
                  controller: _postController,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 15),
                  decoration: InputDecoration(
                    hintText: selectedType == 'recipe'
                        ? 'Partagez vos ingrédients et étapes...'
                        : (selectedType == 'recommendation'
                            ? 'Votre avis sur ce restaurant...'
                            : 'Dites-en plus sur ce délice...'),
                    filled: true,
                    fillColor: AppColors.brandPrimarySoft,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none),
                  ),
                ),
                if (pickedLocation != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            size: 16, color: AppColors.brandPrimaryDark),
                        const SizedBox(width: 6),
                        Expanded(
                            child: Text(pickedLocation!,
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.brandPrimaryDark,
                                    fontWeight: FontWeight.w800))),
                        GestureDetector(
                          onTap: () =>
                              setModalState(() => pickedLocation = null),
                          child: const Icon(Icons.cancel_rounded,
                              size: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _buildAddActionButton(
                        Icons.image_rounded, 'Photo', AppColors.brandLeaf,
                        () async {
                      final XFile? image =
                          await _picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        setModalState(() => pickedImage = File(image.path));
                      }
                    }),
                    const SizedBox(width: 12),
                    _buildAddActionButton(Icons.location_on_rounded, 'Lieu',
                        AppColors.brandPrimaryDark, () async {
                      final location = await _getCurrentLocation();
                      if (location != null) {
                        setModalState(() => pickedLocation = location);
                      }
                    }),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: isUploading
                          ? null
                          : () async {
                              setModalState(() => isUploading = true);
                              await _handlePublishReal(
                                  selectedType,
                                  pickedImage,
                                  pickedLocation,
                                  restaurantNameController.text);
                              setModalState(() => isUploading = false);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandLeaf,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 36, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        elevation: 4,
                        shadowColor: AppColors.brandLeaf.withValues(alpha: 0.4),
                      ),
                      child: isUploading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('Publier',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<String?> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return "${place.locality}, ${place.country}";
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> _handlePublishReal(String type, File? imageFile,
      String? location, String restaurantName) async {
    if (_postController.text.trim().isEmpty) return;

    final user = _currentUser;
    if (user == null) return;

    try {
      String imageUrl = '';
      if (imageFile != null) {
        imageUrl = await CloudinaryService.uploadImage(
          imageFile,
          folder: 'dumunifaso/community',
        );
      }

      await FirebaseFirestore.instance.collection('community_posts').add({
        'userId': user.uid,
        'user': _userData?['name'] ?? user.email ?? 'Anonyme',
        'avatar': _userData?['avatar'] ?? '',
        'type': type,
        'content': _postController.text.trim(),
        'likedBy': [],
        'comments_count': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'image': imageUrl,
        'location': location ?? '',
        'restaurant_name': type == 'recommendation'
            ? (restaurantName.isEmpty ? 'Restaurant' : restaurantName)
            : '',
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Partage sur DumuniFaso !'),
            backgroundColor: AppColors.brandLeaf,
          ),
        );
        _postController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildTypeSelector(StateSetter setModalState, String type,
      String label, IconData icon, bool isSelected, Function(String) onSelect) {
    return InkWell(
      onTap: () => onSelect(type),
      borderRadius: BorderRadius.circular(15),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.brandLeaf
                  : AppColors.brandPrimarySoft,
              shape: BoxShape.circle,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                          color: AppColors.brandLeaf.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4))
                    ]
                  : null,
            ),
            child: Icon(icon,
                color: isSelected ? Colors.white : Colors.grey[600], size: 24),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                  color:
                      isSelected ? AppColors.brandLeaf : Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildAddActionButton(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 13, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}
