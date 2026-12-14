import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/botanical_background.dart';
import '../../widgets/empty_state_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ManagePostsScreen extends StatelessWidget {
  const ManagePostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text("Moderate Community")),
      body: BotanicalBackground(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('community_posts').orderBy('timestamp', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const EmptyStateWidget(
                message: "No posts to moderate yet.",
                icon: Icons.forum_outlined,
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final post = snapshot.data!.docs[index];
                final data = post.data() as Map<String, dynamic>;
                final String imageUrl = data['imageUrl'] as String? ?? "";
                final String userPhoto = data['userPhoto'] as String? ?? "";

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceOf(context),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ],
                    border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.sageGreen,
                          backgroundImage: _getImageProvider(userPhoto),
                          child: (data['userName'] != null && (data['userName'] as String).isNotEmpty) 
                              ? Text((data['userName'] as String)[0].toUpperCase()) 
                              : const Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(
                          data['userName'] ?? "Unknown", 
                          style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)
                        ),
                        subtitle: Text("ID: ${post.id}", style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        trailing: PopupMenuButton(
                          icon: Icon(Icons.more_vert, color: isDark ? Colors.white54 : Colors.black54),
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'delete', child: Text("Delete Post", style: TextStyle(color: Colors.red))),
                          ],
                          onSelected: (value) {
                            if (value == 'delete') _deletePost(context, post.id);
                          },
                        ),
                      ),
                      if (imageUrl.isNotEmpty)
                        GestureDetector(
                          onTap: () => _showFullScreenImage(context, imageUrl),
                          child: Container(
                            height: 200,
                            width: double.infinity,
                            color: Colors.black12,
                            child: _buildPostImage(imageUrl),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          data['caption'] ?? "", 
                          style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  ImageProvider? _getImageProvider(String url) {
    if (url.isEmpty) return null;
    if (url.startsWith('data:image')) {
      final base64String = url.split(',').last;
      return MemoryImage(base64Decode(base64String));
    }
    return CachedNetworkImageProvider(url);
  }

  Widget _buildPostImage(String data) {
    if (data.startsWith('data:image')) {
      try {
        final base64String = data.split(',').last;
        return Image.memory(base64Decode(base64String), width: double.infinity, fit: BoxFit.cover);
      } catch (e) {
        return const Center(child: Icon(Icons.broken_image, color: Colors.red));
      }
    }
    return CachedNetworkImage(
      imageUrl: data,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(color: Colors.white10),
      errorWidget: (context, url, error) => const Icon(Icons.broken_image),
    );
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(color: Colors.black.withValues(alpha: 0.9), width: double.infinity, height: double.infinity),
            ),
            _buildPostImage(imageUrl),
            Positioned(
              top: 40, right: 20,
              child: IconButton(icon: const Icon(Icons.close, color: Colors.white, size: 30), onPressed: () => Navigator.pop(context)),
            ),
          ],
        ),
      ),
    );
  }

  void _deletePost(BuildContext context, String postId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.dialogSurfaceOf(context),
        title: const Text("Permanently Delete?"),
        content: const Text("This will remove the post from the community forever."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('community_posts').doc(postId).delete();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("DELETE", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
