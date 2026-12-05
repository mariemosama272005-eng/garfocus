import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_flow/core/routes/app_routes.dart';
import 'package:focus_flow/core/shared_wedgits/appBar_wedgit.dart';
import 'package:focus_flow/core/shared_wedgits/costumButton_wedgit.dart';
import 'package:focus_flow/core/themes/app_textStyle.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/talk_to_flow_empty_placeholder.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/talk_to_flow_input_section.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/talk_to_flow_intro_card.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/talk_to_flow_task_draft_list.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/talk_to_flow_task_list_header.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class TalktoflowScreen extends StatefulWidget {
  const TalktoflowScreen({super.key});

  @override
  State<TalktoflowScreen> createState() => _TalktoflowScreenState();
}

class _TalktoflowScreenState extends State<TalktoflowScreen> {
  final TextEditingController _taskController = TextEditingController();
  final SpeechToText _speechToText = SpeechToText();
  final List<String> _tasks = [];

  bool _speechEnabled = false;
  bool _isListening = false;
  String _baseTextBeforeListening = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    final available = await _speechToText.initialize(
      onStatus: _onSpeechStatus,
      onError: (_) {
        if (!mounted) return;
        setState(() {
          _isListening = false;
        });
      },
    );
    if (!mounted) return;
    setState(() {
      _speechEnabled = available;
    });
  }

  void _onSpeechStatus(String status) {
    if (!mounted) return;
    if (status == 'done' || status == 'notListening') {
      setState(() {
        _isListening = false;
      });
    }
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speechToText.stop();
      if (!mounted) return;
      setState(() {
        _isListening = false;
      });
      return;
    }

    if (!_speechEnabled) {
      await _initSpeech();
    }

    if (!_speechEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Speech recognition is not available or microphone permission was denied.',
            style: AppTextstyle.subTitle(context),
          ),
        ),
      );
      return;
    }

    _baseTextBeforeListening = _taskController.text.trim();
    setState(() {
      _isListening = true;
    });

    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
      ),
    );
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (!mounted) return;
    final spoken = result.recognizedWords.trim();
    final combined = _baseTextBeforeListening.isEmpty
        ? spoken
        : (spoken.isEmpty
            ? _baseTextBeforeListening
            : '$_baseTextBeforeListening $spoken');

    _taskController.value = TextEditingValue(
      text: combined,
      selection: TextSelection.collapsed(offset: combined.length),
    );

    if (result.finalResult) {
      setState(() {
        _isListening = false;
      });
    }
  }

  @override
  void dispose() {
    _speechToText.cancel();
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _addTasksFromInput() async {
    if (_isListening) {
      await _speechToText.stop();
      if (mounted) {
        setState(() {
          _isListening = false;
        });
      }
    }

    final rawText = _taskController.text.trim();
    if (rawText.isEmpty) return;

    final newTasks = rawText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (newTasks.isEmpty) return;

    setState(() {
      _tasks.addAll(newTasks);
      _taskController.clear();
    });
  }

  void _removeTaskAt(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  void _clearAllTasks() {
    setState(() {
      _tasks.clear();
    });
  }

  Future<void> _planWithAi() async {
    if (_taskController.text.trim().isNotEmpty || _isListening) {
      await _addTasksFromInput();
    }

    if (!mounted) return;

    if (_tasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please add at least one task to plan',
            style: AppTextstyle.subTitle(context),
          ),
        ),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      AppRoutes.aiCreatingPlanScreen,
      arguments: List<String>.unmodifiable(_tasks),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppbarWedgit(title: '🤖 Talk to Flow'),
              20.verticalSpace,
              const TalkToFlowIntroCard(),
              20.verticalSpace,
              TalkToFlowInputSection(
                controller: _taskController,
                onAddTap: _addTasksFromInput,
                onMicTap: _toggleListening,
                isListening: _isListening,
              ),
              20.verticalSpace,
              TalkToFlowTaskListHeader(
                taskCount: _tasks.length,
                onClearAll: _clearAllTasks,
              ),
              10.verticalSpace,
              Expanded(
                child: _tasks.isEmpty
                    ? const TalkToFlowEmptyPlaceholder()
                    : TalkToFlowTaskDraftList(
                        tasks: _tasks,
                        onRemove: _removeTaskAt,
                      ),
              ),
              16.verticalSpace,
              MainbuttonWedgit(
                title: '✨ Plan with AI',
                onTap: _planWithAi,
              ),
              20.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}
