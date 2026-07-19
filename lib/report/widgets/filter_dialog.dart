// lib/report/widgets/filter_dialog.dart
//
// Dialog moja ya filter inayotumika kwenye reports zote (Transaction,
// Commission, VAT, Cash & Float, Expense) - inarudisha ReportFilterModel
// iliyojazwa. Hii ndiyo widget "moja ya filter" tuliyokubaliana kuepuka
// kuandika filter mara sita.
//
// network/users list zinapitishwa na page husika (zinatoka kwenye
// endpoints tofauti - /networks, /agent-profile n.k) - dialog hii
// haifanyi network call yenyewe, ni presentation tu.

import 'package:flutter/material.dart';
import '../models/report_filter_model.dart';
import '../utils/report_constants.dart';

class ReportNetworkOption {
  final int id;
  final String name;
  const ReportNetworkOption({required this.id, required this.name});
}

class ReportUserOption {
  final int id;
  final String fullname;
  const ReportUserOption({required this.id, required this.fullname});
}

// Inaonyesha dialog na inarudisha ReportFilterModel mpya, au null kama
// mtumiaji ame-cancel.
Future<ReportFilterModel?> showReportFilterDialog({
  required BuildContext context,
  ReportFilterModel initialFilter = const ReportFilterModel(),
  List<ReportNetworkOption>? networks,
  List<ReportUserOption>? users,
}) {
  return showModalBottomSheet<ReportFilterModel>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _FilterSheet(
      initialFilter: initialFilter,
      networks: networks,
      users: users,
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  final ReportFilterModel initialFilter;
  final List<ReportNetworkOption>? networks;
  final List<ReportUserOption>? users;

  const _FilterSheet({
    required this.initialFilter,
    this.networks,
    this.users,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  DateTime? _startDate;
  DateTime? _endDate;
  int? _networkId;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialFilter.startDate;
    _endDate = widget.initialFilter.endDate;
    _networkId = widget.initialFilter.networkId;
    _userId = widget.initialFilter.userId;
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Chagua tarehe';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void _clearAll() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _networkId = null;
      _userId = null;
    });
  }

  void _apply() {
    Navigator.pop(
      context,
      ReportFilterModel(
        startDate: _startDate,
        endDate: _endDate,
        networkId: _networkId,
        userId: _userId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Filter Report',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: _clearAll,
                child: const Text('Futa yote'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Text(
            'Muda',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(isStart: true),
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text(_formatDate(_startDate)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(isStart: false),
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text(_formatDate(_endDate)),
                ),
              ),
            ],
          ),

          if (widget.networks != null && widget.networks!.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Network',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: _networkId,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              hint: const Text('Zote'),
              items: widget.networks!
                  .map((n) => DropdownMenuItem(
                        value: n.id,
                        child: Text(n.name),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _networkId = value),
            ),
          ],

          if (widget.users != null && widget.users!.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Mtumiaji',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: _userId,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              hint: const Text('Wote'),
              items: widget.users!
                  .map((u) => DropdownMenuItem(
                        value: u.id,
                        child: Text(u.fullname),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _userId = value),
            ),
          ],

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _apply,
              style: ElevatedButton.styleFrom(
                backgroundColor: ReportConstants.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Tumia Filter'),
            ),
          ),
        ],
      ),
    );
  }
}