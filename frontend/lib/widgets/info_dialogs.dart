import 'package:flutter/material.dart';

import '../theme.dart';
import 'common.dart';

/// Shared look for the "Details & rules" and "View topics" pop-ups.
class _InfoDialog extends StatelessWidget {
  const _InfoDialog({required this.title, this.subtitle, required this.children, this.actions = const []});

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    return Dialog(
      backgroundColor: AppColors.bg,
      insetPadding: EdgeInsets.all(mobile ? 12 : 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 720, maxHeight: MediaQuery.sizeOf(context).height * 0.88),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            color: AppColors.primary,
            padding: EdgeInsets.fromLTRB(mobile ? 18 : 28, 18, 10, 16),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: displayStyle(mobile ? 18 : 21, color: Colors.white)),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: bodyStyle(13, color: AppColors.peach)),
                  ],
                ]),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
                tooltip: 'Close',
              ),
            ]),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(mobile ? 18 : 28, 20, mobile ? 18 : 28, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
            ),
          ),
          if (actions.isNotEmpty)
            Container(
              padding: EdgeInsets.fromLTRB(mobile ? 18 : 28, 12, mobile ? 18 : 28, 16),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
              child: Wrap(alignment: WrapAlignment.end, spacing: 10, runSpacing: 10, children: actions),
            ),
        ]),
      ),
    );
  }
}

Widget _heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(text.toUpperCase(),
          style: bodyStyle(12, color: AppColors.red, weight: FontWeight.w800).copyWith(letterSpacing: 2)),
    );

Widget _bullet(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, right: 10),
          child: Container(
              width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
        ),
        Expanded(child: Text(text, style: bodyStyle(14.5, color: AppColors.text))),
      ]),
    );

Widget _linkButton(Json l) => OutlinedButton.icon(
      onPressed: () => openUrl((l['url'] ?? '').toString()),
      icon: Icon(iconFor(l['icon']), size: 18),
      label: Text(l['label'] ?? 'Open'),
    );

/// "Details & rules" for a competition, presentation or workshop.
Future<void> showEventDetails(BuildContext context, Json event, {VoidCallback? onRegister}) {
  final d = (event['details'] ?? <String, dynamic>{}) as Json;
  final points = (d['points'] as List? ?? []).map((e) => e.toString()).toList();
  final links = listOf(d['links']);
  final sections = listOf(d['sections']);
  final coords = listOf(event['coordinators']);
  return showDialog(
    context: context,
    barrierColor: fade(Colors.black, 0.6),
    builder: (ctx) => _InfoDialog(
      title: event['title'] ?? '',
      subtitle: (event['partner'] ?? '').toString(),
      children: [
        if ((d['dates'] ?? '').toString().isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: fade(AppColors.peach, 0.35), borderRadius: BorderRadius.circular(10)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.event_outlined, size: 18, color: AppColors.red),
              const SizedBox(width: 8),
              Expanded(
                child: Text(d['dates'], style: bodyStyle(14, color: AppColors.primary, weight: FontWeight.w600)),
              ),
            ]),
          ),
        if ((d['challenge'] ?? '').toString().isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(d['challenge'], style: bodyStyle(16, color: AppColors.primary, weight: FontWeight.w700)),
        ],
        if ((d['problem'] ?? '').toString().isNotEmpty) ...[
          _heading(event['category'] == 'Workshop' ? 'About the workshop' : 'Problem statement'),
          Text(d['problem'], style: bodyStyle(15, color: AppColors.text)),
        ],
        if (points.isNotEmpty) ...[
          _heading('Key rules & format'),
          for (final p in points) _bullet(p),
        ],
        for (final sec in sections) ...[
          _heading(sec['title'] ?? ''),
          if ((sec['text'] ?? '').toString().isNotEmpty) Text(sec['text'], style: bodyStyle(14.5, color: AppColors.text)),
          for (final item in (sec['items'] as List? ?? [])) _bullet(item.toString()),
          if ((sec['note'] ?? '').toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(sec['note'], style: bodyStyle(13, color: AppColors.muted)),
            ),
        ],
        _heading('Fee'),
        Text(event['fee'] ?? '', style: bodyStyle(15, color: AppColors.primary, weight: FontWeight.w700)),
        if (coords.isNotEmpty) ...[
          _heading('Coordinators'),
          for (final c in coords)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Wrap(spacing: 10, children: [
                Text(c['names'] ?? '', style: bodyStyle(14.5, color: AppColors.text, weight: FontWeight.w600)),
                for (final ph in (c['phones'] as List? ?? []))
                  InkWell(
                    onTap: () => openUrl('tel:$ph'),
                    child: Text('$ph', style: bodyStyle(14.5, color: AppColors.primary, weight: FontWeight.w600)),
                  ),
              ]),
            ),
        ],
        if (links.isNotEmpty) ...[
          _heading('Documents'),
          Wrap(spacing: 10, runSpacing: 10, children: [for (final l in links) _linkButton(l)]),
        ],
      ],
      actions: [
        if (onRegister != null)
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              onRegister();
            },
            child: const Text('Register'),
          ),
      ],
    ),
  );
}

