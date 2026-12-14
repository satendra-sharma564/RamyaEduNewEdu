import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/schools/schools_controller.dart';
import '../../../models/schools/school_model.dart';

class SchoolDetailsDialog extends StatelessWidget {
  final SchoolModel school;

  const SchoolDetailsDialog({
    super.key,
    required this.school,
  });

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  bool _hasValue(String value) => value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final isActive = school.status.toLowerCase() == 'active';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 700,
          maxHeight: 760,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _buildHeader(isActive),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSection(
                        title: 'School Information',
                        icon: Icons.school_outlined,
                        children: [
                          _buildDetail('School Name', school.schoolName,
                              Icons.apartment_outlined),
                          _buildDetail('School Code', school.schoolCode,
                              Icons.qr_code_rounded),
                          _buildDetail('Email Address', school.email,
                              Icons.email_outlined),
                          _buildDetail('Phone Number', school.phone,
                              Icons.phone_outlined),
                          _buildDetail('Address', school.address,
                              Icons.location_on_outlined),
                          if (_hasValue(school.city))
                            _buildDetail('City', school.city,
                                Icons.location_city_outlined),
                          if (_hasValue(school.state))
                            _buildDetail(
                                'State', school.state, Icons.map_outlined),
                          if (_hasValue(school.website))
                            _buildDetail('Website', school.website,
                                Icons.language_outlined),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildSection(
                        title: 'Principal Information',
                        icon: Icons.person_outline_rounded,
                        children: [
                          _buildDetail(
                            'Principal Name',
                            school.principalName,
                            Icons.person_outline,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildSection(
                        title: 'School Admin Account',
                        icon: Icons.admin_panel_settings_outlined,
                        children: [
                          _buildDetail('Admin Name', school.adminName,
                              Icons.person_outline),
                          _buildDetail('Admin Email', school.adminEmail,
                              Icons.email_outlined),
                          _buildDetail('Admin Phone', school.adminPhone,
                              Icons.phone_outlined),
                          _buildDetail(
                              'Admin UID', school.adminUid, Icons.fingerprint),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildSection(
                        title: 'Registration Information',
                        icon: Icons.event_outlined,
                        children: [
                          _buildDetail(
                            'Registration Date',
                            _formatDate(school.createdAt),
                            Icons.calendar_today_outlined,
                          ),
                          _buildDetail(
                            'Account Status',
                            school.status.toUpperCase(),
                            Icons.verified_user_outlined,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (Get.isRegistered<SchoolsController>()) ...[
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isActive ? Colors.orange : Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          final ok = await Get.find<SchoolsController>()
                              .toggleSchoolStatus(school);
                          if (ok && context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        icon: Icon(
                          isActive
                              ? Icons.pause_circle_outline
                              : Icons.check_circle_outline,
                          size: 18,
                        ),
                        label: Text(
                          isActive ? 'Suspend School' : 'Activate School',
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      label: const Text('Close'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isActive) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF172554),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'School Details',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  school.schoolName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Code: ${school.schoolCode}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color:
                  isActive ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              school.status.toUpperCase(),
              style: TextStyle(
                color: isActive
                    ? const Color(0xFF166534)
                    : const Color(0xFF991B1B),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 19, color: Colors.indigo),
            const SizedBox(width: 9),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey.withOpacity(0.18),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildDetail(
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.grey.shade600,
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 135,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SelectableText(
              value.trim().isEmpty ? '—' : value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
