import 'package:flutter/foundation.dart';
import 'package:flutter_epub_viewer/flutter_epub_viewer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_theme.dart';

class EpubReaderPage extends StatefulWidget {
  const EpubReaderPage({
    super.key,
    required this.bookId,
    required this.title,
    required this.author,
    required this.storagePath,
    required this.publicUrl,
  });

  final String bookId;
  final String title;
  final String author;
  final String storagePath;
  final String publicUrl;

  @override
  State<EpubReaderPage> createState() => _EpubReaderPageState();
}

class _EpubReaderPageState extends State<EpubReaderPage> {
  EpubController _controller = EpubController();
  EpubSource? _source;
  String? _savedCfi;
  String? _error;
  bool _loading = true;
  double _fontSize = 18;
  int _readerVersion = 0;

  String get _cfiKey => 'book_cfi_${widget.bookId}';

  @override
  void initState() {
    super.initState();
    _prepareBook();
  }

  Future<void> _prepareBook() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCfi = prefs.getString(_cfiKey);

      final EpubSource source;
      if (kIsWeb) {
        final bytes = await Supabase.instance.client.storage
            .from('ebooks')
            .download(widget.storagePath);
        source = EpubSource.fromData(bytes);
      } else {
        source = EpubSource.fromUrl(widget.publicUrl);
      }

      if (!mounted) return;
      setState(() {
        _savedCfi = savedCfi;
        _source = source;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load this book: $e';
        _loading = false;
      });
    }
  }

  Future<void> _saveCfi(String cfi) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cfiKey, cfi);
  }

  Future<void> _resetToStart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cfiKey);
    if (!mounted) return;
    setState(() {
      _controller = EpubController();
      _savedCfi = null;
      _error = null;
      _readerVersion++;
    });
  }

  void _changeFontSize(double next) {
    final clamped = next.clamp(14.0, 26.0);
    setState(() => _fontSize = clamped);
    _controller.setFontSize(fontSize: clamped);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            Text(
              widget.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Start from beginning',
            onPressed: _resetToStart,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
          IconButton(
            tooltip: 'Smaller text',
            onPressed: () => _changeFontSize(_fontSize - 2),
            icon: const Icon(Icons.text_decrease_rounded),
          ),
          IconButton(
            tooltip: 'Larger text',
            onPressed: () => _changeFontSize(_fontSize + 2),
            icon: const Icon(Icons.text_increase_rounded),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: _source == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: _controller.prev,
                      icon: const Icon(Icons.chevron_left_rounded),
                      label: const Text('Prev'),
                    ),
                    TextButton.icon(
                      onPressed: _controller.next,
                      label: const Text('Next'),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return EpubViewer(
      key: ValueKey('${widget.bookId}_$_readerVersion'),
      epubController: _controller,
      epubSource: _source!,
      initialCfi: _savedCfi,
      onRelocated: (location) => _saveCfi(location.startCfi),
      onLoadError: (error) {
        if (!mounted) return;
        setState(() => _error = 'Could not open the book: ${error.message}');
      },
      displaySettings: EpubDisplaySettings(
        flow: EpubFlow.scrolled,
        manager: EpubManager.continuous,
        spread: EpubSpread.none,
        snap: false,
        fontSize: _fontSize.round(),
        theme: EpubTheme.light(),
      ),
    );
  }
}
