import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/botanical_background.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("User Registry")),
      body: BotanicalBackground(
        child: Column(
          children: [
            _buildSearchField(),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('users').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No users found"));

                  final docs = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final name = (data['name'] ?? "").toString().toLowerCase();
                    final email = (data['email'] ?? "").toString().toLowerCase();
                    return name.contains(_searchQuery.toLowerCase()) || email.contains(_searchQuery.toLowerCase());
                  }).toList();

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final user = docs[index];
                      final data = user.data() as Map<String, dynamic>;
                      final String photoUrl = data['photoUrl'] as String? ?? "";
                      final bool isAdmin = data['role'] == 'admin';
                      final String status = data['status'] ?? 'active';
                      final int reports = data['reportCount'] ?? 0;
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceOf(context),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            )
                          ],
                          border: Border.all(
                            color: status == 'banned' 
                              ? Colors.red 
                              : (status == 'suspended' ? Colors.redAccent.withValues(alpha: 0.5) : (isAdmin ? AppTheme.goldAccent.withValues(alpha: 0.3) : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05))))
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Stack(
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundColor: AppTheme.sageGreen.withValues(alpha: 0.2),
                                backgroundImage: _getProfileImage(photoUrl),
                                child: photoUrl.isEmpty ? Text(data['name']?[0]?.toUpperCase() ?? "?", style: TextStyle(color: isDark ? Colors.white : Colors.black87)) : null,
                              ),
                              if (isAdmin)
                                const Positioned(right: 0, bottom: 0, child: CircleAvatar(radius: 8, backgroundColor: AppTheme.goldAccent, child: Icon(Icons.verified, size: 10, color: Colors.black))),
                              if (status == 'suspended' || status == 'banned')
                                Positioned(
                                  right: 0, 
                                  top: 0, 
                                  child: CircleAvatar(
                                    radius: 8, 
                                    backgroundColor: status == 'banned' ? Colors.red : Colors.orange, 
                                    child: Icon(status == 'banned' ? Icons.block : Icons.gavel, size: 10, color: Colors.white)
                                  )
                                ),
                            ],
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  data['name'] ?? "Anonymous User", 
                                  style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                )
                              ),
                              if (reports > 0)
                                Container(
                                  margin: const EdgeInsets.only(left: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.redAccent, width: 0.5)),
                                  child: Text("$reports REPORTS", style: const TextStyle(color: Colors.redAccent, fontSize: 8, fontWeight: FontWeight.bold)),
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['email'] ?? "", 
                                style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 12,
                                runSpacing: 4,
                                children: [
                                  Text("Role: ${isAdmin ? 'Administrator' : 'User'}", style: TextStyle(color: isAdmin ? AppTheme.goldAccent : (isDark ? AppTheme.sageGreen : theme.colorScheme.primary), fontSize: 10, fontWeight: FontWeight.bold)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: (status == 'active' ? Colors.greenAccent : (status == 'banned' ? Colors.red : (status == 'warned' ? Colors.orangeAccent : Colors.redAccent))).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(status.toUpperCase(), style: TextStyle(
                                      color: status == 'active' ? (isDark ? Colors.greenAccent : Colors.green) : (status == 'banned' ? Colors.red : (status == 'warned' ? Colors.orange : Colors.redAccent)), 
                                      fontSize: 9, 
                                      fontWeight: FontWeight.bold
                                    )),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: _buildActionMenu(context, user.id, data),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          hintText: "Search by name or email...",
          prefixIcon: const Icon(Icons.search, color: AppTheme.goldAccent),
          fillColor: AppTheme.surfaceOf(context),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildActionMenu(BuildContext context, String uid, Map<String, dynamic> data) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white54),
      color: AppTheme.dialogSurfaceOf(context),
      onSelected: (value) {
        if (value == 'edit') {
          _editUser(context, uid, data);
        } else if (value == 'role') {
          _toggleRole(uid, data['role']);
        } else if (value == 'status') {
          _showStatusDialog(context, uid, data);
        } else if (value == 'delete') {
          _confirmDelete(context, uid, data['name']);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'edit',
          child: Row(children: [Icon(Icons.edit, size: 18, color: Colors.blue), SizedBox(width: 10), Text("Edit Info")]),
        ),
        PopupMenuItem(
          value: 'role',
          child: Row(children: [const Icon(Icons.security, size: 18, color: AppTheme.goldAccent), const SizedBox(width: 10), Text(data['role'] == 'admin' ? "Demote to User" : "Make Admin")]),
        ),
        const PopupMenuItem(
          value: 'status',
          child: Row(children: [Icon(Icons.warning_amber_rounded, size: 18, color: Colors.orange), SizedBox(width: 10), Text("Change Status")]),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'delete',
          child: Row(children: [Icon(Icons.delete_forever, size: 18, color: Colors.red), SizedBox(width: 10), Text("Delete Account")]),
        ),
      ],
    );
  }

  void _showStatusDialog(BuildContext context, String uid, Map<String, dynamic> data) {
    String selectedStatus = data['status'] ?? 'active';
    final noteController = TextEditingController(text: data['adminNote'] ?? '');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppTheme.dialogSurfaceOf(context),
            scrollable: true,
            title: Text("User Account Status", style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  isExpanded: true,
                  dropdownColor: AppTheme.dialogSurfaceOf(context),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: InputDecoration(
                    labelText: "Account Status", 
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    filled: true,
                    fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'active', child: Text("Active (Normal)")),
                    DropdownMenuItem(value: 'warned', child: Text("Warned (Notice)")),
                    DropdownMenuItem(value: 'suspended', child: Text("Suspended (Soft)")),
                    DropdownMenuItem(value: 'banned', child: Text("Banned (Hard)")),
                  ],
                  onChanged: (val) => setDialogState(() => selectedStatus = val!),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: noteController,
                  maxLines: 3,
                  style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                  decoration: InputDecoration(
                    labelText: "Admin Message",
                    hintText: "Reason for warn/suspension...",
                    labelStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    filled: true,
                    fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await FirebaseFirestore.instance.collection('users').doc(uid).update({
                      'status': selectedStatus,
                      'adminNote': noteController.text.trim(),
                      if (selectedStatus == 'active') 'reportCount': 0, 
                    });
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("User status updated successfully"))
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Error updating status: $e"), backgroundColor: Colors.redAccent)
                      );
                    }
                  }
                },
                child: const Text("UPDATE STATUS"),
              ),
            ],
          );
        }
      ),
    );
  }

  ImageProvider? _getProfileImage(String url) {
    if (url.isEmpty) return null;
    if (url.startsWith('data:image')) {
      final base64String = url.split(',').last;
      return MemoryImage(base64Decode(base64String));
    }
    return NetworkImage(url);
  }

  void _toggleRole(String uid, String? currentRole) async {
    final newRole = currentRole == 'admin' ? 'user' : 'admin';
    await FirebaseFirestore.instance.collection('users').doc(uid).update({'role': newRole});
  }

  void _editUser(BuildContext context, String uid, Map<String, dynamic> data) {
    final nameController = TextEditingController(text: data['name']);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.dialogSurfaceOf(context),
        title: Text("Edit User Profile", style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
        content: TextField(
          controller: nameController, 
          style: TextStyle(color: isDark ? Colors.white : Colors.black87), 
          decoration: InputDecoration(
            labelText: "Display Name",
            filled: true,
            fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          )
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('users').doc(uid).update({'name': nameController.text});
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("UPDATE"),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String uid, String name) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.dialogSurfaceOf(context),
        title: Text("Security Alert", style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
        content: Text("Proceed with permanent deletion of $name? All data for this user will be lost.", style: TextStyle(color: isDark ? Colors.white70 : Colors.black54)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('users').doc(uid).delete();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("DELETE", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
