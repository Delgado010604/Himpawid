import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'value_list_item_model.dart';
export 'value_list_item_model.dart';

class ValueListItemWidget extends StatefulWidget {
  const ValueListItemWidget({
    super.key,
    this.icon,
    this.label,
    this.value,
    this.color,
  });

  final Widget? icon;
  final String? label;
  final String? value;
  final Color? color;

  @override
  State<ValueListItemWidget> createState() => _ValueListItemWidgetState();
}

class _ValueListItemWidgetState extends State<ValueListItemWidget> {
  late ValueListItemModel _model;

  final Map<String, Map<String, String>> pollutantDetails = {
    'NO2': {
      'name': 'Nitrogen Dioxide',
      'description': 'A toxic gas produced by combustion engines and industrial processes. It contributes to respiratory issues and acid rain.',
      'effects': 'Can cause irritation of the eyes, nose, and throat; aggravates asthma.',
    },
    'CO': {
      'name': 'Carbon Monoxide',
      'description': 'A colorless, odorless gas produced by incomplete combustion of fossil fuels.',
      'effects': 'Reduces oxygen delivery to tissues, leading to headaches, dizziness, and in high concentrations, death.',
    },
    'PM10': {
      'name': 'Particulate Matter 10',
      'description': 'Particles with a diameter of 10 micrometers or less that can be inhaled.',
      'effects': 'Penetrates deep into the lungs, causing respiratory and cardiovascular problems.',
    },
    'O3': {
      'name': 'Ozone',
      'description': 'A reactive gas formed from nitrogen oxides and volatile organic compounds in sunlight.',
      'effects': 'Irritates the respiratory system, reduces lung function, and exacerbates asthma.',
    },
    'SO2': {
      'name': 'Sulfur Dioxide',
      'description': 'A gas produced by burning fossil fuels containing sulfur.',
      'effects': 'Causes respiratory irritation, acid rain, and contributes to particulate matter formation.',
    },
    'PM2_5': {
      'name': 'Particulate Matter 2.5',
      'description': 'Fine particles with a diameter of 2.5 micrometers or less.',
      'effects': 'Enters the bloodstream, linked to heart disease, lung cancer, and premature death.',
    },
    'NH3': {
      'name': 'Ammonia',
      'description': 'A pungent gas from agricultural and industrial sources.',
      'effects': 'Irritates eyes, skin, and respiratory tract; contributes to particulate matter.',
    },
    'AQI': {
      'name': 'Air Quality Index',
      'description': 'A numerical scale indicating overall air quality based on pollutant concentrations.',
      'effects': 'Higher values indicate poorer air quality and greater health risks.',
    },
  };

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  void _onAppStateChanged() {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ValueListItemModel());
    FFAppState().addListener(_onAppStateChanged);
  }

  @override
  void dispose() {
    _model.maybeDispose();
    FFAppState().removeListener(_onAppStateChanged);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> pollutants = [
      {'label': 'NO₂', 'key': 'NO2'},
      {'label': 'CO', 'key': 'CO'},
      {'label': 'PM10', 'key': 'PM10'},
      {'label': 'O₃', 'key': 'O3'},
      {'label': 'SO₂', 'key': 'SO2'},
      {'label': 'PM25', 'key': 'PM2_5'},
      {'label': 'NH₃', 'key': 'NH3'},
      {'label': 'AQI', 'key': 'AQI'},
    ];

    return Padding(
      padding: EdgeInsets.all(5.0),
      child: Container(
        width: MediaQuery.sizeOf(context).width * 1.0,
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).secondaryBackground,
          borderRadius: BorderRadius.circular(8.0),
          shape: BoxShape.rectangle,
        ),
        child: Padding(
          padding: EdgeInsets.all(8.0),
          child: Column(
            children: List.generate(
              2,
              (rowIndex) {
                final startIndex = rowIndex * 4;
                final endIndex = (startIndex + 4).clamp(0, pollutants.length);
                final rowPollutants = pollutants.sublist(startIndex, endIndex);
                return Padding(
                  padding: EdgeInsets.only(bottom: rowIndex < 1 ? 8.0 : 0.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: rowPollutants.map((p) => _buildPollutantBox(p['label']!, p['key']!)).toList(),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPollutantBox(String label, String key) {
    return GestureDetector(
      onTap: () {
        final details = pollutantDetails[key];
        if (details != null) {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text(details['name']!),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Description: ${details['description']}'),
                    SizedBox(height: 8.0),
                    Text('Health Effects: ${details['effects']}'),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Close'),
                  ),
                ],
              );
            },
          );
        }
      },
      child: Container(
        width: 80.0,
        height: 60.0,
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).secondary,
          borderRadius: BorderRadius.circular(8.0),
          shape: BoxShape.rectangle,
        ),
        child: Padding(
          padding: EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FlutterFlowTheme.of(context).bodyMedium.override(
                  font: GoogleFonts.manrope(
                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                  ),
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  fontSize: 12.0,
                  letterSpacing: 0.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4.0),
              Text(
                key == 'AQI' ? FFAppState().aqiValue.toString() : (FFAppState().pollutants[key] ?? 'N/A'),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FlutterFlowTheme.of(context).bodyMedium.override(
                  font: GoogleFonts.manrope(
                    fontWeight: FlutterFlowTheme.of(context).bodyMedium.fontWeight,
                    fontStyle: FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                  ),
                  color: FlutterFlowTheme.of(context).alternate,
                  fontSize: 14.0,
                  letterSpacing: 0.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
