import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/schools/schools_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/subscriptions_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/models/schools/school_model.dart';
import 'package:ramyaedu_app/modules/super_admin/models/subscription_item_model.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';

class SubscriptionsPage extends StatelessWidget {
  const SubscriptionsPage({super.key});

  static final RegExp _isoDateRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  Color _statusColor(String status) {
    switch (status) {
      case 'Active':
        return AppTheme.success;
      case 'Trial':
        return AppTheme.sky;
      case 'Cancelled':
        return AppTheme.textSecondary;
      default:
        return AppTheme.danger;
    }
  }

  String _fmtDate(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  String _suggestedExpiry(String startIso, String cycle) {
    final start = DateTime.tryParse(startIso) ?? DateTime.now();
    switch (cycle) {
      case 'Annual':
        return _fmtDate(DateTime(start.year + 1, start.month, start.day));
      case 'Quarterly':
        return _fmtDate(DateTime(start.year, start.month + 3, start.day));
      case 'Monthly':
        return _fmtDate(DateTime(start.year, start.month + 1, start.day));
      default:
        return _fmtDate(DateTime(start.year + 1, start.month, start.day));
    }
  }

  Future<void> _pickDate(
    BuildContext context,
    TextEditingController targetCtrl, {
    VoidCallback? onPicked,
  }) async {
    final initial = DateTime.tryParse(targetCtrl.text.trim()) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      targetCtrl.text = _fmtDate(picked);
      onPicked?.call();
    }
  }

