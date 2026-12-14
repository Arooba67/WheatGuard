import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/botanical_background.dart';
import '../../widgets/empty_state_widget.dart';
import 'package:intl/intl.dart';

class SystemAlertsScreen extends StatelessWidget {
  const SystemAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text("System Alerts & Feedback")),
      body: BotanicalBackground(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('user_feedback').orderBy('timestamp', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const EmptyStateWidget(
                message: "No alerts found — all clear.",
                icon: Icons.shield_outlined,
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final alert = snapshot.data!.docs[index];
                final data = alert.data() as Map<String, dynamic>;
                final bool isFlagged = data['type'] == 'flagged_content';
                final date = (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
                final status = data['status'] ?? 'pending';

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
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
                    border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05)),
                  ),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: isFlagged ? Colors.red.withOpacity(0.2) : Colors.blue.withOpacity(0.2),
                      child: Icon(
                        isFlagged ? Icons.flag : Icons.feedback,
                        color: isFlagged ? Colors.redAccent : Colors.blueAccent,
                      ),
                    ),
                    title: Text(
                      isFlagged ? "Flagged Post" : "User Feedback",
                      style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                    ),
                    subtitle: Row(
                      children: [
                        Text(
                          DateFormat.yMMMd().format(date),
                          style: const TextStyle(color: AppTheme.sageGreen, fontSize: 12),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (status == 'resolved' ? Colors.green : Colors.orange).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status.toUpperCase(),
                            style: TextStyle(
                              color: status == 'resolved' ? (isDark ? Colors.greenAccent : Colors.green) : Colors.orange, 
                              fontSize: 10, 
                              fontWeight: FontWeight.bold
                            ),
                          ),
                        ),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoRow("From:", data['userName'] ?? "Unknown", isDark),
                            if (!isFlagged) _buildInfoRow("Email:", data['userEmail'] ?? "N/A", isDark),
                            const SizedBox(height: 8),
                            Text("Content:", style: TextStyle(color: isDark ? AppTheme.goldAccent : theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(
                              isFlagged ? (data['postCaption'] ?? "[No Caption]") : (data['message'] ?? ""),
                              style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (isFlagged && data['postOwnerId'] != null)
                                  TextButton.icon(
                                    onPressed: () => _suspendOwner(context, data['postOwnerId']),
                                    icon: const Icon(Icons.block, color: Colors.orangeAccent),
                                    label: const Text("SUSPEND OWNER", style: TextStyle(color: Colors.orangeAccent)),
                                  ),
                                if (data['status'] != 'resolved')
                                  TextButton.icon(
                                    onPressed: () => alert.reference.update({'status': 'resolved'}),
                                    icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                                    label: const Text("RESOLVE", style: TextStyle(color: Colors.green)),
                                  ),
                                TextButton.icon(
                                  onPressed: () => _confirmDelete(context, alert.reference),
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                  label: const Text("DELETE", style: TextStyle(color: Colors.redAccent)),
                                ),
                              ],
                            )
                          ],
                        ),
                      )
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

  Widget _buildInfoRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppTheme.sageGreen, fontSize: 13)),
          const SizedBox(width: 8),
          Text(value, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _suspendOwner(BuildContext context, String uid) async {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.dialogSurfaceOf(context),
        title: const Text("Suspend Account"),
        content: TextField(
          controller: noteController,
          style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87),
          decoration: const InputDecoration(labelText: "Reason for Suspension"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('users').doc(uid).update({
                'status': 'suspended',
                'adminNote': noteController.text.trim(),
              });
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User suspended.")));
              }
            },
            child: const Text("SUSPEND"),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, DocumentReference ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.dialogSurfaceOf(context),
        title: const Text("Delete Alert?"),
        content: const Text("This will permanently remove this alert from the system."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          TextButton(
            onPressed: () {
              ref.delete();
              Navigator.pop(context);
            },
            child: const Text("DELETE", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
