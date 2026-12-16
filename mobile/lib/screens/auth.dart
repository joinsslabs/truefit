// Welcome, Google (Gmail) Sign-In, Email/Password Sign In, Sign Up, and Forgot Password powered by Firebase Auth.
import 'package:material_ui/material_ui.dart';

import '../auth_service.dart';
import '../models.dart';
import '../state.dart';
import '../ui.dart';

enum AuthView { welcome, login, signup, forgot }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthView view = AuthView.welcome;
  final name = TextEditingController(), email = TextEditingController(), password = TextEditingController();
  bool accepted = true, show = false, busy = false;
  String? errorMsg;

  void go(AuthView v) => setState(() {
        view = v;
        errorMsg = null;
      });

  @override
  void dispose() {
    darkStatusBar.value = false;
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> _googleAuth(AppState s) async {
    if (busy) return;
    setState(() {
      busy = true;
      errorMsg = null;
    });
    try {
      final account = await AuthService.signInWithGoogle();
      if (!mounted) return;
      s.signIn(account);
      s.notify('Welcome, ${account.name}.');
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() => errorMsg = e.message);
      s.notify(e.message);
    } catch (_) {
      if (!mounted) return;
      const msg = 'Could not sign in with Google right now. Please try again.';
      setState(() => errorMsg = msg);
      s.notify(msg);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _submit(AppState s) async {
    if (busy) return;
    final e = email.text.trim();
    final emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e);

    setState(() => errorMsg = null);

    switch (view) {
      case AuthView.login:
        if (e.isEmpty || password.text.isEmpty) {
          setState(() => errorMsg = 'Please enter your email address and password.');
          return;
        }
        if (!emailValid) {
          setState(() => errorMsg = 'Please enter a valid email address (e.g. you@gmail.com).');
          return;
        }
        setState(() => busy = true);
        try {
          final account = await AuthService.signInWithEmail(e, password.text);
          if (!mounted) return;
          s.signIn(account);
          s.notify('Welcome back, ${account.name}.');
        } on AuthFailure catch (err) {
          if (!mounted) return;
          setState(() => errorMsg = err.message);
        } finally {
          if (mounted) setState(() => busy = false);
        }

      case AuthView.signup:
        if (name.text.trim().isEmpty) {
          setState(() => errorMsg = 'Please enter your full name.');
          return;
        }
        if (!emailValid) {
          setState(() => errorMsg = 'Please enter a valid email address (e.g. you@gmail.com).');
          return;
        }
        if (password.text.length < 6) {
          setState(() => errorMsg = 'Password must be at least 6 characters.');
          return;
        }
        if (!accepted) {
          setState(() => errorMsg = 'Please accept the Terms of Service and Privacy Policy.');
          return;
        }
        setState(() => busy = true);
        try {
          final account = await AuthService.signUpWithEmail(name.text.trim(), e, password.text);
          if (!mounted) return;
          s.signIn(account);
          s.notify('Account created for ${account.name}.');
        } on AuthFailure catch (err) {
          if (!mounted) return;
          setState(() => errorMsg = err.message);
        } finally {
          if (mounted) setState(() => busy = false);
        }

      case AuthView.forgot:
        if (!emailValid) {
          setState(() => errorMsg = 'Enter a valid email address to receive a password reset link.');
          return;
        }
        setState(() => busy = true);
        try {
          await AuthService.sendPasswordReset(e);
          if (!mounted) return;
          s.notify('Password reset email sent to $e. Check your inbox.');
          go(AuthView.login);
        } on AuthFailure catch (err) {
          if (!mounted) return;
          setState(() => errorMsg = err.message);
        } finally {
          if (mounted) setState(() => busy = false);
        }

      case AuthView.welcome:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => darkStatusBar.value = view == AuthView.welcome);
    return PopScope(
      canPop: view == AuthView.welcome,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) go(view == AuthView.forgot ? AuthView.login : AuthView.welcome);
      },
      child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: view == AuthView.welcome ? _welcome(s) : _form(s)),
    );
  }

  Widget _googleButton(AppState s, {required String label, bool darkSurface = false}) => OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: Colors.white,
          foregroundColor: dark,
          side: BorderSide(color: darkSurface ? Colors.white : const Color(0x2E211D2B)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: busy ? null : () => _googleAuth(s),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (busy)
            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: dark))
          else
            const _GoogleGIcon(),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: dark)),
        ]),
      );

  Widget _welcome(AppState s) => Scaffold(
        key: const ValueKey('welcome'),
        backgroundColor: dark,
        body: Stack(fit: StackFit.expand, children: [
          Image.asset(heroImage, fit: BoxFit.cover, alignment: Alignment.topCenter),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x8814121A), Color(0x3314121A), Color(0xEE14121A), Color(0xFF14121A)],
                stops: [0, 0.3, 0.62, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Image.asset(
                    luzigeLogoGold,
                    height: 36,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Text('Luzige Fit', style: TextStyle(color: gold, fontWeight: FontWeight.w800, fontSize: 20)),
                  ),
                  const Spacer(),
                  TextButton(onPressed: () => go(AuthView.login), child: const Text('Sign In', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                ]),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: gold.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withValues(alpha: 0.45))),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.auto_awesome, color: goldLight, size: 15),
                    SizedBox(width: 6),
                    Text('AI Studio Gallery · Sketchpad · Fit Scan', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                  ]),
                ),
                const SizedBox(height: 14),
                const Text('US PROM & GALA HAUTE COUTURE', style: TextStyle(color: goldLight, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                Text('Your style.\nYour perfect fit.', style: display(38, color: Colors.white)),
                const SizedBox(height: 10),
                Text(
                  'Design your dream prom or gala gown in our AI Studio Gallery, sketch on our canvas, scan your measurements, and book with Luzige Couture.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.82), height: 1.45, fontSize: 13.5),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xCC9F1239), borderRadius: BorderRadius.circular(12)),
                    child: Text(errorMsg!, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ),
                ],
                const SizedBox(height: 18),
                _googleButton(s, label: 'Continue with Google (Gmail)', darkSurface: true),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: gold, foregroundColor: const Color(0xFF14121A)),
                  onPressed: busy ? null : () => go(AuthView.signup),
                  child: const Text('Sign Up with Email'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                  ),
                  onPressed: busy ? null : () => go(AuthView.login),
                  child: const Text('I already have an account'),
                ),
                const SizedBox(height: 4),
                Center(
                  child: TextButton(
                    onPressed: busy ? null : () => s.signIn(const UserAccount('Style Explorer', 'guest@luzigefit.com', isGuest: true)),
                    child: Text(
                      'Explore lookbook, Gallery & Sketchpad without signing in',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.78), decoration: TextDecoration.underline, decorationColor: Colors.white54, fontSize: 12.5),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      );

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    String? hint,
    bool secret = false,
    TextInputType? type,
    TextInputAction? action,
    ValueChanged<String>? onSubmitted,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: c,
          obscureText: secret && !show,
          keyboardType: type,
          textInputAction: action,
          onSubmitted: onSubmitted,
          enabled: !busy,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon),
            suffixIcon: secret
                ? IconButton(
                    tooltip: show ? 'Hide password' : 'Show password',
                    onPressed: () => setState(() => show = !show),
                    icon: Icon(show ? Icons.visibility_off : Icons.visibility),
                  )
                : null,
          ),
        ),
      );

  Widget _form(AppState s) {
    final (title, sub) = switch (view) {
      AuthView.login => ('Welcome back', 'Sign in with Google (Gmail) or your email and password.'),
      AuthView.signup => ('Create your account', 'Sign up with Google (Gmail) or your email address.'),
      _ => ('Forgot password?', 'Enter your email address and we will send you a password reset link.'),
    };
    return Scaffold(
      key: ValueKey(view),
      appBar: AppBar(leading: BackButton(onPressed: () => go(view == AuthView.forgot ? AuthView.login : AuthView.welcome))),
      body: ListView(padding: const EdgeInsets.fromLTRB(24, 0, 24, 24), children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              luzigeCrest,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: const Color(0xFF14121A), borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.auto_awesome, color: gold),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(title, style: display(28)),
        const SizedBox(height: 6),
        Text(sub, style: const TextStyle(color: muted, fontSize: 13.5)),
        if (errorMsg != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4EF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: rose.withValues(alpha: 0.35)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.error_outline, color: rose, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(errorMsg!, style: const TextStyle(color: Color(0xFF9F1239), fontSize: 13, fontWeight: FontWeight.w600))),
            ]),
          ),
        ],
        const SizedBox(height: 18),
        if (view != AuthView.forgot) ...[
          _googleButton(s, label: view == AuthView.login ? 'Sign in with Google (Gmail)' : 'Sign up with Google (Gmail)'),
          const SizedBox(height: 18),
          Row(children: [
            const Expanded(child: Divider(color: line)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                view == AuthView.login ? 'or sign in with email' : 'or sign up with email',
                style: const TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            const Expanded(child: Divider(color: line)),
          ]),
          const SizedBox(height: 18),
        ],
        if (view == AuthView.signup)
          _field(name, 'Full name', Icons.person_outline, hint: 'Adaeze Okafor', action: TextInputAction.next),
        _field(
          email,
          'Email address (Gmail or any email)',
          Icons.mail_outline,
          hint: 'you@gmail.com',
          type: TextInputType.emailAddress,
          action: view == AuthView.forgot ? TextInputAction.done : TextInputAction.next,
          onSubmitted: view == AuthView.forgot ? (_) => _submit(s) : null,
        ),
        if (view != AuthView.forgot)
          _field(
            password,
            'Password',
            Icons.lock_outline,
            secret: true,
            hint: view == AuthView.signup ? 'At least 6 characters' : null,
            action: TextInputAction.done,
            onSubmitted: (_) => _submit(s),
          ),
        if (view == AuthView.login)
          Align(alignment: Alignment.centerRight, child: TextButton(onPressed: busy ? null : () => go(AuthView.forgot), child: const Text('Forgot password?'))),
        if (view == AuthView.signup)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: accepted,
            onChanged: busy ? null : (v) => setState(() => accepted = v ?? false),
            title: const Text('I agree to the Luzige Fit Terms of Service and Privacy Policy.', style: TextStyle(fontSize: 13)),
          ),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: busy ? null : () => _submit(s),
          child: busy
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
              : Text(switch (view) { AuthView.login => 'Sign In', AuthView.signup => 'Create Account', _ => 'Send Reset Email' }),
        ),
        const SizedBox(height: 16),
        if (view != AuthView.forgot)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(view == AuthView.login ? "Don't have an account?" : 'Already have an account?', style: const TextStyle(color: muted)),
            TextButton(onPressed: busy ? null : () => go(view == AuthView.login ? AuthView.signup : AuthView.login), child: Text(view == AuthView.login ? 'Sign Up' : 'Sign In')),
          ]),
      ]),
    );
  }
}

/// Crisp vector-painted Google "G" emblem for the Google/Gmail Sign-In button.
class _GoogleGIcon extends StatelessWidget {
  const _GoogleGIcon();
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 20,
        height: 20,
        child: CustomPaint(painter: _GoogleGPainter()),
      );
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.42;
    final stroke = size.width * 0.18;
    final rect = Rect.fromCircle(center: c, radius: r);
    Paint p(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Blue right-bottom arc
    canvas.drawArc(rect, -0.18, 1.05, false, p(const Color(0xFF4285F4)));
    // Green bottom-left arc
    canvas.drawArc(rect, 0.87, 1.55, false, p(const Color(0xFF34A853)));
    // Yellow left arc
    canvas.drawArc(rect, 2.42, 1.15, false, p(const Color(0xFFFBBC05)));
    // Red top arc
    canvas.drawArc(rect, 3.57, 1.85, false, p(const Color(0xFFEA4335)));
    // Horizontal blue bar
    canvas.drawLine(
      Offset(c.dx, c.dy),
      Offset(c.dx + r + stroke * 0.35, c.dy),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
