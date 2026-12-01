import 'package:flutter/material.dart';

import '../core/l10n/l10n.dart';
import '../core/telemetry/telemetry.dart';
import '../shared/widgets/settings_group.dart';

/// The profile switch for sharing usage and crash reports.
///
/// Device-level, not an account preference: it lives in the telemetry store,
/// so there is no server call here. Styled as the mature-themes row beside it.
class SharingSwitchRow extends StatefulWidget {
  const SharingSwitchRow({super.key, Telemetry? telemetry})
    : _telemetry = telemetry;

  final Telemetry? _telemetry;

  @override
  State<SharingSwitchRow> createState() => _SharingSwitchRowState();
}

class _SharingSwitchRowState extends State<SharingSwitchRow> {
  bool _updating = false;

  Telemetry get _t => widget._telemetry ?? Telemetry.instance;

  Future<void> _toggle(bool value) async {
    setState(() => _updating = true);
    await _t.setEnabled(value);
    if (!mounted) return;
    setState(() => _updating = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSwitchRow(
      icon: Icons.insights_outlined,
      title: l10n.settingsShareUsageTitle,
      subtitle: l10n.settingsShareUsageSubtitle,
      value: _t.enabled,
      onChanged: _updating ? null : _toggle,
      busy: _updating,
    );
  }
}
