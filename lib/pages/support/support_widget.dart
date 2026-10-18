import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'support_model.dart';
export 'support_model.dart';

class SupportWidget extends StatefulWidget {
  const SupportWidget({super.key});

  static String routeName = 'Support';
  static String routePath = '/support';

  @override
  State<SupportWidget> createState() => _SupportWidgetState();
}

class _SupportWidgetState extends State<SupportWidget> {
  late SupportModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SupportModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(55.0),
        child: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).secondary,
          automaticallyImplyLeading: false,
          actions: [],
          flexibleSpace: FlexibleSpaceBar(
            title: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 8.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(12.0, 0.0, 0.0, 0.0),
                        child: FlutterFlowIconButton(
                          borderColor: Colors.transparent,
                          borderRadius: 30.0,
                          borderWidth: 1.0,
                          buttonSize: 50.0,
                          icon: Icon(
                            Icons.arrow_back_rounded,
                            color: FlutterFlowTheme.of(context).alternate,
                            size: 30.0,
                          ),
                          onPressed: () async {
                            context.pop();
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            24.0, 0.0, 150.0, 0.0),
                        child: Text(
                          'Support',
                          style: FlutterFlowTheme.of(context)
                              .titleLarge
                              .override(
                                font: GoogleFonts.manrope(
                                  fontWeight: FlutterFlowTheme.of(context)
                                      .titleLarge
                                      .fontWeight,
                                  fontStyle: FlutterFlowTheme.of(context)
                                      .titleLarge
                                      .fontStyle,
                                ),
                                color: FlutterFlowTheme.of(context).alternate,
                                letterSpacing: 0.0,
                                fontWeight: FlutterFlowTheme.of(context)
                                    .titleLarge
                                    .fontWeight,
                                fontStyle: FlutterFlowTheme.of(context)
                                    .titleLarge
                                    .fontStyle,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            centerTitle: true,
            expandedTitleScale: 1.0,
          ),
          elevation: 2.0,
        ),
      ),
      body: SafeArea(
        top: true,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(20.0, 20.0, 20.0, 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Health & Safety Guide',
                  style: FlutterFlowTheme.of(context).headlineMedium.override(
                        font: GoogleFonts.manrope(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                ),
                SizedBox(height: 16.0),
                Text(
                  'Air quality levels can affect your health differently. Follow these general guidelines based on the current AQI:',
                  style: FlutterFlowTheme.of(context).bodyLarge,
                ),
                SizedBox(height: 16.0),
                _buildAQILevel('Good (0–50)', 'Air quality is satisfactory. It is safe to enjoy outdoor activities.'),
                _buildAQILevel('Moderate (51–100)', 'Air quality is acceptable. Sensitive individuals should consider limiting prolonged outdoor exertion.'),
                _buildAQILevel('Unhealthy for Sensitive Groups (101–150)', 'Children, older adults, and people with respiratory conditions should reduce outdoor activities.'),
                _buildAQILevel('Unhealthy (151–200)', 'Everyone should limit outdoor activities, especially prolonged or heavy exertion.'),
                _buildAQILevel('Very Unhealthy (201–300)', 'Avoid outdoor activities. Stay indoors as much as possible.'),
                _buildAQILevel('Hazardous (301+)', 'Health warnings of emergency conditions. Stay indoors and follow local health advisories.'),
                SizedBox(height: 32.0),
                Text(
                  'Frequently Asked Questions',
                  style: FlutterFlowTheme.of(context).headlineMedium.override(
                        font: GoogleFonts.manrope(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                ),
                SizedBox(height: 16.0),
                _buildFAQ('What is AQI?', 'The Air Quality Index (AQI) is a measurement used to communicate how clean or polluted the air is and what health effects may occur.'),
                _buildFAQ('Where does the data come from?', 'Air quality data is provided by trusted weather and air quality sources such as OpenWeatherMap.'),
                _buildFAQ('Why does the app need location access?', 'Location access allows Himpawid to show accurate air quality information for your current area.'),
                SizedBox(height: 32.0),
                Text(
                  'Feedback & Support',
                  style: FlutterFlowTheme.of(context).headlineMedium.override(
                        font: GoogleFonts.manrope(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                ),
                SizedBox(height: 16.0),
                Text(
                  'If you experience issues or have suggestions, you may contact us at:',
                  style: FlutterFlowTheme.of(context).bodyLarge,
                ),
                SizedBox(height: 8.0),
                Text(
                  'himpawidtest@gmail.com',
                  style: FlutterFlowTheme.of(context).bodyLarge.override(
                        font: GoogleFonts.manrope(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                ),
                SizedBox(height: 32.0),
                Text(
                  'Disclaimer',
                  style: FlutterFlowTheme.of(context).headlineMedium.override(
                        font: GoogleFonts.manrope(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                ),
                SizedBox(height: 16.0),
                Text(
                  'Air quality information shown in this app is for general guidance only and should not replace official government health advisories.',
                  style: FlutterFlowTheme.of(context).bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAQILevel(String title, String description) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(0.0, 8.0, 0.0, 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: FlutterFlowTheme.of(context).titleMedium.override(
                  font: GoogleFonts.manrope(
                    fontWeight: FontWeight.bold,
                  ),
                ),
          ),
          SizedBox(height: 4.0),
          Text(
            description,
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildFAQ(String question, String answer) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(0.0, 8.0, 0.0, 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: FlutterFlowTheme.of(context).titleMedium.override(
                  font: GoogleFonts.manrope(
                    fontWeight: FontWeight.bold,
                  ),
                ),
          ),
          SizedBox(height: 4.0),
          Text(
            answer,
            style: FlutterFlowTheme.of(context).bodyMedium,
          ),
        ],
      ),
    );
  }
}
