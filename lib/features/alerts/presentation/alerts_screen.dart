import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/alerts.dart';
import '../../../shared/stores/alerts_store.dart';
import '../domain/alert_copy.dart';
import 'alerts_controller.dart';
import 'create_alert_sheet.dart';

/// M8 (tab 3). Active · History. Alerts are saved on the phone for now, so
/// there is no loading or error state; the other states are empty and data.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => AlertsController(ctx.read<AlertsStore>()),
        child: const _AlertsView(),
      );
}

class _AlertsView extends StatelessWidget {
  const _AlertsView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AlertsController>();
    final store = context.watch<AlertsStore>();
    final active = c.tab == AlertsTab.active;
    return XScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(XSpace.screenPad, 12, XSpace.screenPad, XSpace.s32),
        children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Alerts', style: XText.h1),
                Text('${store.activeCount} of ${AlertsStore.maxActive} alerts set', style: XText.label),
              ]),
            ),
            XIconButton(
              icon: LucideIcons.plus,
              semanticLabel: 'Create alert',
              onPressed: () => showCreateAlertSheet(context),
            ),
          ]),
          const SizedBox(height: XSpace.s16),
          XSegmented<AlertsTab>(
            options: const {AlertsTab.active: 'Active', AlertsTab.history: 'History'},
            selected: c.tab,
            onChanged: c.setTab,
          ),
          const SizedBox(height: XSpace.s12),
          if (active) ..._activeTab(context, store) else ..._historyTab(context, store),
        ],
      ),
    );
  }

  List<Widget> _activeTab(BuildContext context, AlertsStore store) {
    final list = store.active;
    return [
      if (!store.delayNoteSeen) const _DelayNoteCard(),
      if (list.isEmpty)
        _Empty(
          message: 'No alerts yet. Get a nudge when a stock reaches a price you pick.',
          actionLabel: 'Create alert',
          onAction: () => showCreateAlertSheet(context),
        )
      else
        for (final a in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ActiveRow(alert: a),
          ),
    ];
  }

  List<Widget> _historyTab(BuildContext context, AlertsStore store) {
    final list = store.history;
    if (list.isEmpty) {
      return const [_Empty(message: 'Nothing has fired yet. When an alert triggers, it shows up here.')];
    }
    return [
      for (final a in list)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _HistoryRow(alert: a),
        ),
    ];
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message, this.actionLabel, this.onAction});
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: XSpace.s32),
        child: Column(children: [
          const Icon(LucideIcons.bellOff, size: 28, color: XColors.textMuted),
          const SizedBox(height: XSpace.s12),
          Text(message, textAlign: TextAlign.center, style: XText.body),
          if (actionLabel != null) ...[
            const SizedBox(height: XSpace.s20),
            XButton(label: actionLabel!, onPressed: onAction, kind: XButtonKind.secondary, expand: false),
          ],
        ]),
      );
}

class _DelayNoteCard extends StatelessWidget {
  const _DelayNoteCard();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: XSpace.s12),
        child: XCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(LucideIcons.clock, size: 18, color: XColors.info),
              SizedBox(width: 10),
              Expanded(child: Text(delayNote, style: XText.body)),
            ]),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              GestureDetector(
                onTap: context.read<AlertsStore>().dismissDelayNote,
                behavior: HitTestBehavior.opaque,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: XSpace.minTouch, minWidth: XSpace.minTouch),
                  child: Center(child: Text('Got it', style: XText.label.copyWith(color: XColors.info))),
                ),
              ),
            ]),
          ]),
        ),
      );
}

class _ActiveRow extends StatelessWidget {
  const _ActiveRow({required this.alert});
  final PriceAlert alert;

  @override
  Widget build(BuildContext context) {
    final on = alert.active;
    return ClipRRect(
      borderRadius: XRadius.cardR,
      child: Dismissible(
        key: ValueKey('alert-${alert.id}'),
        direction: DismissDirection.endToStart,
        background: Container(
          color: XColors.badBg,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: XSpace.s20),
          child: const Icon(LucideIcons.trash2, color: XColors.bad, semanticLabel: 'Delete'),
        ),
        onDismissed: (_) {
          final store = context.read<AlertsStore>();
          final gone = store.remove(alert.id);
          HapticFeedback.selectionClick();
          XSnack.show(
            context,
            'Deleted alert for ${alert.symbol}',
            onUndo: gone == null ? null : () => store.restore(gone),
          );
        },
        child: Container(
          color: XColors.surface,
          padding: const EdgeInsets.only(left: XSpace.s16, right: XSpace.s8, top: 6, bottom: 6),
          child: InkWell(
            onTap: () => context.push(Routes.company(alert.symbol)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 72),
              child: Row(children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(alert.symbol,
                          style: XText.bodyL.copyWith(fontWeight: FontWeight.w600, color: on ? XColors.text : XColors.textMuted)),
                      const SizedBox(height: 2),
                      Text(alertCondition(alert),
                          style: XText.body.copyWith(color: on ? XColors.textSecondary : XColors.textFaint)),
                      const SizedBox(height: 2),
                      Text('Created ${formatDateIst(alert.createdAt)}', style: XText.caption),
                    ]),
                  ),
                ),
                Semantics(
                  label: '${alert.symbol} alert ${on ? 'on' : 'off'}',
                  child: Switch(
                    value: on,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      context.read<AlertsStore>().setActive(alert.id, v);
                    },
                    activeThumbColor: XColors.text,
                    activeTrackColor: XColors.accentBlue,
                    inactiveThumbColor: XColors.textMuted,
                    inactiveTrackColor: XColors.surface3,
                    trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.alert});
  final PriceAlert alert;

  @override
  Widget build(BuildContext context) {
    final at = alert.firedAt!;
    return XCard(
      onTap: () => context.push(Routes.company(alert.symbol)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 32, height: 32,
          decoration: const BoxDecoration(color: XColors.watchBg, shape: BoxShape.circle),
          child: const Icon(LucideIcons.bellRing, size: 16, color: XColors.watch),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(alertFired(alert), style: XText.body.copyWith(color: XColors.text)),
            if (alert.firedNote != null && alert.firedNote!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(alert.firedNote!, style: XText.label),
              ),
            const SizedBox(height: 2),
            Text('${timeAgo(at)} · ${formatDateIst(at)}, ${formatTimeIst(at)}', style: XText.caption),
          ]),
        ),
      ]),
    );
  }
}
