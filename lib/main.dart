import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

// ======================= EDIT YOUR DETAILS HERE =======================
const name = 'Patrick Mtomwa';
const firstName = 'Patrick Mtomwa';
const email = 'Patrick.Mtomwa.dev@gmail.com';
const githubUrl = 'https://github.com/patrickmtomwa-dev';
const linkedinUrl = 'https://www.linkedin.com/in/patrick-mtomwa'; // empty = hidden
const openToWork = true;

// Profile photo: a file in assets/ (declared in pubspec.yaml), a full https:// URL,
// or empty for initials. If the file can't be loaded, initials are shown instead.
// File names are case-sensitive once hosted.
const profileImageUrl = 'assets/projects/profileImage.png';

// CV: put your PDF in  web/cv/  and set the file name here (empty = button hidden).
const cvFile = 'cv/Patrick_Mtomwa_curriculum vitae.pdf';

// Contact form (formspree.io). Empty = falls back to the visitor's email app.
const formspreeEndpoint = 'https://formspree.io/f/xyejprzp';

const headline = "Hey, I'm $firstName.\nI build reliable software.";
const subline = 'Full-stack developer focused on backend systems,\n'
    'clean interfaces, and scalable applications.';
const aboutText = 'I am a full-stack developer who enjoys turning complex systems into '
    'simple, dependable products. I work across Flutter, TypeScript and Node.js, '
    'and care about clean code, performance and a great user experience.';

// image: screenshots in assets/projects/ (or a full https:// URL).
// url = code repository, demo = live link (optional).
const projects = [
  Project(
    title: 'API Rate Limiter',
    stack: 'Node.js · Redis · TypeScript',
    icon: Icons.api,
    code: 'api.limit(100)',
    description: 'A configurable rate-limiting service that protects APIs from abuse.',
    url: githubUrl,
    image: 'assets/projects/rate-limiter.png',
  ),
  Project(
    title: 'Analytics Dashboard',
    stack: 'Flutter · PostgreSQL · API',
    icon: Icons.bar_chart,
    code: 'SELECT * FROM stats',
    description: 'A responsive dashboard that turns raw data into clear charts.',
    url: githubUrl,
    image: 'assets/projects/analytics-dashboard.png',
  ),
  Project(
    title: 'Deployment Toolkit',
    stack: 'Docker · Cloud · CI/CD',
    icon: Icons.cloud_upload,
    code: r'$ deploy --prod',
    description: 'Scripts and pipelines that ship code to production safely.',
    url: githubUrl,
    image: 'assets/projects/deployment-toolkit.png',
  ),
];

const techStack = [
  Tech('Flutter', Color(0xFF02569B), 'F', Colors.white),
  Tech('JavaScript', Color(0xFFF7DF1E), 'JS', Colors.black),
  Tech('TypeScript', Color(0xFF3178C6), 'TS', Colors.white),
  Tech('Node.js', Color(0xFF5FA04E), 'N', Colors.white),
  Tech('Git', Color(0xFFF05032), 'G', Colors.white),
];

const experience = [
  Job('Software Development', 'Freelance / Self-taught', '2023 – Present'),
  Job('Backend Engineering', 'Personal & client projects', '2025 – Present'),
  Job('Open Source Projects', 'GitHub', '2025 – Present'),
];
// =====================================================================

const bg = Color(0xFFF7F6F2);
const ink = Color(0xFF1A1A1A);
const muted = Color(0xFF6B6B66);
const line = Color(0xFFE6E3DC);
const chipBg = Color(0xFFF0EEE8);
const imageBg = Color(0xFFE9E5DD);
const cardBg = Color(0xFFFBFBF9);
const green = Color(0xFF3FA66B);
const red = Color(0xFFC0392B);

class Project {
  final String title, stack, code, description, url;
  final String? image, demo;
  final IconData icon;
  const Project({
    required this.title,
    required this.stack,
    required this.icon,
    required this.code,
    required this.description,
    required this.url,
    this.image,
    this.demo,
  });
}

