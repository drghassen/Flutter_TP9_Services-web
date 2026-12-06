import 'package:flutter/material.dart';

import '../models/post.dart';
import '../services/http_service.dart';
import '../widgets/post_card.dart';
import 'create_post.dart';
import 'post_detail.dart';

/// Home page displaying the list of posts fetched from the REST API.
class PostsPage extends StatefulWidget {
  final HttpService? httpService;

  const PostsPage({
    super.key,
    this.httpService,
  });

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  late final HttpService _httpService;
  final TextEditingController _searchController = TextEditingController();

  List<Post> _posts = [];
  String _query = '';
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _httpService = widget.httpService ?? HttpService();
    _loadPosts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<Post> posts = await _httpService.getPosts();
      if (!mounted) return;
      setState(() {
        _posts = posts;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  List<Post> get _filteredPosts {
    final String q = _query.trim().toLowerCase();
    if (q.isEmpty) return _posts;
    return _posts.where((post) {
      final String title = (post.title ?? '').toLowerCase();
      final String body = (post.body ?? '').toLowerCase();
      final String id = '${post.id ?? ''}';
      return title.contains(q) || body.contains(q) || id.contains(q);
    }).toList();
  }

  Future<void> _openCreatePost() async {
    final Post? created = await Navigator.of(context).push<Post>(
      MaterialPageRoute(
        builder: (_) => CreatePost(httpService: _httpService),
      ),
    );

    if (!mounted || created == null) return;

    setState(() {
      _posts = [created, ..._posts.where((p) => p.id != created.id)];
    });
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _query = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Rechercher par titre, contenu ou ID...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  tooltip: 'Effacer',
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                    });
                  },
                  icon: const Icon(Icons.close_rounded),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildStatusState({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? action,
  }) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: scheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 18),
              action,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _buildStatusState(
        icon: Icons.wifi_off_rounded,
        title: 'Connexion impossible',
        subtitle: _errorMessage!,
        action: SizedBox(
          width: 180,
          child: FilledButton.icon(
            onPressed: _loadPosts,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Réessayer'),
          ),
        ),
      );
    }

    final List<Post> visiblePosts = _filteredPosts;

    return Column(
      children: [
        _buildSearchBar(),
        Expanded(
          child: visiblePosts.isEmpty
              ? _buildStatusState(
                  icon: Icons.article_outlined,
                  title: _query.isEmpty
                      ? 'Aucun post disponible'
                      : 'Aucun résultat',
                  subtitle: _query.isEmpty
                      ? 'Tirez vers le bas pour actualiser ou créez un premier post.'
                      : 'Aucun post ne correspond à « $_query ».',
                )
              : RefreshIndicator(
                  onRefresh: _loadPosts,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount: visiblePosts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final Post post = visiblePosts[index];
                      return PostCard(
                        post: post,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PostDetail(post: post),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final int count = _filteredPosts.length;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Flexible(
              child: Text(
                'Liste des Posts',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!_isLoading && _errorMessage == null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _isLoading ? null : _loadPosts,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreatePost,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouveau'),
      ),
    );
  }
}