/// "View topics" for a presentation track: either a linked document or a topic list.
Future<void> showTrackTopics(BuildContext context, Json track) {
  final t = (track['topics'] ?? <String, dynamic>{}) as Json;
  final link = (t['link'] ?? '').toString();
  final groups = listOf(t['groups']);
  return showDialog(
    context: context,
    barrierColor: fade(Colors.black, 0.6),
    builder: (ctx) => _InfoDialog(
      title: track['title'] ?? '',
      subtitle: 'Suggested topics for project, poster and paper presentations',
      children: [
        Text(track['text'] ?? '', style: bodyStyle(14.5)),
        if ((t['note'] ?? '').toString().isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(t['note'], style: bodyStyle(14.5, color: AppColors.primary, weight: FontWeight.w500)),
        ],
        if (link.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text('The topics for this track are listed in a separate document.', style: bodyStyle(15, color: AppColors.text)),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => openUrl(link),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open topic list'),
          ),
        ],
        for (final g in groups) ...[
          if ((g['title'] ?? '').toString().isNotEmpty) _heading(g['title']),
          for (final item in (g['items'] as List? ?? [])) _bullet(item.toString()),
        ],
        if ((t['footnote'] ?? '').toString().isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: fade(AppColors.peach, 0.35), borderRadius: BorderRadius.circular(10)),
            child: Text(t['footnote'], style: bodyStyle(13.5, color: AppColors.primary)),
          ),
        ],
      ],
    ),
  );
}

/// Round speaker picture with the brochure-colour ring. Uses the photo from
/// content.json ("assets/images/speakers/…" or a web address) when given,
/// otherwise the speaker's initials.
class SpeakerAvatar extends StatelessWidget {
  const SpeakerAvatar({super.key, required this.speaker, this.size = 104});
  final Json speaker;
  final double size;

  static String initials(String name) {
    final words = name
        .split(' ')
        .where((w) => w.isNotEmpty && !RegExp(r'^(mr|ms|mrs|dr|prof)\.?$', caseSensitive: false).hasMatch(w))
        .take(2);
    final s = words.map((w) => w[0].toUpperCase()).join();
    return s.isEmpty ? '?' : s;
  }

  @override
  Widget build(BuildContext context) {
    final photo = (speaker['photo'] ?? '').toString();
    final placeholder = speaker['placeholder'] == true;
    final ImageProvider? image =
        photo.isEmpty ? null : (photo.startsWith('http') ? NetworkImage(photo) : AssetImage(photo) as ImageProvider);
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(colors: [AppColors.yellow, AppColors.sky, AppColors.stripeRed, AppColors.yellow]),
      ),
      child: CircleAvatar(
        backgroundColor: placeholder ? AppColors.surface : AppColors.primary,
        backgroundImage: image,
        child: image != null
            ? null
            : placeholder
                ? Icon(Icons.campaign_outlined, color: AppColors.primary, size: size * 0.38)
                : Text(initials(speaker['name'] ?? ''), style: displayStyle(size * 0.25, color: Colors.white)),
      ),
    );
  }
}

/// Pop-up with the speaker's full profile.
Future<void> showSpeakerProfile(BuildContext context, Json s) {
  final highlights = (s['highlights'] as List? ?? []).map((e) => e.toString()).toList();
  final link = (s['link'] ?? '').toString();
  return showDialog(
    context: context,
    barrierColor: fade(Colors.black, 0.6),
    builder: (ctx) => _InfoDialog(
      title: s['name'] ?? '',
      subtitle: [s['role'], s['org']].where((e) => (e ?? '').toString().isNotEmpty).join(' · '),
      children: [
        Center(child: SpeakerAvatar(speaker: s, size: 140)),
        if ((s['bio'] ?? '').toString().isNotEmpty) ...[
          _heading('About'),
          Text(s['bio'], style: bodyStyle(15, color: AppColors.text)),
        ],
        if (highlights.isNotEmpty) ...[
          _heading('Experience & highlights'),
          for (final h in highlights) _bullet(h),
        ],
      ],
      actions: [
        if (link.isNotEmpty)
          OutlinedButton.icon(
            onPressed: () => openUrl(link),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('LinkedIn profile'),
          ),
        FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
      ],
    ),
  );
}