class Tech {
  final String label, glyph;
  final Color color, glyphColor;
  const Tech(this.label, this.color, this.glyph, this.glyphColor);
}

class Job {
  final String role, place, period;
  const Job(this.role, this.place, this.period);
}

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: '$name | Software Developer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: bg,
          colorScheme: ColorScheme.fromSeed(seedColor: ink, surface: bg),
          textTheme: GoogleFonts.interTextTheme().apply(bodyColor: ink, displayColor: ink),
        ),
        home: const Portfolio(),
      );
}

Future<void> open(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the link.')));
  }
}

Future<void> openCv(BuildContext context) async {
  // encodeFull makes file names with spaces safe in the URL.
  final ok = await launchUrl(Uri.base.resolve(Uri.encodeFull(cvFile)), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CV not available yet.')));
  }
}

Future<void> copyEmail(BuildContext context) async {
  await Clipboard.setData(const ClipboardData(text: email));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email copied to clipboard'), duration: Duration(seconds: 2)),
    );
  }
}

class Portfolio extends StatefulWidget {
  const Portfolio({super.key});
  @override
  State<Portfolio> createState() => _PortfolioState();
}

class _PortfolioState extends State<Portfolio> {
  final _scroll = ScrollController();
  final _keys = {for (final k in ['Projects', 'About', 'Contact']) k: GlobalKey()};
  static const _nav = ['Home', 'Projects', 'About', 'Contact'];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(String k) {
    const d = Duration(milliseconds: 550);
    if (k == 'Home') {
      _scroll.animateTo(0, duration: d, curve: Curves.easeInOutCubic);
      return;
    }
    final c = _keys[k]!.currentContext;
    if (c != null) Scrollable.ensureVisible(c, duration: d, curve: Curves.easeInOutCubic, alignment: 0.04);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 820;
    final pad = EdgeInsets.symmetric(horizontal: wide ? 24 : 20);
    return Scaffold(
      body: Column(children: [
        _header(wide, pad),
        Expanded(
          child: SelectionArea(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: Padding(
                    padding: pad,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SizedBox(height: wide ? 56 : 36),
                      _Reveal(child: _hero(wide)),
                      const SizedBox(height: 52),
                      _techStack(),
                      const SizedBox(height: 64),
                      _projects(wide),
                      const SizedBox(height: 64),
                      _aboutExperience(wide),
                      const SizedBox(height: 64),
                      _contact(wide),
                      const SizedBox(height: 56),
                      _footer(),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  // ---------- Sticky header ----------
  Widget _header(bool wide, EdgeInsets pad) {
    final title = Text(name.toUpperCase(),
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 0.3));
    return Container(
      decoration: const BoxDecoration(color: bg, border: Border(bottom: BorderSide(color: line))),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Padding(
            padding: pad.copyWith(top: 6, bottom: 6),
            child: Row(children: [
              if (wide) title else Expanded(child: title),
              if (wide) const Spacer(),
              if (wide)
                for (final k in _nav)
                  TextButton(
                    onPressed: () => _go(k),
                    style: TextButton.styleFrom(foregroundColor: ink),
                    child: Text(k, style: const TextStyle(fontSize: 13)),
                  ),
              if (wide) const Spacer(),
              TextButton.icon(
                onPressed: () => open(context, githubUrl),
                style: TextButton.styleFrom(foregroundColor: ink),
                icon: const Icon(Icons.code, size: 16),
                label: const Text('GitHub', style: TextStyle(fontSize: 13)),
              ),
              if (!wide)
                PopupMenuButton<String>(
                  tooltip: 'Menu',
                  icon: const Icon(Icons.menu),
                  color: Colors.white,
                  onSelected: _go,
                  itemBuilder: (_) => [for (final k in _nav) PopupMenuItem(value: k, child: Text(k))],
                ),
            ]),
          ),
        ),
      ),
    );
  }

  // ---------- Hero ----------
  Widget _hero(bool wide) {
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(headline,
          style: TextStyle(fontSize: wide ? 46 : 32, fontWeight: FontWeight.w700, height: 1.12, letterSpacing: -1.2)),
      const SizedBox(height: 18),
      const Text(subline, style: TextStyle(color: muted, fontSize: 15.5, height: 1.55)),
      const SizedBox(height: 26),
      Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
        FilledButton(
          onPressed: () => _go('Projects'),
          style: FilledButton.styleFrom(
              backgroundColor: ink,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
          child: const Text('View Projects'),
        ),
        OutlinedButton(
          onPressed: () => _go('Contact'),
          style: OutlinedButton.styleFrom(
              foregroundColor: ink,
              backgroundColor: Colors.white,
              side: const BorderSide(color: line),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
          child: const Text('Get in Touch'),
        ),
        if (cvFile.isNotEmpty)
          TextButton.icon(
            onPressed: () => openCv(context),
            style: TextButton.styleFrom(foregroundColor: ink, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18)),
            icon: const Icon(Icons.download, size: 16),
            label: const Text('Download CV'),
          ),
      ]),
    ]);

    final side = Column(children: [
      _avatar(wide ? 132 : 104),
      if (openToWork) ...[
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
              color: Colors.white, border: Border.all(color: line), borderRadius: BorderRadius.circular(20)),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.circle, size: 9, color: green),
            SizedBox(width: 6),
            Text('Open to opportunities', style: TextStyle(fontSize: 11, color: muted)),
          ]),
        ),
      ],
    ]);

    return wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [Expanded(child: text), const SizedBox(width: 32), side])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [side, const SizedBox(height: 28), text]);
  }

  // Works with an asset path or a web URL; falls back to initials if it can't load.
  Widget _avatar(double size) {
    final parts = name.split(' ').where((e) => e.isNotEmpty).toList();
    final letters = parts.length > 1 ? '${parts.first[0]}${parts.last[0]}' : parts.first[0];
    final initials = Center(
      child: Text(letters, style: TextStyle(fontSize: size / 3, fontWeight: FontWeight.w600, color: muted)),
    );
    Widget err(BuildContext _, Object __, StackTrace? ___) => initials;

    Widget photo() {
      if (profileImageUrl.isEmpty) return initials;
      return profileImageUrl.startsWith('http')
          ? Image.network(profileImageUrl, fit: BoxFit.cover, width: size, height: size, errorBuilder: err)
          : Image.asset(profileImageUrl, fit: BoxFit.cover, width: size, height: size, errorBuilder: err);
    }

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: imageBg,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: photo(),
    );
  }

  Widget _heading(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      );

  // ---------- Tech stack ----------
  Widget _techStack() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _heading('Tech stack'),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final t in techStack)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                  color: chipBg, border: Border.all(color: line), borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.color, borderRadius: BorderRadius.circular(4)),
                  child: Text(t.glyph,
                      style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: t.glyphColor)),
                ),
                const SizedBox(width: 8),
                Text(t.label, style: const TextStyle(fontSize: 12.5)),
              ]),
            ),
        ]),
      ]);

  // ---------- Projects ----------
  Widget _projects(bool wide) {
    final cards = [for (final p in projects) _ProjectCard(p)];
    return Column(key: _keys['Projects'], crossAxisAlignment: CrossAxisAlignment.start, children: [
      _heading('Featured projects'),
      wide
          ? IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var i = 0; i < cards.length; i++) ...[
                  Expanded(child: cards[i]),
                  if (i < cards.length - 1) const SizedBox(width: 16),
                ]
              ]),
            )
          : Column(children: [for (final c in cards) Padding(padding: const EdgeInsets.only(bottom: 16), child: c)]),
    ]);
  }

  // ---------- About + Experience ----------
  Widget _aboutExperience(bool wide) {
    final about = Column(key: _keys['About'], crossAxisAlignment: CrossAxisAlignment.start, children: [
      _heading('About'),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Expanded(child: Text(aboutText, style: TextStyle(fontSize: 13.5, height: 1.7, color: muted))),
        const SizedBox(width: 14),
        _avatar(46),
      ]),
    ]);

    final exp = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _heading('Experience'),
      for (var i = 0; i < experience.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 22,
              child: Column(children: [
                Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: const BoxDecoration(color: Color(0xFF8A8A85), shape: BoxShape.circle)),
                if (i < experience.length - 1) Expanded(child: Container(width: 1, color: const Color(0xFFCFCBC2))),
              ]),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(experience[i].role, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(experience[i].place, style: const TextStyle(fontSize: 12, color: muted)),
                  const SizedBox(height: 2),
                  Text(experience[i].period, style: const TextStyle(fontSize: 11, color: muted)),
                ]),
              ),
            ),
          ]),
        ),
    ]);

    return wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: about),
            const SizedBox(width: 56),
            Expanded(child: exp),
          ])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [about, const SizedBox(height: 40), exp]);
  }

  // ---------- Contact ----------
  Widget _contact(bool wide) {
    Widget linkRow(IconData i, String label, VoidCallback onTap) => InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(i, size: 16),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontSize: 13)),
            ]),
          ),
        );

    final info = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _heading('Contact'),
      const Text("Let's build\nsomething useful.",
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.6)),
      const SizedBox(height: 14),
      const Text('Have a project or a role in mind? Send a message and I will get back to you soon.',
          style: TextStyle(fontSize: 13.5, height: 1.65, color: muted)),
      const SizedBox(height: 18),
      Row(children: [
        Flexible(child: Text(email, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5))),
        IconButton(
          tooltip: 'Copy email',
          visualDensity: VisualDensity.compact,
          onPressed: () => copyEmail(context),
          icon: const Icon(Icons.copy, size: 14, color: muted),
        ),
      ]),
      const SizedBox(height: 6),
      linkRow(Icons.code, 'GitHub', () => open(context, githubUrl)),
      if (linkedinUrl.isNotEmpty) linkRow(Icons.link, 'LinkedIn', () => open(context, linkedinUrl)),
      if (cvFile.isNotEmpty) linkRow(Icons.download, 'Download CV', () => openCv(context)),
    ]);

    final section = wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: info),
            const SizedBox(width: 56),
            const Expanded(child: ContactForm()),
          ])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [info, const SizedBox(height: 32), const ContactForm()]);

    return Container(key: _keys['Contact'], child: section);
  }

  Widget _footer() => Column(children: [
        const Divider(color: line, height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Flexible(
              child: Text('© ${DateTime.now().year} $name',
                  overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: muted)),
            ),
            const Text('Built with Flutter', style: TextStyle(fontSize: 11.5, color: muted)),
          ]),
        ),
      ]);
}

