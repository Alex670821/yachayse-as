import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yachaysenas/infraestructure/service/excel_dataset_service.dart';
import 'package:yachaysenas/infraestructure/localization/app_localizations.dart';
import 'package:yachaysenas/ui/system_ui_helper.dart';

// Paleta minimalista negro, blanco, gris
const Color backgroundColor = Color(0xFFF9F9F9); // blanco
const Color foregroundColor = Color(0xFF181818); // negro
const Color mutedTextColor = Color(0xFF616161); // gris
const Color accentLavender = Color(0xFFD6B4FC);
const Color accentPink = Color(0xFFF9A8D4);

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({Key? key}) : super(key: key);

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  late ExcelDatasetService _datasetService;
  List<String> _palabras = [];
  List<String> _filteredPalabras = [];
  bool _isLoading = true;
  String _searchText = "";
  final TextEditingController _controller = TextEditingController();

  double _scaled(
      BuildContext context, double desktop, double tablet, double mobile) {
    double w = MediaQuery.of(context).size.width;
    if (w < 500) return mobile;
    if (w < 1100) return tablet;
    return desktop;
  }

  @override
  void initState() {
    super.initState();
    _datasetService = ExcelDatasetService();
    _loadDataset();
    _controller.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadDataset() async {
    await _datasetService.loadExcelDataset();
    final palabras = _datasetService.getAllSigns().keys.toList();
    palabras.sort();
    setState(() {
      _palabras = palabras;
      _filteredPalabras = palabras;
      _isLoading = false;
    });
  }

  void _onSearchChanged() {
    setState(() {
      _searchText = _controller.text.toLowerCase();
      if (_searchText.isEmpty) {
        _filteredPalabras = _palabras;
      } else {
        _filteredPalabras = _palabras
            .where((p) => p.toLowerCase().contains(_searchText))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final double titleFontSize = _scaled(context, 44, 32, 22);
    final double searchFontSize = _scaled(context, 18, 15, 13);
    final double gridFontSize = _scaled(context, 24, 18, 13);
    final double resultFontSize = _scaled(context, 18, 16, 13);
    final double resultLabelFontSize = _scaled(context, 19, 17, 13);
    final double resultCountFontSize = _scaled(context, 15, 13, 11);

    return SystemUIHelper.withAutoStatusBar(
      backgroundColor: backgroundColor,
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header con botón de regreso y selector de idioma
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: _scaled(context, 32, 22, 10),
                      vertical: _scaled(context, 20, 16, 10)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios_new,
                            color: foregroundColor,
                            size: _scaled(context, 23, 19, 17)),
                        tooltip: "Volver",
                        onPressed: () => Navigator.pop(context),
                      ),
                      _buildLanguageSelector(context),
                    ],
                  ),
                ),
                // Título y buscador
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: _scaled(context, 30, 18, 10)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.dictionary,
                        style: TextStyle(
                          fontFamily: 'GeistSans',
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w900,
                          color: foregroundColor,
                          letterSpacing: 1.3,
                        ),
                      ),
                      SizedBox(height: _scaled(context, 18, 12, 8)),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: mutedTextColor.withOpacity(0.14),
                            width: 1.3,
                          ),
                        ),
                        child: TextField(
                          controller: _controller,
                          style: TextStyle(
                            color: foregroundColor,
                            fontSize: searchFontSize,
                            fontFamily: 'GeistSans',
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            hintText: AppLocalizations.searchWord,
                            hintStyle: TextStyle(
                              color: mutedTextColor.withOpacity(0.6),
                              fontSize: searchFontSize - 2,
                              fontFamily: 'GeistSans',
                            ),
                            prefixIcon: Icon(Icons.search,
                                color: mutedTextColor.withOpacity(0.5)),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: _scaled(context, 18, 10, 8)),
                // Grid del alfabeto
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: _scaled(context, 30, 18, 10)),
                  child: Column(
                    children: [
                      Text(
                        AppLocalizations.selectFirstLetter,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'GeistSans',
                          fontSize: gridFontSize,
                          color: foregroundColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: _scaled(context, 18, 12, 8)),
                      Container(
                        constraints: BoxConstraints(
                            maxWidth: _scaled(context, 380, 320, 250)),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _scaled(context, 6, 5, 4).toInt(),
                            childAspectRatio: 1,
                            crossAxisSpacing: 9,
                            mainAxisSpacing: 9,
                          ),
                          itemCount: 26,
                          itemBuilder: (context, index) {
                            final letter =
                                String.fromCharCode(65 + index); // A-Z
                            return GestureDetector(
                              onTap: () => _filterByLetter(letter),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: mutedTextColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(
                                    color: foregroundColor.withOpacity(0.19),
                                    width: 1.1,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    letter,
                                    style: TextStyle(
                                      color: foregroundColor,
                                      fontSize: gridFontSize,
                                      fontFamily: 'GeistSans',
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: _scaled(context, 14, 8, 6)),
                // Resultados y palabras
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: _scaled(context, 30, 18, 10)),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border:
                          Border.all(color: mutedTextColor.withOpacity(0.13)),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: _scaled(context, 18, 13, 7),
                              vertical: _scaled(context, 12, 9, 6)),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.results,
                                style: TextStyle(
                                  color: foregroundColor,
                                  fontSize: resultLabelFontSize,
                                  fontFamily: 'GeistSans',
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${_filteredPalabras.length} ${AppLocalizations.words}',
                                style: TextStyle(
                                  color: mutedTextColor,
                                  fontSize: resultCountFontSize,
                                  fontFamily: 'GeistSans',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.of(context).size.height * 0.38),
                          child: _isLoading
                              ? Center(
                                  child: CircularProgressIndicator(
                                      color: foregroundColor))
                              : _buildSearchResults(resultFontSize),
                        ),
                      ],
                    ),
                  ),
                ),
                // Logo UCACUE en la parte inferior (centrado)
                Padding(
                  padding: EdgeInsets.only(
                      bottom: _scaled(context, 24, 16, 8),
                      top: _scaled(context, 18, 12, 8)),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/images/logo_ucacue.svg',
                      height: _scaled(context, 32, 26, 16),
                      colorFilter: const ColorFilter.mode(
                        foregroundColor,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(double resultFontSize) {
    return ListView.builder(
      itemCount: _filteredPalabras.length,
      padding: EdgeInsets.all(resultFontSize < 15 ? 5 : 9),
      itemBuilder: (context, index) {
        final palabra = _filteredPalabras[index];
        return Container(
          margin: EdgeInsets.symmetric(vertical: 4, horizontal: 5),
          decoration: BoxDecoration(
            color: mutedTextColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: mutedTextColor.withOpacity(0.14),
              width: 1,
            ),
          ),
          child: ListTile(
            title: Text(
              palabra,
              style: TextStyle(
                color: foregroundColor,
                fontSize: resultFontSize,
                fontFamily: 'GeistSans',
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: Icon(
              Icons.arrow_forward_ios,
              color: mutedTextColor.withOpacity(0.45),
              size: resultFontSize - 2,
            ),
            onTap: () {
              print('Seleccionada palabra: $palabra');
              // Aquí podrías navegar a una pantalla de detalle
            },
          ),
        );
      },
    );
  }

  void _filterByLetter(String letter) {
    setState(() {
      _controller.text = '';
      _searchText = '';
      _filteredPalabras = _palabras
          .where((palabra) => palabra.toUpperCase().startsWith(letter))
          .toList();
    });
  }

  Widget _buildLanguageSelector(BuildContext context) {
    double fontSize = _scaled(context, 15, 13, 11);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: mutedTextColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: mutedTextColor.withOpacity(0.04),
            blurRadius: 5,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                AppLocalizations.setLanguage(AppLanguage.spanish);
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: fontSize, vertical: fontSize - 3),
              decoration: BoxDecoration(
                color: AppLocalizations.currentLanguage == AppLanguage.spanish
                    ? mutedTextColor.withOpacity(0.18)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: mutedTextColor.withOpacity(0.19),
                  width: 1.1,
                ),
              ),
              child: Text(
                'ES',
                style: TextStyle(
                  color: foregroundColor,
                  fontWeight: FontWeight.bold,
                  fontSize: fontSize,
                  fontFamily: 'GeistSans',
                ),
              ),
            ),
          ),
          SizedBox(width: 7),
          GestureDetector(
            onTap: () {
              setState(() {
                AppLocalizations.setLanguage(AppLanguage.quechua);
              });
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: fontSize, vertical: fontSize - 3),
              decoration: BoxDecoration(
                color: AppLocalizations.currentLanguage == AppLanguage.quechua
                    ? mutedTextColor.withOpacity(0.18)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: mutedTextColor.withOpacity(0.19),
                  width: 1.1,
                ),
              ),
              child: Text(
                'QU',
                style: TextStyle(
                  color: foregroundColor,
                  fontWeight: FontWeight.bold,
                  fontSize: fontSize,
                  fontFamily: 'GeistSans',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
