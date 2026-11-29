import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:google_fonts/google_fonts.dart';
import 'classifier.dart';

// ─────────────────────────────────────────────────────────
//  THEME
// ─────────────────────────────────────────────────────────
const kBg        = Color(0xFF0D1810);
const kSurface   = Color(0xFF162318);
const kCard      = Color(0xFF1E2F20);
const kAccent    = Color(0xFF52D97A);
const kAccentDim = Color(0xFF1A4726);
const kWarning   = Color(0xFFFCD34D);
const kError     = Color(0xFFFC8181);
const kText      = Color(0xFFE8F5EA);
const kMuted     = Color(0xFF5A8A64);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const PlantApp());
}

// ─────────────────────────────────────────────────────────
//  ROOT
// ─────────────────────────────────────────────────────────
class PlantApp extends StatelessWidget {
  const PlantApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plant Disease AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        colorScheme: const ColorScheme.dark(primary: kAccent, surface: kCard),
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
        drawerTheme: const DrawerThemeData(backgroundColor: kSurface),
      ),
      home: const Shell(),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  SHELL — manages drawer + pages
// ─────────────────────────────────────────────────────────
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _idx = 0;
  final _titles = ['Home', 'About', 'Disease Recognition'];
  final _icons  = [Icons.eco_rounded, Icons.info_rounded, Icons.biotech_rounded];


  List<Widget> get _pages => [
    HomePage(onGoToRecognition: () => setState(() => _idx = 2)),
    const AboutPage(),
    const RecognitionPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kSurface,
        elevation: 0,
        centerTitle: false,
        title: Text(
          _titles[_idx],
          style: GoogleFonts.outfit(
            color: kText,
            fontWeight: FontWeight.w700,
            fontSize: 19,
            letterSpacing: -0.3,
          ),
        ),
        iconTheme: const IconThemeData(color: kAccent),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(children: [
              Icon(Icons.circle, size: 8, color: kAccent.withOpacity(0.8)),
              const SizedBox(width: 6),
              Text('On-device AI',
                  style: GoogleFonts.outfit(color: kMuted, fontSize: 11)),
            ]),
          ),
        ],
      ),
      drawer: _Drawer(
        selected: _idx,
        titles: _titles,
        icons: _icons,
        onSelect: (i) {
          setState(() => _idx = i);
          Navigator.pop(context);
        },
      ),

      body: IndexedStack(
        index: _idx,
        children: _pages,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  DRAWER
// ─────────────────────────────────────────────────────────
class _Drawer extends StatelessWidget {
  const _Drawer({
    required this.selected,
    required this.titles,
    required this.icons,
    required this.onSelect,
  });
  final int selected;
  final List<String> titles;
  final List<IconData> icons;
  final void Function(int) onSelect;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 275,
      backgroundColor: kSurface,
      child: Column(children: [
        // ── header ──
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 64, 22, 26),
          decoration: BoxDecoration(
            color: kBg,
            border: Border(bottom: BorderSide(color: kAccentDim.withOpacity(0.5))),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: kAccentDim,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: kAccent.withOpacity(0.15), blurRadius: 12)],
              ),
              child: const Icon(Icons.spa_rounded, color: kAccent, size: 30),
            ),
            const SizedBox(height: 18),
            Text('Dashboard',
                style: GoogleFonts.outfit(
                    color: kText, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text('Select a page below',
                style: GoogleFonts.outfit(color: kMuted, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 10),
        // ── nav items ──
        ...titles.asMap().entries.map((e) {
          final active = selected == e.key;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: Material(
              color: active ? kAccentDim : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => onSelect(e.key),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  child: Row(children: [
                    Icon(icons[e.key],
                        color: active ? kAccent : kMuted, size: 20),
                    const SizedBox(width: 14),
                    Text(e.value,
                        style: GoogleFonts.outfit(
                          color: active ? kAccent : kMuted,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                          fontSize: 15,
                        )),
                    if (active) ...[
                      const Spacer(),
                      Container(
                        width: 7, height: 7,
                        decoration: const BoxDecoration(
                            color: kAccent, shape: BoxShape.circle),
                      ),
                    ],
                  ]),
                ),
              ),
            ),
          );
        }),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Text('TFLite · On-device · v1.0',
              style: GoogleFonts.outfit(color: kMuted.withOpacity(0.5), fontSize: 11)),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  HOME PAGE