// ---------------------------------------------------------------------
// Contact form (Formspree, with email-app fallback)
// ---------------------------------------------------------------------
enum _Status { idle, sending, sent, error }

class ContactForm extends StatefulWidget {
  const ContactForm({super.key});
  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();
  _Status _status = _Status.idle;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label) {
    OutlineInputBorder b(Color c) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: c));
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 13, color: muted),
      floatingLabelStyle: const TextStyle(fontSize: 13, color: ink),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: b(line),
      focusedBorder: b(ink),
      errorBorder: b(red),
      focusedErrorBorder: b(red),
    );
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;

    // No form service configured: open the visitor's email app instead.
    if (formspreeEndpoint.isEmpty) {
      final subject = Uri.encodeComponent('Message from ${_name.text.trim()}');
      final body = Uri.encodeComponent('${_message.text.trim()}\n\n— ${_name.text.trim()} (${_email.text.trim()})');
      await open(context, 'mailto:$email?subject=$subject&body=$body');
      return;
    }

    setState(() => _status = _Status.sending);
    try {
      final r = await http.post(
        Uri.parse(formspreeEndpoint),
        headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': _name.text.trim(),
          'email': _email.text.trim(),
          'message': _message.text.trim(),
        }),
      );
      if (!mounted) return;
      if (r.statusCode >= 200 && r.statusCode < 300) {
        _name.clear();
        _email.clear();
        _message.clear();
        setState(() => _status = _Status.sent);
      } else {
        setState(() => _status = _Status.error);
      }
    } catch (_) {
      if (mounted) setState(() => _status = _Status.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_status == _Status.sent) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: cardBg, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.check_circle, color: green, size: 28),
          const SizedBox(height: 12),
          const Text('Message sent', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          const Text('Thanks for reaching out. I will reply as soon as I can.',
              style: TextStyle(fontSize: 13, color: muted, height: 1.5)),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => setState(() => _status = _Status.idle),
            style: TextButton.styleFrom(foregroundColor: ink, padding: EdgeInsets.zero),
            child: const Text('Send another message'),
          ),
        ]),
      );
    }

    final sending = _status == _Status.sending;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: cardBg, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
      child: Form(
        key: _form,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextFormField(
            controller: _name,
            enabled: !sending,
            textInputAction: TextInputAction.next,
            decoration: _dec('Your name'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _email,
            enabled: !sending,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: _dec('Your email'),
            validator: (v) {
              final t = v?.trim() ?? '';
              return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t) ? null : 'Please enter a valid email';
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _message,
            enabled: !sending,
            minLines: 5,
            maxLines: 8,
            decoration: _dec('Message'),
            validator: (v) => (v == null || v.trim().length < 10) ? 'Please write at least 10 characters' : null,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: sending ? null : _send,
              style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              icon: sending
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send, size: 16),
              label: Text(sending ? 'Sending…' : 'Send message'),
            ),
          ),
          if (_status == _Status.error) ...[
            const SizedBox(height: 12),
            Text('Something went wrong. Please try again, or email me at $email.',
                style: const TextStyle(fontSize: 12.5, color: red, height: 1.4)),
          ],
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// One calm entrance animation for the hero (skipped for reduced motion).
// ---------------------------------------------------------------------
class _Reveal extends StatelessWidget {
  final Widget child;
  const _Reveal({required this.child});
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: c)),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------
// Project card: screenshot (falls back to illustration), hover lift, links.
// ---------------------------------------------------------------------
class _ProjectCard extends StatefulWidget {
  final Project p;
  const _ProjectCard(this.p);
  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _hover = false;