  Future<void> _openCreateOrEditDialog(
    BuildContext context,
    SubscriptionsController controller, {
    SubscriptionItemModel? existing,
  }) async {
    if (controller.autoFetch) {
      controller.ensureSchoolsLoaded();
    }

    final formKey = GlobalKey<FormState>();
    final List<SchoolModel> schools = Get.isRegistered<SchoolsController>()
        ? Get.find<SchoolsController>().schools.toList()
        : const <SchoolModel>[];

    final isEdit = existing != null;
    final initialSchool = existing == null
        ? (schools.isNotEmpty ? schools.first : null)
        : schools.firstWhereOrNull(
            (s) =>
                s.schoolCode.toLowerCase() == existing.schoolId.toLowerCase(),
          );

    String? selectedSchoolId = initialSchool?.id;

    final schoolIdCtrl = TextEditingController(
      text: existing?.schoolId ?? initialSchool?.schoolCode ?? '',
    );
    final schoolNameCtrl = TextEditingController(
      text: existing?.schoolName ?? initialSchool?.schoolName ?? '',
    );
    final planCtrl = TextEditingController(
      text: existing?.planName ?? 'Annual Base Package',
    );
    final amountCtrl = TextEditingController(
      text: existing != null ? existing.amount.toStringAsFixed(0) : '',
    );
    final now = DateTime.now();
    final startCtrl = TextEditingController(
      text: existing?.startDate ?? _fmtDate(now),
    );
    String billingCycle = existing?.billingCycle ?? 'Annual';
    final expiryCtrl = TextEditingController(
      text: existing?.expiryDate ?? _suggestedExpiry(startCtrl.text, billingCycle),
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    final customGraceCtrl = TextEditingController(
      text: existing?.gracePeriodDays != null
          ? '${existing!.gracePeriodDays}'
          : '',
    );
    String status = existing?.status ?? 'Active';
    bool autoRenew = existing?.autoRenew ?? false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
            isEdit ? 'Edit School Subscription' : 'Assign School Subscription',
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isEdit && schools.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: schools.any((s) => s.id == selectedSchoolId)
                            ? selectedSchoolId
                            : null,
                        decoration:
                            const InputDecoration(labelText: 'Select School'),
                        items: schools
                            .map((s) => DropdownMenuItem<String>(
                                  value: s.id,
                                  child: Text(
                                    '${s.schoolName} (${s.schoolCode})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (docId) {
                          final match =
                              schools.firstWhereOrNull((s) => s.id == docId);
                          if (match != null) {
                            setState(() {
                              selectedSchoolId = match.id;
                              schoolIdCtrl.text = match.schoolCode;
                              schoolNameCtrl.text = match.schoolName;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: schoolIdCtrl,
                      decoration:
                          const InputDecoration(labelText: 'School Code *'),
                      validator: (v) =>
                          (v == null || v.trim().length < 2) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: schoolNameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'School Name *'),
                      validator: (v) =>
                          (v == null || v.trim().length < 2) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: planCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Plan Name *'),
                      validator: (v) =>
                          (v == null || v.trim().length < 2) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Agreed Amount (INR) *',
                              hintText: 'Enter agreed amount',
                            ),
                            validator: (v) {
                              final n = double.tryParse((v ?? '').trim());
                              return (n == null || n < 0)
                                  ? 'Enter valid amount'
                                  : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: billingCycle,
                            decoration:
                                const InputDecoration(labelText: 'Cycle'),
                            items: const [
                              'Annual',
                              'Quarterly',
                              'Monthly',
                              'Custom',
                            ]
                                .map((c) =>
                                    DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() {
                                  billingCycle = v;
                                  if (!isEdit && v != 'Custom') {
                                    expiryCtrl.text =
                                        _suggestedExpiry(startCtrl.text, v);
                                  }
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: startCtrl,
                            decoration: InputDecoration(
                              labelText: 'Start Date (YYYY-MM-DD) *',
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.calendar_today_rounded,
                                    size: 18),
                                onPressed: () => _pickDate(
                                  ctx,
                                  startCtrl,
                                  onPicked: () {
                                    if (!isEdit && billingCycle != 'Custom') {
                                      setState(() {
                                        expiryCtrl.text = _suggestedExpiry(
                                          startCtrl.text,
                                          billingCycle,
                                        );
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                            validator: (v) => _isoDateRe.hasMatch((v ?? '').trim())
                                ? null
                                : 'Use YYYY-MM-DD',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: expiryCtrl,
                            decoration: InputDecoration(
                              labelText: 'Expiry Date (YYYY-MM-DD) *',
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.event_rounded, size: 18),
                                onPressed: () => _pickDate(ctx, expiryCtrl),
                              ),
                            ),
                            validator: (v) {
                              final exp = (v ?? '').trim();
                              if (!_isoDateRe.hasMatch(exp)) {
                                return 'Use YYYY-MM-DD';
                              }
                              if (exp.compareTo(startCtrl.text.trim()) < 0) {
                                return 'Must be >= Start';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const ['Active', 'Trial', 'Expired', 'Cancelled']
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => status = v);
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Auto-Renew Enabled'),
                      value: autoRenew,
                      onChanged: (v) => setState(() => autoRenew = v),
                    ),
                    TextFormField(
                      controller: customGraceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Custom Read-Only Grace Days (Optional)',
                        hintText: 'Leave blank for default (15 days)',
                        helperText:
                            'After expiry, school enters Read-Only for these days, then Full Block.',
                      ),
                      validator: (v) {
                        final raw = (v ?? '').trim();
                        if (raw.isEmpty) return null;
                        final n = int.tryParse(raw);
                        return (n == null || n < 0 || n > 365)
                            ? 'Enter 0 to 365 days'
                            : null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesCtrl,
                      decoration: const InputDecoration(labelText: 'Notes'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            Obx(
              () => ElevatedButton(
                onPressed: controller.isSaving.value
                    ? null
                    : () async {
                        if (!(formKey.currentState?.validate() ?? false)) return;
                        final payload = {
                          'schoolId': schoolIdCtrl.text.trim().toUpperCase(),
                          'schoolName': schoolNameCtrl.text.trim(),
                          'planName': planCtrl.text.trim(),
                          'amount': double.parse(amountCtrl.text.trim()),
                          'currency': existing?.currency ?? 'INR',
                          'billingCycle': billingCycle,
                          'startDate': startCtrl.text.trim(),
                          'expiryDate': expiryCtrl.text.trim(),
                          'status': status,
                          'autoRenew': autoRenew,
                          'gracePeriodDays': customGraceCtrl.text.trim().isEmpty
                              ? null
                              : int.parse(customGraceCtrl.text.trim()),
                          'notes': notesCtrl.text.trim(),
                        };
                        final ok = isEdit
                            ? await controller.updateSubscription(
                                existing.id,
                                payload,
                              )
                            : await controller.createSubscription(payload);
                        if (ok && ctx.mounted) Navigator.pop(ctx);
                      },
                child: Text(
                  controller.isSaving.value
                      ? 'Saving...'
                      : isEdit
                          ? 'Save Changes'
                          : 'Create Subscription',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openRenewDialog(
    BuildContext context,
    SubscriptionsController controller,
    SubscriptionItemModel sub,
  ) async {
    final formKey = GlobalKey<FormState>();
    final now = DateTime.now();
    final todayIso = _fmtDate(now);
    final oldExpiry = DateTime.tryParse(sub.expiryDate);
    final nextStartDt = (oldExpiry != null && oldExpiry.isAfter(now))
        ? oldExpiry.add(const Duration(days: 1))
        : now;
    final startCtrl = TextEditingController(text: _fmtDate(nextStartDt));
    String billingCycle = sub.billingCycle;
    final expiryCtrl = TextEditingController(
      text: _suggestedExpiry(startCtrl.text, billingCycle),
    );
    final planCtrl = TextEditingController(text: sub.planName);
    final amountCtrl = TextEditingController(
      text: sub.amount.toStringAsFixed(0),
    );
    final notesCtrl = TextEditingController(text: sub.notes);
    final customGraceCtrl = TextEditingController(
      text: sub.gracePeriodDays != null ? '${sub.gracePeriodDays}' : '',
    );
    bool autoRenew = sub.autoRenew;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Renew Subscription • ${sub.schoolName}'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceMuted,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        'Current term: ${sub.startDate} → ${sub.expiryDate} (${sub.status})',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: planCtrl,
                      decoration: const InputDecoration(labelText: 'Plan Name *'),
                      validator: (v) =>
                          (v == null || v.trim().length < 2) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Renewal Amount (INR) *',
                            ),
                            validator: (v) {
                              final n = double.tryParse((v ?? '').trim());
                              return (n == null || n < 0)
                                  ? 'Enter valid amount'
                                  : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: billingCycle,
                            decoration:
                                const InputDecoration(labelText: 'Cycle'),
                            items: const [
                              'Annual',
                              'Quarterly',
                              'Monthly',
                              'Custom',
                            ]
                                .map((c) =>
                                    DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() {
                                  billingCycle = v;
                                  if (v != 'Custom') {
                                    expiryCtrl.text =
                                        _suggestedExpiry(startCtrl.text, v);
                                  }
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: startCtrl,
                            decoration: InputDecoration(
                              labelText: 'New Start Date *',
                              hintText: todayIso,
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.calendar_today_rounded,
                                    size: 18),
                                onPressed: () => _pickDate(
                                  ctx,
                                  startCtrl,
                                  onPicked: () {
                                    if (billingCycle != 'Custom') {
                                      setState(() {
                                        expiryCtrl.text = _suggestedExpiry(
                                          startCtrl.text,
                                          billingCycle,
                                        );
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                            validator: (v) => _isoDateRe.hasMatch((v ?? '').trim())
                                ? null
                                : 'Use YYYY-MM-DD',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: expiryCtrl,
                            decoration: InputDecoration(
                              labelText: 'New Expiry Date *',
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.event_rounded, size: 18),
                                onPressed: () => _pickDate(ctx, expiryCtrl),
                              ),
                            ),
                            validator: (v) {
                              final exp = (v ?? '').trim();
                              if (!_isoDateRe.hasMatch(exp)) {
                                return 'Use YYYY-MM-DD';
                              }
                              if (exp.compareTo(startCtrl.text.trim()) < 0) {
                                return 'Must be >= Start';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Auto-Renew Enabled'),
                      value: autoRenew,
                      onChanged: (v) => setState(() => autoRenew = v),
                    ),
                    TextFormField(
                      controller: customGraceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Custom Read-Only Grace Days (Optional)',
                        hintText: 'Leave blank for default (15 days)',
                      ),
                      validator: (v) {
                        final raw = (v ?? '').trim();
                        if (raw.isEmpty) return null;
                        final n = int.tryParse(raw);
                        return (n == null || n < 0 || n > 365)
                            ? 'Enter 0 to 365 days'
                            : null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesCtrl,
                      decoration: const InputDecoration(labelText: 'Renewal Notes'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            Obx(
              () => ElevatedButton.icon(
                onPressed: controller.isSaving.value
                    ? null
                    : () async {
                        if (!(formKey.currentState?.validate() ?? false)) return;
                        final ok = await controller.renewSubscription(
                          sub.id,
                          {
                            'startDate': startCtrl.text.trim(),
                            'expiryDate': expiryCtrl.text.trim(),
                            'planName': planCtrl.text.trim(),
                            'amount': double.parse(amountCtrl.text.trim()),
                            'billingCycle': billingCycle,
                            'autoRenew': autoRenew,
                            'gracePeriodDays': customGraceCtrl.text.trim().isEmpty
                                ? null
                                : int.parse(customGraceCtrl.text.trim()),
                            'notes': notesCtrl.text.trim(),
                          },
                        );
                        if (ok && ctx.mounted) Navigator.pop(ctx);
                      },
                icon: const Icon(Icons.autorenew_rounded, size: 18),
                label: Text(
                  controller.isSaving.value ? 'Renewing...' : 'Confirm Renewal',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<SubscriptionsController>()
        ? Get.find<SubscriptionsController>()
        : Get.put(SubscriptionsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Subscription Management',
            subtitle:
                'Manage school plans, billing cycles, renewal terms, and subscription statuses.',
            icon: Icons.subscriptions_rounded,
            onRefresh: controller.fetchSubscriptions,
            actionLabel: 'Assign Subscription',
            onAction: () => _openCreateOrEditDialog(context, controller),
          ),
          const SizedBox(height: 18),
          Obx(() {
            final total = controller.items.length;
            final active = controller.activeCount;
            final trial = controller.trialCount;
            final expiring = controller.expiringSoonCount;
            final inactive = controller.inactiveOrExpiredCount;

            return LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 960
                    ? 4
                    : constraints.maxWidth >= 560
                        ? 2
                        : 1;
                final cards = [
                  PremiumStatCard(
                    title: 'Total Subscriptions',
                    value: '$total',
                    subtitle: 'All assigned records',
                    icon: Icons.subscriptions_rounded,
                    color: AppTheme.indigo,
                  ),
                  PremiumStatCard(
                    title: 'Active Plans',
                    value: '$active',
                    subtitle: 'Currently active',
                    icon: Icons.verified_rounded,
                    color: AppTheme.success,
                  ),
                  PremiumStatCard(
                    title: 'Trial / Expiring Soon',
                    value: '$trial / $expiring',
                    subtitle: 'Trials & ≤30d expiry',
                    icon: Icons.schedule_rounded,
                    color: AppTheme.warning,
                  ),
                  PremiumStatCard(
                    title: 'Expired / Cancelled',
                    value: '$inactive',
                    subtitle: 'Require renewal action',
                    icon: Icons.event_busy_rounded,
                    color: AppTheme.danger,
                  ),
                ];

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cards.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 112,
                  ),
                  itemBuilder: (_, idx) => cards[idx],
                );
              },
            );
          }),
          const SizedBox(height: 18),
          Container(
            decoration: AppTheme.elevatedCardDecoration,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  onChanged: (v) => controller.searchQuery.value = v,
                  decoration: const InputDecoration(
                    hintText: 'Search by school name, code, plan, or notes...',
                    prefixIcon: Icon(Icons.search_rounded, color: AppTheme.indigo),
                  ),
                ),
                const SizedBox(height: 14),
                Obx(
                  () => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      'All',
                      'Active',
                      'Trial',
                      'Expiring Soon',
                      'Expired',
                      'Cancelled',
                    ]
                        .map(
                          (f) => ChoiceChip(
                            label: Text(f),
                            showCheckmark: false,
                            selected: controller.statusFilter.value == f,
                            labelStyle: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: controller.statusFilter.value == f
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                            ),
                            selectedColor: AppTheme.indigo,
                            onSelected: (_) =>
                                controller.statusFilter.value = f,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchSubscriptions,
              );
            }
            if (controller.isLoading.value && controller.items.isEmpty) {
              return Container(
                decoration: AppTheme.elevatedCardDecoration,
                padding: const EdgeInsets.all(40),
                child: const Center(child: CircularProgressIndicator()),
              );
            }
            final rows = controller.filteredItems;
            if (rows.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.subscriptions_outlined,
                title: 'No subscriptions found',
                subtitle:
                    'Click Assign Subscription to create a subscription record for a registered school.',
              );
            }

            return Container(
              width: double.infinity,
              decoration: AppTheme.elevatedCardDecoration,
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 20,
                  horizontalMargin: 18,
                  columns: const [
                    DataColumn(label: Text('SCHOOL')),
                    DataColumn(label: Text('PLAN')),
                    DataColumn(label: Text('CYCLE')),
                    DataColumn(label: Text('AMOUNT')),
                    DataColumn(label: Text('TERM')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rows: rows.map((sub) {
                    final days = sub.daysRemaining;
                    final termHint = days == null
                        ? ''
                        : days < 0
                            ? ' (${days.abs()}d overdue)'
                            : days <= 30
                                ? ' (${days}d left)'
                                : '';

                    return DataRow(
                      cells: [
                        DataCell(Text(
                          '${sub.schoolName} (${sub.schoolId})',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        )),
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sub.planName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (sub.notes.isNotEmpty)
                                Text(
                                  sub.notes,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(sub.billingCycle),
                              if (sub.autoRenew) ...[
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.autorenew_rounded,
                                  size: 15,
                                  color: AppTheme.success,
                                ),
                              ],
                            ],
                          ),
                        ),
                        DataCell(
                          Text(
                            '${sub.currency} ${sub.amount.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${sub.startDate} -> ${sub.expiryDate}$termHint',
                                style: TextStyle(
                                  color: sub.isPastExpiry
                                      ? AppTheme.danger
                                      : sub.isExpiringSoon
                                          ? AppTheme.warning
                                          : AppTheme.textPrimary,
                                  fontWeight: (sub.isPastExpiry ||
                                          sub.isExpiringSoon)
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                              Text(
                                sub.gracePeriodDays != null
                                    ? 'Custom Read-Only: ${sub.gracePeriodDays}d'
                                    : 'Read-Only Grace: ${sub.effectiveGraceDays}d',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        DataCell(
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              ErpStatusPill(
                                label: sub.status,
                                color: _statusColor(sub.status),
                              ),
                              if (sub.accessMode == 'read_only')
                                ErpStatusPill(
                                  label:
                                      'Read-Only (${sub.graceDaysRemaining}d)',
                                  color: AppTheme.warning,
                                )
                              else if (sub.accessMode == 'blocked')
                                const ErpStatusPill(
                                  label: 'Blocked',
                                  color: AppTheme.danger,
                                ),
                            ],
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextButton.icon(
                                onPressed: () =>
                                    _openRenewDialog(context, controller, sub),
                                icon: const Icon(Icons.autorenew_rounded, size: 16),
                                label: const Text('Renew'),
                              ),
                              IconButton(
                                tooltip: 'Edit Subscription',
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: AppTheme.indigo,
                                  size: 19,
                                ),
                                onPressed: () => _openCreateOrEditDialog(
                                  context,
                                  controller,
                                  existing: sub,
                                ),
                              ),
                              PopupMenuButton<String>(
                                tooltip: 'Change Status',
                                icon: const Icon(Icons.more_vert_rounded, size: 19),
                                onSelected: (next) =>
                                    controller.updateStatus(sub.id, next),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'Active',
                                    child: Text('Mark Active'),
                                  ),
                                  PopupMenuItem(
                                    value: 'Trial',
                                    child: Text('Mark Trial'),
                                  ),
                                  PopupMenuItem(
                                    value: 'Expired',
                                    child: Text('Mark Expired'),
                                  ),
                                  PopupMenuItem(
                                    value: 'Cancelled',
                                    child: Text('Cancel Subscription'),
                                  ),
                                ],
                              ),
                              IconButton(
                                tooltip: 'Delete Subscription',
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppTheme.danger,
                                ),
                                onPressed: () async {
                                  final ok = await showErpDeleteDialog(
                                    context: context,
                                    title: 'Delete Subscription',
                                    message:
                                        'Delete subscription record for ${sub.schoolName}?',
                                  );
                                  if (ok) {
                                    await controller.deleteSubscription(sub.id);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
