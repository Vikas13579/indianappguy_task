import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'magic_slides_api.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const HomeScreen({super.key, required this.onToggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

enum TemplateType { defaultTemplate, editableTemplate }

class _HomeScreenState extends State<HomeScreen> {
  final _topicCtrl = TextEditingController();
  final _slideCountCtrl = TextEditingController(text: '10');
  final _languageCtrl = TextEditingController(text: 'en');
  final _presentationForCtrl = TextEditingController();

  final _wmWidthCtrl = TextEditingController();
  final _wmHeightCtrl = TextEditingController();
  final _wmUrlCtrl = TextEditingController();
  final _wmPositionCtrl = TextEditingController();

  TemplateType _templateType = TemplateType.defaultTemplate;
  String _selectedTemplate = 'bullet-point1';
  String _selectedModel = 'gpt-4';

  bool _aiImages = false;
  bool _imagePerSlide = true;
  bool _googleImage = false;
  bool _googleText = false;

  bool _loading = false;

  List<String> get _defaultTemplates => [
    'bullet-point1',
    'bullet-point2',
    'bullet-point4',
    'bullet-point5',
    'bullet-point6',
    'bullet-point7',
    'bullet-point8',
    'bullet-point9',
    'bullet-point10',
    'custom2',
    'custom3',
    'custom4',
    'custom5',
    'custom6',
    'custom7',
    'custom8',
    'custom9',
    'verticalBulletPoint1',
    'verticalCustom1',
  ];

  List<String> get _editableTemplates => [
    'ed-bullet-point9',
    'ed-bullet-point7',
    'ed-bullet-point6',
    'ed-bullet-point5',
    'ed-bullet-point2',
    'ed-bullet-point4',
    'custom gold 1',
    'custom Dark 1',
    'custom sync 1',
    'custom sync 2',
    'custom sync 3',
    'custom sync 4',
    'custom sync 5',
    'custom sync 6',
    'custom-ed-7',
    'custom-ed-8',
    'custom-ed-9',
    'custom-ed-10',
    'custom-ed-11',
    'custom-ed-12',
    'pitchdeckorignal',
    'pitch-deck-2',
    'pitch-deck-3',
    'ed-bullet-point1',
  ];

  List<String> get _currentTemplates =>
      _templateType == TemplateType.defaultTemplate
          ? _defaultTemplates
          : _editableTemplates;

  Future<void> _generate() async {
    final topic = _topicCtrl.text.trim();
    if (topic.isEmpty) {
      _showSnack('Topic cannot be empty');
      return;
    }

    final slideCount = int.tryParse(_slideCountCtrl.text.trim());
    if (slideCount == null || slideCount < 1 || slideCount > 50) {
      _showSnack('Slide count must be between 1 and 50');
      return;
    }

    setState(() => _loading = true);
    try {
      final config = MagicSlidesConfig(
        topic: topic,
        template: _selectedTemplate,
        language: _languageCtrl.text.trim().isEmpty
            ? 'en'
            : _languageCtrl.text.trim(),
        slideCount: slideCount,
        aiImages: _aiImages,
        imageForEachSlide: _imagePerSlide,
        googleImage: _googleImage,
        googleText: _googleText,
        model: _selectedModel,
        presentationFor: _presentationForCtrl.text.trim().isEmpty
            ? null
            : _presentationForCtrl.text.trim(),
        watermarkWidth: _wmWidthCtrl.text.trim().isEmpty
            ? null
            : _wmWidthCtrl.text.trim(),
        watermarkHeight: _wmHeightCtrl.text.trim().isEmpty
            ? null
            : _wmHeightCtrl.text.trim(),
        watermarkBrandUrl: _wmUrlCtrl.text.trim().isEmpty
            ? null
            : _wmUrlCtrl.text.trim(),
        watermarkPosition: _wmPositionCtrl.text.trim().isEmpty
            ? null
            : _wmPositionCtrl.text.trim(),
      );

      final fileUrl = await MagicSlidesApi.generatePresentation(config);

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResultScreen(fileUrl: fileUrl),
        ),
      );
    } on MagicSlidesException catch (e) {
      _showSnack(e.message);
    } catch (e) {
      _showSnack('Failed to generate presentation');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  void _logout() async {
    await Supabase.instance.client.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final templates = _currentTemplates;
    if (!templates.contains(_selectedTemplate)) {
      _selectedTemplate = templates.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('MagicSlides Topic → PPT'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _topicCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Enter your topic...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            const Text('Template Type'),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<TemplateType>(
                    title: const Text('Default'),
                    value: TemplateType.defaultTemplate,
                    groupValue: _templateType,
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() {
                        _templateType = val;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<TemplateType>(
                    title: const Text('Editable'),
                    value: TemplateType.editableTemplate,
                    groupValue: _templateType,
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() {
                        _templateType = val;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedTemplate,
              decoration: const InputDecoration(
                labelText: 'Template',
                border: OutlineInputBorder(),
              ),
              items: templates
                  .map(
                    (t) => DropdownMenuItem(
                  value: t,
                  child: Text(t),
                ),
              )
                  .toList(),
              onChanged: (val) {
                if (val == null) return;
                setState(() => _selectedTemplate = val);
              },
            ),
            const SizedBox(height: 16),

            const Text('Options'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _slideCountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Slide Count (1–50)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _languageCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Language (default: en)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _presentationForCtrl,
              decoration: const InputDecoration(
                labelText: 'Presentation for (student, business, etc.)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('AI Images'),
                  selected: _aiImages,
                  onSelected: (v) => setState(() => _aiImages = v),
                ),
                FilterChip(
                  label: const Text('Image on each slide'),
                  selected: _imagePerSlide,
                  onSelected: (v) => setState(() => _imagePerSlide = v),
                ),
                FilterChip(
                  label: const Text('Google Images'),
                  selected: _googleImage,
                  onSelected: (v) => setState(() => _googleImage = v),
                ),
                FilterChip(
                  label: const Text('Google Text'),
                  selected: _googleText,
                  onSelected: (v) => setState(() => _googleText = v),
                ),
              ],
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _selectedModel,
              decoration: const InputDecoration(
                labelText: 'Model',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'gpt-4', child: Text('gpt-4')),
                DropdownMenuItem(value: 'gpt-3.5', child: Text('gpt-3.5')),
              ],
              onChanged: (val) {
                if (val == null) return;
                setState(() => _selectedModel = val);
              },
            ),
            const SizedBox(height: 16),

            ExpansionTile(
              title: const Text('Watermark (optional)'),
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _wmWidthCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Width',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _wmHeightCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Height',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _wmUrlCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Brand URL',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _wmPositionCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Position (e.g. BottomRight)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 24),

            Center(
              child: _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                onPressed: _generate,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
