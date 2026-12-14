import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/auth.dart';
import '../../widgets/common.dart';

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _phone = TextEditingController(text: '+90');
  final _code = TextEditingController();
  bool _sent = false, _busy = false;
  String? _devCode;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _normalized => _phone.text.replaceAll(RegExp(r'[^\d+]'), '');

  Future<void> _run(Future<void> Function() f) async {
    setState(() => _busy = true);
    try {
      await f();
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _send() {
    if (!RegExp(r'^\+905\d{9}$').hasMatch(_normalized)) return context.toast(context.l.phoneInvalid);
    _run(() async {
      _devCode = await ref.read(authProvider.notifier).sendPhoneCode(_normalized);
      setState(() => _sent = true);
    });
  }

  void _verify() => _run(() async {
        await ref.read(authProvider.notifier).verifyPhone(_normalized, _code.text);
        if (!mounted) return;
        context.toast(context.l.phoneVerified);
        context.pop();
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.phoneTitle)),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        const Icon(Icons.phone_iphone_rounded, size: 56, color: AppColors.primary),
        const SizedBox(height: 12),
        Text(l.phoneSubtitle, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 24),
        TextField(
          controller: _phone,
          enabled: !_sent,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]'))],
          decoration: InputDecoration(labelText: l.phoneLabel, hintText: '+90 5xx xxx xx xx'),
        ),
        if (_sent) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
            decoration: InputDecoration(labelText: l.codeLabel),
            onChanged: (_) => setState(() {}),
          ),
          if (_devCode != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.devCodeHint(_devCode!), style: const TextStyle(color: AppColors.warnFg, fontWeight: FontWeight.w700)),
            ),
        ],
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _busy || (_sent && _code.text.length != 6) ? null : (_sent ? _verify : _send),
          child: Text(_sent ? l.verify : l.sendCode),
        ),
      ]),
    );
  }
}
