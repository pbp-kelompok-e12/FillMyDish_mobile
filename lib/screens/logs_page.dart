import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/suspicious_log.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../theme/app_colors.dart';

/// Colors taken from the web log page (review.css).
class _LogColors {
  static const Color cardBg = Color(0xFFFFFBE6);
  static const Color gold = Color(0xFFA07F00);
  static const Color brown = Color(0xFF4A3C00);
  static const Color yellow = Color(0xFFF5D016);
  static const Color maroon = Color(0xFF720000); // palette primary-600
  static const Color waiting = Color(0xFFF5D016);
  static const Color flagged = Color(0xFFC62828);
  static const Color cleared = Color(0xFF2E7D32);
  static const Color toast = Color(0xFF2F3D39); // palette secondary-800
  static const Color onToast = Color(0xFFF8F9FA); // palette font-50
}

/// Moderator screen listing the suspicious recipe requests. Open it as its
/// own route, and only for moderators:
///
///   Navigator.of(context).push(
///     MaterialPageRoute(builder: (_) => const LogsPage()),
///   );
///
/// Needs `ApiClient` and `AuthState` provided above MaterialApp, and
/// `AuthState.isModerator`. The server enforces the moderator check as well;
/// the check in this screen only decides what is shown.
///
/// The web page refreshes itself every 10 seconds. Here you pull down to
/// refresh, and the list also updates after each review.
class LogsPage extends StatefulWidget {
  const LogsPage({super.key});

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  late final ApiClient _api;

  bool _loading = true;
  String? _error;
  List<SuspiciousLog> _logs = [];

  /// Id of the log being reviewed right now, so its button can't be tapped twice.
  int? _reviewingId;

  @override
  void initState() {
    super.initState();
    _api = ApiClient(baseUrl: context.read<ApiClient>().baseUrl);
    if (context.read<AuthState>().isModerator) {
      _load(showSpinner: false); // _loading is already true
    } else {
      _loading = false;
    }
  }

  Future<void> _load({bool showSpinner = true}) async {
    final token = context.read<AuthState>().token;
    if (token == null) {
      setState(() {
        _loading = false;
        _error = 'Please log in first.';
      });
      return;
    }

    if (showSpinner) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final logs = await _api.fetchLogs(token: token);
      if (!mounted) return;
      setState(() {
        _logs = logs;
        _error = null;
      });
    } on ApiException catch (e) {
      _fail(_messageFor(e));
    } on NetworkException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// A failed first load shows the error card. A failed refresh keeps the
  /// list on screen and only shows a message.
  void _fail(String message) {
    if (!mounted) return;
    if (_logs.isEmpty) {
      setState(() => _error = message);
    } else {
      _toast(message, isError: true);
    }
  }

  Future<void> _openReview(SuspiciousLog log) async {
    final decision = await showDialog<LogStatus>(
      context: context,
      barrierColor: const Color(0x73000000), // rgba(0, 0, 0, 0.45)
      builder: (_) => _ReviewDialog(log: log),
    );
    if (decision == null || !mounted) return;
    await _review(log, decision);
  }

  Future<void> _review(SuspiciousLog log, LogStatus decision) async {
    final token = context.read<AuthState>().token;
    if (token == null) {
      _toast('Please log in first.', isError: true);
      return;
    }

    setState(() => _reviewingId = log.id);
    try {
      final updated = await _api.review(log.id, decision, token: token);
      if (!mounted) return;
      setState(() {
        _logs = [for (final l in _logs) l.id == updated.id ? updated : l];
      });
      _toast('Request successfully reviewed');
    } on ApiException catch (e) {
      _toast(_messageFor(e), isError: true);
    } on NetworkException catch (e) {
      _toast(e.message, isError: true);
    } catch (_) {
      _toast('Something went wrong. Please try again.', isError: true);
    } finally {
      if (mounted) setState(() => _reviewingId = null);
    }
  }

