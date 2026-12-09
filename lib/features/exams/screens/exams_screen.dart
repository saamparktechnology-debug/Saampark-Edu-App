import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/services/student_portal_api.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key, this.onThemeModeChanged});

  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _exams = const [];

  @override
  void initState() {
    super.initState();
    _loadExams();
  }

  Future<void> _loadExams() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await StudentPortalApi.fetchRouteData('/exams');
      if (!mounted) return;
      setState(() => _exams = list);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = StudentPortalApi.errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _startExam(Map<String, dynamic> exam) async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => _CbtExamRunnerScreen(exam: exam),
      ),
    );
    if (submitted == true) {
      _loadExams();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold(context),
      appBar: AppBar(
        title: Text(context.t('Examinations & CBT')),
        backgroundColor: AppColors.navyPrimary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: context.t('Results & Performance'),
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRouter.examResults),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadExams,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _loadExams,
                  child: _exams.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(24),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: AppColors.card(context),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                'No exams scheduled yet for your enrolled courses.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.subText(context)),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _exams.length,
                          itemBuilder: (ctx, i) {
                            final ex = _exams[i];
                            final title = (ex['title'] ?? 'Exam').toString();
                            final course = (ex['courseTitle'] ?? ex['courseCode'] ?? '').toString();
                            final durMin = ((ex['durationSeconds'] is num
                                        ? (ex['durationSeconds'] as num).toInt()
                                        : 1800) /
                                    60)
                                .round();
                            final totalMarks = (ex['totalMarks'] ?? '100').toString();
                            final passMarks = (ex['passMarks'] ?? '50').toString();
                            final questions = ex['questions'] is List
                                ? (ex['questions'] as List).length
                                : 0;
                            final attempts = ex['attempts'] is List
                                ? (ex['attempts'] as List)
                                : const [];
                            final limit = ex['attemptLimit'] is num
                                ? (ex['attemptLimit'] as num).toInt()
                                : 1;
                            final completedAttempts = attempts
                                .where((a) =>
                                    a is Map &&
                                    (a['status'] == 'SUBMITTED' ||
                                        a['status'] == 'EVALUATED'))
                                .length;
                            final canTake = completedAttempts < limit && questions > 0;
                            final latest = attempts.isNotEmpty && attempts.last is Map
                                ? Map<String, dynamic>.from(attempts.last as Map)
                                : null;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.card(context),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.cardOutline(context),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.titleText(context),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$course  ·  $questions Qs  ·  $durMin mins',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.subText(context),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Total: $totalMarks  ·  Pass: $passMarks  ·  Attempts: $completedAttempts/$limit',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.titleText(context),
                                    ),
                                  ),
                                  if (latest != null && latest['score'] != null) ...[
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.tileGreenBg,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'Latest Score: ${latest['score']} / $totalMarks (${latest['grade'] ?? latest['status']})',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.walletPillBg,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      if (canTake)
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.navyPrimary,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () => _startExam(ex),
                                          icon: const Icon(Icons.play_arrow_rounded),
                                          label: Text(context.t('Start CBT Exam')),
                                        )
                                      else
                                        OutlinedButton(
                                          onPressed: () => Navigator.of(context)
                                              .pushNamed(AppRouter.examResults),
                                          child: Text(context.t('View Result')),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}

class _CbtExamRunnerScreen extends StatefulWidget {
  const _CbtExamRunnerScreen({required this.exam});

  final Map<String, dynamic> exam;

  @override
  State<_CbtExamRunnerScreen> createState() => _CbtExamRunnerScreenState();
}

class _CbtExamRunnerScreenState extends State<_CbtExamRunnerScreen> {
  final Map<String, String> _answers = {};
  Timer? _timer;
  int _remainingSec = 1800;
  int _currentIndex = 0;
  bool _submitting = false;

  List<Map<String, dynamic>> get _questions {
    final raw = widget.exam['questions'];
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }

  @override
  void initState() {
    super.initState();
    final dur = widget.exam['durationSeconds'];
    _remainingSec = dur is num ? dur.toInt() : 1800;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSec <= 1) {
        t.cancel();
        _submitAttempt(autoSubmitted: true);
      } else if (mounted) {
        setState(() => _remainingSec--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTimer(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _saveProgress() async {
    try {
      await StudentPortalApi.saveExamProgress(
        examId: widget.exam['id'].toString(),
        answers: _answers,
        remainingSeconds: _remainingSec,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('Progress saved to server.'))),
      );
    } catch (_) {}
  }

  Future<void> _submitAttempt({bool autoSubmitted = false}) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    _timer?.cancel();
    try {
      await StudentPortalApi.submitExamAttempt(
        examId: widget.exam['id'].toString(),
        answers: _answers,
        autoSubmittedByProctor: autoSubmitted,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('Exam submitted successfully!')),
          backgroundColor: AppColors.walletPillBg,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      setState(() => _submitting = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(StudentPortalApi.errorMessage(e)),
          backgroundColor: AppColors.badgeRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final qs = _questions;
    if (qs.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(context.t('CBT Exam'))),
        body: Center(child: Text(context.t('No questions in this exam.'))),
      );
    }
    final q = qs[_currentIndex];
    final qId = q['id'].toString();
    final qType = (q['questionType'] ?? 'MCQ_SINGLE').toString();
    final options = q['options'] is List
        ? (q['options'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : const <Map<String, dynamic>>[];

    return Scaffold(
      backgroundColor: AppColors.scaffold(context),
      appBar: AppBar(
        title: Text((widget.exam['title'] ?? 'CBT Exam').toString()),
        backgroundColor: AppColors.navyPrimary,
        foregroundColor: Colors.white,
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _remainingSec < 120
                    ? AppColors.badgeRed
                    : Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _formatTimer(_remainingSec),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'Question ${_currentIndex + 1} of ${qs.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.subText(context),
                  ),
                ),
                const Spacer(),
                Text(
                  '${q['marks'] ?? 1} Marks',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.royalBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardOutline(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (q['prompt'] ?? '').toString(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.titleText(context),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (qType == 'SHORT_ANSWER' || options.isEmpty)
                        TextFormField(
                          key: ValueKey(qId),
                          initialValue: _answers[qId] ?? '',
                          maxLines: 4,
                          onChanged: (v) => _answers[qId] = v,
                          decoration: InputDecoration(
                            hintText: context.t('Type your answer here...'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        )
                      else
                        ...options.map((opt) {
                          final optId = opt['id'].toString();
                          final selected = _answers[qId] == optId;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => setState(() => _answers[qId] = optId),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.softBlueBg
                                      : AppColors.scaffold(context),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.royalBlue
                                        : AppColors.cardOutline(context),
                                    width: selected ? 1.8 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      selected
                                          ? Icons.radio_button_checked_rounded
                                          : Icons.radio_button_off_rounded,
                                      color: selected
                                          ? AppColors.royalBlue
                                          : AppColors.subText(context),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        (opt['text'] ?? '').toString(),
                                        style: TextStyle(
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: AppColors.titleText(context),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                if (_currentIndex > 0)
                  OutlinedButton(
                    onPressed: () => setState(() => _currentIndex--),
                    child: Text(context.t('Previous')),
                  ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _saveProgress,
                  child: Text(context.t('Save')),
                ),
                const Spacer(),
                if (_currentIndex < qs.length - 1)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navyPrimary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => setState(() => _currentIndex++),
                    child: Text(context.t('Next')),
                  )
                else
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.walletPillBg,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _submitting ? null : () => _submitAttempt(),
                    child: _submitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(context.t('Submit Exam')),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
