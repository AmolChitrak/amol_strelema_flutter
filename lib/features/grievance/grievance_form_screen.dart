import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../core/widgets/common_widgets.dart';
import '../dashboard/models/client_models.dart';
import '../dashboard/providers/dashboard_providers.dart';
import 'models/grievance.dart';
import 'providers/grievance_providers.dart';
import 'widgets/grievance_widgets.dart';

class GrievanceFormScreen extends ConsumerStatefulWidget {
  const GrievanceFormScreen({super.key});

  @override
  ConsumerState<GrievanceFormScreen> createState() => _GrievanceFormScreenState();
}

class _GrievanceFormScreenState extends ConsumerState<GrievanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _clientId, _wardId, _category, _photoPath;
  SentimentType _sentiment = SentimentType.neutral;
  bool _saving = false;
  bool _submittedOnce = false;

  bool get _isFormReady =>
      Validators.citizenName(_nameCtrl.text) == null &&
      Validators.mobileNumber(_mobileCtrl.text) == null &&
      _clientId != null &&
      _wardId != null &&
      _category != null &&
      Validators.notes(_notesCtrl.text) == null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(List<PoliticalClient> clients) async {
    if (_saving) return;

    setState(() => _submittedOnce = true);
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            backgroundColor: AppTheme.negative,
            content: Text('Please fill all required fields properly.'),
          ),
        );
      return;
    }

    final client = clients.cast<PoliticalClient?>().firstWhere(
      (c) => c?.id == _clientId,
      orElse: () => null,
    );
    final ward = client?.wards.cast<WardReport?>().firstWhere(
      (w) => w?.id == _wardId,
      orElse: () => null,
    );
    if (client == null || ward == null) return;

    setState(() => _saving = true);
    try {
      final saved = await ref.read(grievanceListProvider.notifier).addGrievance(
        citizenName: _nameCtrl.text,
        mobileNumber: _mobileCtrl.text,
        clientId: client.id,
        clientName: client.name,
        wardId: ward.id,
        wardName: ward.name,
        issueCategory: _category!,
        sentiment: _sentiment,
        notes: _notesCtrl.text,
        photoPath: _photoPath,
      );

      if (!mounted) return;
      _formKey.currentState?.reset();
      _nameCtrl.clear();
      _mobileCtrl.clear();
      _notesCtrl.clear();
      setState(() {
        _clientId = null;
        _wardId = null;
        _category = null;
        _photoPath = null;
        _sentiment = SentimentType.neutral;
        _submittedOnce = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved offline (ID: ${saved.shortId})')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Log Grievance')),
      body: clientsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StatePlaceholder(
          icon: Icons.error_outline,
          title: 'Failed to load clients',
          message: '$e',
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(clientsProvider),
        ),
        data: (clients) {
          final client = clients.cast<PoliticalClient?>().firstWhere(
            (c) => c?.id == _clientId,
            orElse: () => null,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Form(
              key: _formKey,
              autovalidateMode: _submittedOnce
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    onChanged: (_) => setState(() {}),
                    validator: Validators.citizenName,
                    decoration: const InputDecoration(labelText: 'Citizen Name *'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _mobileCtrl,
                    keyboardType: TextInputType.phone,
                    onChanged: (_) => setState(() {}),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validator: Validators.mobileNumber,
                    decoration: const InputDecoration(labelText: '10-Digit Mobile *', prefixText: '+91 '),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    key: ValueKey('client_$_clientId'),
                    initialValue: _clientId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Political Client *'),
                    items: clients
                        .map((c) => DropdownMenuItem(value: c.id, child: Text('${c.name} — ${c.constituency}')))
                        .toList(),
                    onChanged: (v) => setState(() {
                      _clientId = v;
                      _wardId = null;
                    }),
                    validator: (v) => Validators.requiredField(v, 'a client'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    key: ValueKey(_clientId),
                    initialValue: _wardId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Ward *'),
                    items: (client?.wards ?? const <WardReport>[])
                        .map((w) => DropdownMenuItem(value: w.id, child: Text(w.name)))
                        .toList(),
                    onChanged: client == null ? null : (v) => setState(() => _wardId = v),
                    validator: (v) => Validators.requiredField(v, 'a ward'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    key: ValueKey('category_$_category'),
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Issue Category *'),
                    items: AppConstants.issueCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _category = v),
                    validator: (v) => Validators.requiredField(v, 'a category'),
                  ),
                  const SizedBox(height: 12),
                  SentimentChips(
                    selected: _sentiment,
                    onChanged: (v) => setState(() => _sentiment = v),
                  ),
                  const SizedBox(height: 10),
                  PhotoPickerField(
                    photoPath: _photoPath,
                    onChanged: (v) => setState(() => _photoPath = v),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _notesCtrl,
                    minLines: 3,
                    maxLines: 4,
                    onChanged: (_) => setState(() {}),
                    validator: Validators.notes,
                    decoration: const InputDecoration(labelText: 'Notes *', alignLabelWithHint: true),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _saving ? null : () => _submit(clients),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isFormReady
                            ? AppTheme.primary
                            : const Color(0xFFCBD5E1),
                        foregroundColor: _isFormReady
                            ? Colors.white
                            : const Color(0xFF475569),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.save_alt_rounded),
                      label: Text(_saving ? 'Saving...' : 'Save Offline'),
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
}