  Widget _illustration(Project p) => Container(
        color: imageBg,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Colors.white, border: Border.all(color: line), borderRadius: BorderRadius.circular(8)),
            child: Icon(p.icon, size: 22),
          ),
          const SizedBox(height: 10),
          Container(
            width: 156,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(6)),
            child: Text(p.code,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.jetBrainsMono(fontSize: 10, color: const Color(0xFF9CDCFE))),
          ),
        ]),
      );

  Widget _media(Project p) {
    final fallback = _illustration(p);
    final img = p.image;
    if (img == null || img.isEmpty) return fallback;
    Widget err(BuildContext _, Object __, StackTrace? ___) => fallback;
    return img.startsWith('http')
        ? Image.network(img, fit: BoxFit.cover, width: double.infinity, height: 168, errorBuilder: err)
        : Image.asset(img, fit: BoxFit.cover, width: double.infinity, height: 168, errorBuilder: err);
  }

  Widget _link(String label, IconData icon, String url) => InkWell(
        onTap: () => open(context, url),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 13),
            const SizedBox(width: 5),
            Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
            const SizedBox(width: 3),
            const Icon(Icons.north_east, size: 11),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => open(context, p.demo ?? p.url),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: cardBg,
            border: Border.all(color: _hover ? const Color(0xFFBDB8AD) : line),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Color(_hover ? 0x1A000000 : 0x08000000),
                  blurRadius: _hover ? 22 : 8,
                  offset: Offset(0, _hover ? 10 : 2)),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(height: 168, width: double.infinity, child: _media(p)),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(p.description, style: const TextStyle(fontSize: 12, height: 1.5, color: muted)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                      color: chipBg, border: Border.all(color: line), borderRadius: BorderRadius.circular(5)),
                  child: Text(p.stack, style: const TextStyle(fontSize: 11, color: muted)),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 16, children: [
                  _link('Code', Icons.code, p.url),
                  if (p.demo != null) _link('Live demo', Icons.open_in_new, p.demo!),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}