// ─────────────────────────────────────────────────────────

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onGoToRecognition});
  final VoidCallback onGoToRecognition;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Hero
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            'assets/images/home_page.jpeg',
            width: double.infinity, height: 230, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _PlaceholderHero(),
          ),
        ),
        const SizedBox(height: 22),

        // Title badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: kAccentDim,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text('PLANT DISEASE RECOGNITION SYSTEM',
              style: GoogleFonts.outfit(
                  color: kAccent, fontSize: 10, fontWeight: FontWeight.w700,
                  letterSpacing: 1.2)),
        ),
        const SizedBox(height: 10),

        Text(
          'Identify Plant Diseases\nInstantly 🌿🔍',
          style: GoogleFonts.outfit(
              color: kText, fontSize: 26, fontWeight: FontWeight.w800,
              height: 1.2, letterSpacing: -0.5),
        ),
        const SizedBox(height: 10),
        Text(
          'Upload a leaf photo or snap one with your camera. The on-device AI analyses it in seconds — no internet required.',
          style: GoogleFonts.outfit(color: kMuted, fontSize: 14, height: 1.6),
        ),

        const SizedBox(height: 26),
        _InfoCard(
          icon: Icons.bolt_rounded,
          title: 'How It Works',
          points: const [
            '📤  Upload from gallery or take a photo',
            '🧠  On-device TFLite model analyses the leaf',
            '✅  Get the disease name + confidence score',
          ],
        ),
        const SizedBox(height: 14),
        _InfoCard(
          icon: Icons.verified_rounded,
          title: 'Why Choose This?',
          points: const [
            '📵  Works fully offline — no server needed',
            '⚡  Results in under 2 seconds on-device',
            '🌱  Covers 38 plant-disease classes',
          ],
        ),
        const SizedBox(height: 26),


        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onGoToRecognition,
            icon: const Icon(Icons.biotech_rounded),
            label: const Text('Start Disease Recognition'),
            style: ElevatedButton.styleFrom(
              backgroundColor: kAccent,
              foregroundColor: kBg,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              textStyle: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ]),
    );
  }
}

class _PlaceholderHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, height: 230,
    decoration: BoxDecoration(
        color: kCard, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kAccentDim)),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.eco_rounded, size: 70, color: kAccentDim),
      const SizedBox(height: 10),
      Text('Plant Disease Recognition',
          style: GoogleFonts.outfit(color: kMuted, fontSize: 14)),
    ]),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.points});
  final IconData icon;
  final String title;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kAccentDim.withOpacity(0.45)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: kAccent, size: 17),
          const SizedBox(width: 8),
          Text(title,
              style: GoogleFonts.outfit(
                  color: kAccent, fontWeight: FontWeight.w700, fontSize: 14)),
        ]),
        const SizedBox(height: 12),
        ...points.map((p) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(p,
              style: GoogleFonts.outfit(color: kMuted, fontSize: 13, height: 1.55)),
        )),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  ABOUT PAGE
// ─────────────────────────────────────────────────────────
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const _crops = [
    'Apple','Blueberry','Cherry','Corn','Grape','Orange',
    'Peach','Pepper','Potato','Raspberry','Soybean',
    'Squash','Strawberry','Tomato',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(children: [
        _AboutTile(
          icon: Icons.dataset_rounded,
          title: 'About Dataset',
          body:
          'Recreated using offline augmentation from the original PlantVillage dataset. ~87K RGB images of healthy and diseased crop leaves across 38 classes, split 80/20 for training and validation.',
        ),
        const SizedBox(height: 12),
        _AboutTile(
          icon: Icons.folder_open_rounded,
          title: 'Dataset Content',
          child: Column(children: const [
            _StatRow(label: 'Train',      value: '70,295 images', icon: Icons.school_rounded),
            _StatRow(label: 'Test',       value: '33 images',     icon: Icons.science_rounded),
            _StatRow(label: 'Validation', value: '17,572 images', icon: Icons.check_circle_rounded),
          ]),
        ),
        const SizedBox(height: 12),
        _AboutTile(
          icon: Icons.memory_rounded,
          title: 'Model Info',
          body:
          'TFLite CNN — runs fully on-device. Input 128×128 RGB. No internet connection needed. Inference typically completes in under 2 seconds on modern Android hardware.',
        ),
        const SizedBox(height: 12),
        _AboutTile(
          icon: Icons.spa_rounded,
          title: 'Covered Crops (14)',
          child: Wrap(
            spacing: 7, runSpacing: 7,
            children: _crops.map((c) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                  color: kAccentDim.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: kAccentDim)),
              child: Text(c,
                  style: GoogleFonts.outfit(
                      color: kAccent, fontSize: 12, fontWeight: FontWeight.w600)),
            )).toList(),
          ),
        ),
      ]),
    );
  }
}

