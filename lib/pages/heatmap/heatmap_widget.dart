import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'heatmap_model.dart';
export 'heatmap_model.dart';

/// MapBox
class HeatmapWidget extends StatefulWidget {
  const HeatmapWidget({super.key});

  static String routeName = 'heatmap';
  static String routePath = '/heatmap';

  @override
  State<HeatmapWidget> createState() => _HeatmapWidgetState();
}

class _HeatmapWidgetState extends State<HeatmapWidget> {
  late HeatmapModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => HeatmapModel());

    // Update clock every second
    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _model.currentTime = DateTime.now();
        });
      }
    });

    // Update AQI every minute for real-time background color
    Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) {
        _updateAQIAndStyle();
      }
    });

    // Initialize with user's location
    _initializeUserLocation();
  }

  Future<void> _initializeUserLocation() async {
    // Get user's location
    await actions.getLocationAndAirQuality();

    if (FFAppState().latitude != 0.0 && FFAppState().longitude != 0.0) {
      setState(() {
        _model.googleMapsCenter = LatLng(FFAppState().latitude, FFAppState().longitude);
      });

      // Animate camera to user's location
      final gmaps.GoogleMapController controller = await _model.googleMapsController.future;
      controller.animateCamera(
        gmaps.CameraUpdate.newLatLngZoom(gmaps.LatLng(FFAppState().latitude, FFAppState().longitude), 12.0),
      );

      // Update AQI and map style
      await _updateAQIAndStyle();
    }
  }

  Future<void> _updateHeatmapData(gmaps.LatLngBounds bounds, double zoom) async {
    await _model.updateHeatmapData(bounds, zoom);
    setState(() {});
  }

  Future<void> _updateAQIAndStyle() async {
    if (FFAppState().latitude != 0.0 && FFAppState().longitude != 0.0) {
      final aqi = await _model.getAQIAtLocation(FFAppState().latitude, FFAppState().longitude);
      setState(() {
        _model.currentAQI = aqi;
      });
      // Keep base map neutral - no styling applied
    }
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  Widget _buildLegendItem(String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20.0,
          height: 20.0,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4.0),
          ),
        ),
        SizedBox(height: 4.0),
        Text(
          label,
          style: FlutterFlowTheme.of(context).bodySmall.override(
                font: GoogleFonts.manrope(
                  fontSize: 10.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        resizeToAvoidBottomInset: false,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30.0,
            borderWidth: 1.0,
            buttonSize: 60.0,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: FlutterFlowTheme.of(context).primaryText,
              size: 30.0,
            ),
            onPressed: () async {
              context.pushNamed(HomePageWidget.routeName);
            },
          ),
          title: Text(
            'Heatmap',
            style: FlutterFlowTheme.of(context).headlineMedium.override(
                  font: GoogleFonts.manrope(
                    fontWeight:
                        FlutterFlowTheme.of(context).headlineMedium.fontWeight,
                    fontStyle:
                        FlutterFlowTheme.of(context).headlineMedium.fontStyle,
                  ),
                  letterSpacing: 0.0,
                  fontWeight:
                      FlutterFlowTheme.of(context).headlineMedium.fontWeight,
                  fontStyle:
                      FlutterFlowTheme.of(context).headlineMedium.fontStyle,
                ),
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16.0, 0.0, 16.0, 0.0),
              child: FlutterFlowIconButton(
                borderRadius: 40.0,
                buttonSize: 40.0,
                icon: Icon(
                  Icons.search_rounded,
                  color: FlutterFlowTheme.of(context).primaryText,
                  size: 24.0,
                ),
                onPressed: () {
                  print('IconButton pressed ...');
                },
              ),
            ),
          ],
          centerTitle: false,
          elevation: 0.0,
        ),
        body: SafeArea(
          top: true,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              // Real-time clock
              Container(
                width: double.infinity,
                height: 50.0,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(16.0, 0.0, 16.0, 0.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.access_time,
                        color: FlutterFlowTheme.of(context).primaryText,
                        size: 24.0,
                      ),
                      SizedBox(width: 8.0),
                      Text(
                        DateFormat('MMM dd, yyyy HH:mm:ss').format(_model.currentTime),
                        style: FlutterFlowTheme.of(context).bodyLarge.override(
                              font: GoogleFonts.manrope(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              // Legend
              Container(
                width: double.infinity,
                height: 60.0,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(16.0, 8.0, 16.0, 8.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildLegendItem('Good', const Color(0xFF00E400)),
                      _buildLegendItem('Fair', const Color(0xFFFFFF00)),
                      _buildLegendItem('Moderate', const Color(0xFFFF7E00)),
                      _buildLegendItem('Poor', const Color(0xFFFF0000)),
                      _buildLegendItem('Very Poor', const Color(0xFF8F3F97)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: gmaps.GoogleMap(
                  onMapCreated: (controller) async {
                    _model.googleMapsController.complete(controller);
                    print('Map created, triggering initial heatmap update');
                    // Trigger initial heatmap update
                    final bounds = await controller.getVisibleRegion();
                    final zoom = await controller.getZoomLevel();
                    await _updateHeatmapData(bounds, zoom);
                  },
                  onCameraIdle: () async {
                    print('onCameraIdle triggered');
                    final controller = await _model.googleMapsController.future;
                    final bounds = await controller.getVisibleRegion();
                    final zoom = await controller.getZoomLevel();
                    print('Camera bounds: $bounds, zoom: $zoom');
                    await _updateHeatmapData(bounds, zoom);
                  },
                  initialCameraPosition: gmaps.CameraPosition(
                    target: gmaps.LatLng(
                      FFAppState().latitude,
                      FFAppState().longitude,
                    ),
                    zoom: 6,
                  ),
                  markers: _model.markers,

                  tileOverlays: _model.tileOverlays,

                  mapType: gmaps.MapType.normal,
                  myLocationEnabled: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