  /// Turns an API error into text. DRF answers with {"detail": "..."}.
  String _messageFor(ApiException e) {
    try {
      final body = jsonDecode(e.message);
      if (body is Map) {
        final detail = body['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
        final status = body['status'];
        if (status is List && status.isNotEmpty) return status.join('\n');
      }
    } catch (_) {
      // Not JSON (e.g. an HTML error page); use the status code below.
    }
    return switch (e.statusCode) {
      401 => 'Your session has expired. Please log in again.',
      403 => 'Moderator access required.',
      404 => 'That request no longer exists.',
      _ => 'Server error (${e.statusCode}). Please try again later.',
    };
  }

  void _toast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? _LogColors.maroon : _LogColors.toast,
          content: Text(
            message,
            style: const TextStyle(color: _LogColors.onToast),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isModerator = context.watch<AuthState>().isModerator;

    return Scaffold(
      // Same header as the other screens, titled "Logs". The back arrow is
      // added automatically because this is a pushed route.
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          // Same tiled ingredient pattern as the rest of the app.
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/bg.png'),
              scale: 4.0,
              fit: BoxFit.none,
              repeat: ImageRepeat.repeat,
              alignment: Alignment.topLeft,
            ),
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: _buildBody(isModerator),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(bool isModerator) {
    if (!isModerator) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: const [_MessageCard(message: 'Moderator access required.')],
      );
    }
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary1),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary1,
      onRefresh: () => _load(showSpinner: false),
      child: ListView(
        // Lets pull-to-refresh work even when the list is short or empty.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          if (_error != null)
            _MessageCard(message: _error!, onRetry: () => _load())
          else if (_logs.isEmpty)
            const _MessageCard(message: 'No suspicious requests yet'),
          for (final log in _logs) ...[
            _LogCard(
              log: log,
              busy: _reviewingId == log.id,
              onReview: () => _openReview(log),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

/// One entry of the log: status badge, username, what was searched, Review.
class _LogCard extends StatelessWidget {
  const _LogCard({
    required this.log,
    required this.busy,
    required this.onReview,
  });

  final SuspiciousLog log;
  final bool busy;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      decoration: BoxDecoration(
        color: _LogColors.cardBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  log.username,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: _LogColors.brown,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _StatusBadge(status: log.status, label: log.statusLabel),
            ],
          ),
          const SizedBox(height: 4),
          for (final argument in log.arguments)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                argument,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: _LogColors.gold,
                ),
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: Align(
              alignment: Alignment.centerLeft,
              child: busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _LogColors.maroon,
                      ),
                    )
                  : TextButton(
                      onPressed: onReview,
                      style: TextButton.styleFrom(
                        foregroundColor: _LogColors.maroon,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 40),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      child: const Text('Review'),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The Waiting / Flagged / Cleared pill.
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.label});

  final LogStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      LogStatus.waiting => (_LogColors.waiting, _LogColors.brown),
      LogStatus.flagged => (_LogColors.flagged, Colors.white),
      LogStatus.cleared => (_LogColors.cleared, Colors.white),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// A plain card with a message, used for "nothing here" and for errors.
/// With [onRetry] it also shows a Try again button.
class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _LogColors.cardBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: _LogColors.brown,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: _LogColors.maroon,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Try again'),
            ),
          ],
        ],
      ),
    );
  }
}

/// The review popup: who and what, then Cancel / Clear / Flag. Pops the
/// chosen [LogStatus], or null on Cancel.
class _ReviewDialog extends StatelessWidget {
  const _ReviewDialog({required this.log});

  final SuspiciousLog log;

  @override
  Widget build(BuildContext context) {
    ButtonStyle decisionStyle() => ElevatedButton.styleFrom(
      backgroundColor: _LogColors.maroon,
      foregroundColor: Colors.white,
      elevation: 0,
      minimumSize: const Size(96, 48),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );

    return Dialog(
      backgroundColor: _LogColors.yellow,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                log.username,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: _LogColors.brown,
                ),
              ),
              const SizedBox(height: 16),
              // Brown, not the web's gold: gold on this yellow is hard to read.
              for (final argument in log.arguments)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    argument,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: _LogColors.brown,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: _LogColors.maroon,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        Navigator.of(context).pop(LogStatus.cleared),
                    style: decisionStyle(),
                    child: const Text('Clear'),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        Navigator.of(context).pop(LogStatus.flagged),
                    style: decisionStyle(),
                    child: const Text('Flag'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