class _AboutTile extends StatelessWidget {
  const _AboutTile({required this.icon, required this.title, this.body, this.child});
  final IconData icon;
  final String title;
  final String? body;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kAccentDim.withOpacity(0.45)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: kAccent, size: 17),
          const SizedBox(width: 8),
          Text(title,
              style: GoogleFonts.outfit(
                  color: kAccent, fontWeight: FontWeight.w700, fontSize: 14)),
        ]),
        const SizedBox(height: 10),
        if (body != null)
          Text(body!,
              style: GoogleFonts.outfit(color: kMuted, fontSize: 13, height: 1.6)),
        if (child != null) child!,
      ]),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(children: [
        Icon(icon, color: kAccentDim, size: 16),
        const SizedBox(width: 10),
        Text('$label:  ',
            style: GoogleFonts.outfit(color: kText, fontWeight: FontWeight.w600, fontSize: 13)),
        Text(value, style: GoogleFonts.outfit(color: kMuted, fontSize: 13)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  DISEASE RECOGNITION PAGE  (on-device TFLite)
// ─────────────────────────────────────────────────────────
class RecognitionPage extends StatefulWidget {
  const RecognitionPage({super.key});
  @override
  State<RecognitionPage> createState() => _RecognitionPageState();
}

class _RecognitionPageState extends State<RecognitionPage> {
  final _classifier = PlantClassifier();
  final _picker     = ImagePicker();

  File? _imageFile;
  bool  _modelReady = false;
  bool  _loading    = false;
  Map<String, dynamic>? _result;
  String? _warning;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      await _classifier.load();
      if (mounted) setState(() => _modelReady = true);
    } catch (e) {
      if (mounted) setState(() => _error = '❌ Failed to load model: $e');
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final xfile = await _picker.pickImage(
          source: source, imageQuality: 90, maxWidth: 512, maxHeight: 512);
      if (xfile != null) {
        setState(() {
          _imageFile = File(xfile.path);
          _result    = null;
          _warning   = null;
          _error     = null;
        });
      }
    } catch (e) {
      setState(() => _error = 'Could not access camera/gallery: $e');
    }
  }

  Future<void> _predict() async {
    if (_imageFile == null) {
      setState(() {
        _warning = '⚠️ Please upload or take a photo first.';
        _error   = null;
      });
      return;
    }
    if (!_modelReady) {
      setState(() => _error = '❌ Model is still loading, please wait.');
      return;
    }

    setState(() { _loading = true; _result = null; _warning = null; _error = null; });

    try {
      final bytes   = await _imageFile!.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) throw Exception('Could not decode image');


      final result = await _classifier.predict(decoded);
      if (mounted) setState(() => _result = result);
    } catch (e) {
      if (mounted) setState(() => _error = '❌ Prediction failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _classifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        if (!_modelReady && _error == null)
          _Banner(
            color: kWarning,
            icon: Icons.hourglass_top_rounded,
            text: 'Loading on-device model…',
          ),

        // ── Image preview ──────────────────────────
        GestureDetector(
          onTap: () => _pickImage(ImageSource.gallery),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 260,
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _imageFile != null ? kAccent : kAccentDim.withOpacity(0.45),
                width: _imageFile != null ? 2 : 1,
              ),
            ),
            child: _imageFile != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Image.file(_imageFile!, fit: BoxFit.cover,
                  width: double.infinity, height: 260),
            )
                : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.add_photo_alternate_outlined,
                  size: 60, color: kAccentDim),
              const SizedBox(height: 10),
              Text('Tap to upload from gallery',
                  style: GoogleFonts.outfit(color: kMuted, fontSize: 13)),
              const SizedBox(height: 4),
              Text('or use the buttons below',
                  style: GoogleFonts.outfit(
                      color: kMuted.withOpacity(0.6), fontSize: 11)),
            ]),
          ),
        ),

        const SizedBox(height: 14),

        // ── Upload + Camera ────────────────────────
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_rounded, size: 18),
              label: const Text('Upload'),
              style: OutlinedButton.styleFrom(
                foregroundColor: kAccent,
                side: const BorderSide(color: kAccent),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_rounded, size: 18),
              label: const Text('Take Photo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: kAccent,
                foregroundColor: kBg,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
          ),
        ]),

        const SizedBox(height: 12),

        // ── Predict ────────────────────────────────
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: (_loading || !_modelReady) ? null : _predict,
            style: ElevatedButton.styleFrom(
              backgroundColor: kAccentDim,
              disabledBackgroundColor: kAccentDim.withOpacity(0.35),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
            ),
            child: _loading
                ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const SizedBox(
                width: 18, height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: kAccent),
              ),
              const SizedBox(width: 12),
              Text('Analysing leaf…',
                  style: GoogleFonts.outfit(color: kAccent, fontWeight: FontWeight.w600)),
            ])
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.biotech_rounded, color: kAccent, size: 20),
              const SizedBox(width: 10),
              Text('Predict Disease',
                  style: GoogleFonts.outfit(
                      color: kAccent, fontWeight: FontWeight.w700, fontSize: 15)),
            ]),
          ),
        ),

        const SizedBox(height: 20),

        if (_warning != null)
          _Banner(color: kWarning, icon: Icons.warning_amber_rounded, text: _warning!),

        if (_error != null)
          _Banner(color: kError, icon: Icons.error_outline_rounded, text: _error!),

        if (_result != null) _ResultCard(result: _result!),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  RESULT CARD
