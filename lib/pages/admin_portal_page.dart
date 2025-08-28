import 'package:flutter/material.dart';
import 'package:institutation_payment_system/models/institution_models.dart';
import 'package:institutation_payment_system/services/firebase_institution_repository.dart';

class AdminPortalPage extends StatefulWidget {
  const AdminPortalPage({super.key});

  @override
  State<AdminPortalPage> createState() => _AdminPortalPageState();
}

class _AdminPortalPageState extends State<AdminPortalPage> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _repo = FirebaseInstitutionRepository();
  List<InstitutionRequestModel> _pending = [];
  List<InstitutionRequestModel> _institutions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final pending = await _repo.getPendingRequests();
      final institutions = await _repo.getApprovedInstitutions();
      if (!mounted) return;
      setState(() {
        _pending = pending;
        _institutions = institutions;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $e')),
      );
    }
  }

  Future<void> _approve(String documentId) async {
    try {
      final uniqueId = await _repo.generateUniqueInstitutionId();
      final credentials = _repo.generateCredentials(_pending.firstWhere((p) => p.id == documentId).institutionName);
      
      await _repo.approveInstitutionRequest(
        documentId: documentId,
        uniqueInstitutionId: uniqueId,
        credentials: credentials,
        adminNotes: 'Approved by admin',
      );
      
      if (!mounted) return;
      await _refresh();
      if (!mounted) return;
      
      final approvedInstitution = _institutions.firstWhere((i) => i.id == documentId);
      await showDialog(
        context: context,
        builder: (ctx) => _EmailPreviewDialog(
          toEmail: approvedInstitution.email,
          instId: uniqueId,
          username: credentials.username,
          password: credentials.password,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error approving request: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _reject(String documentId) async {
    try {
      await _repo.rejectInstitutionRequest(
        documentId: documentId,
        adminNotes: 'Rejected by admin',
      );
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request rejected')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error rejecting request: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Portal'),
        bottom: TabBar(controller: _tabController, tabs: const [Tab(text: 'Pending Requests'), Tab(text: 'Institutions')]),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _refresh,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _PendingList(pending: _pending, onApprove: _approve, onReject: _reject),
                    _InstitutionsList(institutions: _institutions),
                  ],
                ),
              ),
      ),
    );
  }
}

class _PendingList extends StatelessWidget {
  final List<InstitutionRequestModel> pending;
  final Future<void> Function(String) onApprove;
  final Future<void> Function(String) onReject;
  const _PendingList({required this.pending, required this.onApprove, required this.onReject});

  @override
  Widget build(BuildContext context) {
    if (pending.isEmpty) {
      return const Center(child: Text('No pending requests'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: pending.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final p = pending[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.apartment, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(child: Text(p.institutionName, style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis, softWrap: true)),
              ]),
              const SizedBox(height: 8),
              _InfoRow(icon: Icons.person_outline, label: 'Contact', value: p.personName),
              _InfoRow(icon: Icons.phone, label: 'Phone', value: p.phoneNumber),
              _InfoRow(icon: Icons.email_outlined, label: 'Email', value: p.email),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(onPressed: () => onReject(p.id), icon: const Icon(Icons.close, color: Colors.red), label: const Text('Reject')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(onPressed: () => onApprove(p.id), icon: const Icon(Icons.check), label: const Text('Approve')),
                ),
              ]),
            ]),
          ),
        );
      },
    );
  }
}

class _InstitutionsList extends StatelessWidget {
  final List<InstitutionRequestModel> institutions;
  const _InstitutionsList({required this.institutions});

  @override
  Widget build(BuildContext context) {
    if (institutions.isEmpty) {
      return const Center(child: Text('No approved institutions yet'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: institutions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final i = institutions[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.verified, color: Colors.green),
                const SizedBox(width: 8),
                Expanded(child: Text(i.institutionName, style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 8),
                if (i.uniqueInstitutionId != null)
                  Chip(label: Text(i.uniqueInstitutionId!)),
              ]),
              const SizedBox(height: 8),
              _InfoRow(icon: Icons.person_outline, label: 'Contact', value: i.personName),
              _InfoRow(icon: Icons.phone, label: 'Phone', value: i.phoneNumber),
              _InfoRow(icon: Icons.email_outlined, label: 'Email', value: i.email),
              if (i.loginCredentials?.username != null)
                _InfoRow(icon: Icons.lock_outline, label: 'Username', value: i.loginCredentials!.username),
              if (i.approvedAt != null)
                _InfoRow(icon: Icons.calendar_today, label: 'Approved', value: '${i.approvedAt!.day}/${i.approvedAt!.month}/${i.approvedAt!.year}'),
            ]),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon; final String label; final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: Colors.blue),
        const SizedBox(width: 8),
        Text('$label: ', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        Expanded(child: Text(value, overflow: TextOverflow.ellipsis, softWrap: true)),
      ]),
    );
  }
}

class _EmailPreviewDialog extends StatelessWidget {
  final String toEmail; final String instId; final String username; final String password;
  const _EmailPreviewDialog({required this.toEmail, required this.instId, required this.username, required this.password});
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Credentials emailed'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('To: $toEmail'),
          const SizedBox(height: 8),
          Text('Subject: Institution Registration Approved'),
          const Divider(),
          Text('Dear Institution Owner,\n\nYour registration has been approved.\n\nInstitution ID: $instId\nUsername: $username\nPassword: $password\n\nPlease keep this information secure.'),
          const SizedBox(height: 12),
          Text('Note: This is a simulated email for demo purposes.'),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
      ],
    );
  }
}