// ─────────────────────────────────────────────────────────
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});
  final Map<String, dynamic> result;

  @override
  Widget build(BuildContext context) {
    final isHealthy  = result['isHealthy'] as bool;
    final plant      = result['plant'] as String;
    final disease    = result['disease'] as String;
    final confidence = result['confidence'] as double;
    final accent     = isHealthy ? kAccent : kError;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.55), width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isHealthy ? Icons.check_circle_rounded : Icons.coronavirus_rounded,
              color: accent, size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              isHealthy ? 'Plant is Healthy!' : 'Disease Detected',
              style: GoogleFonts.outfit(
                  color: accent, fontWeight: FontWeight.w800, fontSize: 16),
            ),
            Text('Our Prediction',
                style: GoogleFonts.outfit(color: kMuted, fontSize: 11)),
          ]),
        ]),

        const SizedBox(height: 18),
        _Row(label: 'Plant',     value: plant),
        const SizedBox(height: 8),
        _Row(label: 'Condition', value: disease, valueColor: accent),
        const SizedBox(height: 18),

        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Confidence',
              style: GoogleFonts.outfit(color: kMuted, fontSize: 12)),
          Text('${confidence.toStringAsFixed(1)}%',
              style: GoogleFonts.outfit(
                  color: kText, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: confidence / 100,
            backgroundColor: kBg,
            valueColor: AlwaysStoppedAnimation<Color>(accent),
            minHeight: 10,
          ),
        ),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        width: 82,
        child: Text(label,
            style: GoogleFonts.outfit(color: kMuted, fontSize: 13)),
      ),
      Expanded(
        child: Text(value,
            style: GoogleFonts.outfit(
              color: valueColor ?? kText,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            )),
      ),
    ]);
  }
}

// ─────────────────────────────────────────────────────────
//  BANNER
// ─────────────────────────────────────────────────────────
class _Banner extends StatelessWidget {
  const _Banner({required this.color, required this.icon, required this.text});
  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 19),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: GoogleFonts.outfit(color: color, fontSize: 13, height: 1.5)),
        ),
      ]),
    );
  }
}
