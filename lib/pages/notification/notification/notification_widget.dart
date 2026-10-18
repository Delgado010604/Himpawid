import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'dart:async';
import 'notification_model.dart';
import '/custom_code/actions/generate_notification.dart';
export 'notification_model.dart';

class NotificationWidget extends StatefulWidget {
  const NotificationWidget({super.key});

  static String routeName = 'notification';
  static String routePath = '/notification';

  @override
  State<NotificationWidget> createState() => _NotificationWidgetState();
}

class _NotificationWidgetState extends State<NotificationWidget> {
  late NotificationModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  Timer? _refreshTimer;
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => NotificationModel());
    _refreshTimer = Timer.periodic(Duration(minutes: 1), (timer) {
      _updateNotifications();
    });
    // Initial update
    _updateNotifications();
  }

  @override
  void dispose() {
    _model.dispose();
    _refreshTimer?.cancel();

    super.dispose();
  }

  Future<void> _updateNotifications() async {
    final notification = await generateNotification();
    setState(() {
      if (notification != null) {
        // Add new notification if it doesn't already exist (based on timestamp)
        final existingIndex = _notifications.indexWhere((n) =>
            n['timestamp'] != null &&
            notification['timestamp'] != null &&
            (n['timestamp'] as DateTime).difference(notification['timestamp'] as DateTime).inSeconds.abs() < 60);

        if (existingIndex == -1) {
          _notifications.insert(0, notification); // Add to beginning
        } else {
          // Update existing notification
          _notifications[existingIndex] = notification;
        }
      } else {
        // If AQI is good, clear notifications
        _notifications.clear();
      }
    });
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
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_outlined,
              color: FlutterFlowTheme.of(context).primary,
              size: 24.0,
            ),
            onPressed: () async {
              context.pushNamed(HomePageWidget.routeName);
            },
          ),
          title: Text(
            'Notifications',
            style: FlutterFlowTheme.of(context).titleLarge.override(
                  font: GoogleFonts.manrope(
                    fontWeight:
                        FlutterFlowTheme.of(context).titleLarge.fontWeight,
                    fontStyle:
                        FlutterFlowTheme.of(context).titleLarge.fontStyle,
                  ),
                  letterSpacing: 0.0,
                  fontWeight:
                      FlutterFlowTheme.of(context).titleLarge.fontWeight,
                  fontStyle: FlutterFlowTheme.of(context).titleLarge.fontStyle,
                ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 0.0,
        ),
        body: _notifications.isEmpty
            ? Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Air quality is good. No alerts at this time.',
                    textAlign: TextAlign.center,
                    style: FlutterFlowTheme.of(context).bodyMedium,
                  ),
                ),
              )
            : ListView.builder(
                padding: EdgeInsets.fromLTRB(0, 4.0, 0, 44.0),
                scrollDirection: Axis.vertical,
                itemCount: _notifications.length,
                itemBuilder: (context, index) {
                  final notification = _notifications[index];
                  final timestamp = notification['timestamp'] as DateTime?;
                  final timeAgo = timestamp != null
                      ? timeago.format(timestamp)
                      : 'Unknown time';

                  return Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(16.0, 8.0, 16.0, 8.0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).secondaryBackground,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 3.0,
                            color: Color(0x33000000),
                            offset: Offset(0.0, 1.0),
                          )
                        ],
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(
                          color: FlutterFlowTheme.of(context).alternate,
                          width: 1.0,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 32.0,
                              height: 32.0,
                              decoration: BoxDecoration(
                                color: FlutterFlowTheme.of(context).accent1,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: FlutterFlowTheme.of(context).primary,
                                  width: 2.0,
                                ),
                              ),
                              child: Icon(
                                Icons.air,
                                color: FlutterFlowTheme.of(context).primaryText,
                                size: 16.0,
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    12.0, 0.0, 4.0, 0.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Line 1: App Name (bold)
                                    Text(
                                      'Himpawid',
                                      style: FlutterFlowTheme.of(context)
                                          .bodyLarge
                                          .override(
                                            font: GoogleFonts.manrope(
                                              fontWeight: FontWeight.bold,
                                            ),
                                            letterSpacing: 0.0,
                                          ),
                                    ),
                                    // Line 2: Location (small text)
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0.0, 4.0, 0.0, 0.0),
                                      child: Text(
                                        notification['locationName'] ?? 'Unknown Location',
                                        style: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .override(
                                              font: GoogleFonts.manrope(
                                                fontWeight: FontWeight.normal,
                                              ),
                                              color: FlutterFlowTheme.of(context)
                                                  .primaryText,
                                              letterSpacing: 0.0,
                                            ),
                                      ),
                                    ),
                                    // Line 3: Title (medium/bold)
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0.0, 8.0, 0.0, 0.0),
                                      child: Text(
                                        'Air Quality Update',
                                        style: FlutterFlowTheme.of(context)
                                            .bodyLarge
                                            .override(
                                              font: GoogleFonts.manrope(
                                                fontWeight: FontWeight.w600,
                                              ),
                                              letterSpacing: 0.0,
                                            ),
                                      ),
                                    ),
                                    // Line 4: Status / AQI Label (emphasized)
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0.0, 4.0, 0.0, 0.0),
                                      child: Text(
                                        notification['aqiLabel'] ?? 'Unknown',
                                        style: FlutterFlowTheme.of(context)
                                            .bodyLarge
                                            .override(
                                              font: GoogleFonts.manrope(
                                                fontWeight: FontWeight.bold,
                                                color: FlutterFlowTheme.of(context)
                                                    .primary,
                                              ),
                                              letterSpacing: 0.0,
                                            ),
                                      ),
                                    ),
                                    // Line 5: Suggestion based on AQI
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0.0, 4.0, 0.0, 0.0),
                                      child: Builder(
                                        builder: (context) {
                                          String suggestion;
                                          String aqiLabel = notification['aqiLabel'] ?? 'Unknown';
                                          switch (aqiLabel) {
                                            case 'Good':
                                              suggestion = 'Safe for Outdoor Activities';
                                              break;
                                            case 'Moderate':
                                              suggestion = 'Generally Acceptable Air Quality';
                                              break;
                                            case 'Unhealthy for Sensitive Groups':
                                              suggestion = 'Limit Prolonged Outdoor Exposure';
                                              break;
                                            case 'Unhealthy':
                                              suggestion = 'Sensitive Groups Should Take Caution';
                                              break;
                                            case 'Very Unhealthy':
                                              suggestion = 'Avoid Outdoor Activities';
                                              break;
                                            case 'Hazardous':
                                              suggestion = 'Health Alert: High Pollution Levels';
                                              break;
                                            default:
                                              suggestion = 'Check local air quality.';
                                          }
                                          return Text(
                                            suggestion,
                                            style: FlutterFlowTheme.of(context)
                                                .bodyMedium
                                                .override(
                                                  font: GoogleFonts.manrope(
                                                    fontWeight: FontWeight.normal,
                                                  ),
                                                  letterSpacing: 0.0,
                                                ),
                                          );
                                        },
                                      ),
                                    ),
                                    // Line 6: Timestamp (small, muted)
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0.0, 8.0, 0.0, 0.0),
                                      child: Text(
                                        timeAgo,
                                        style: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .override(
                                              font: GoogleFonts.manrope(
                                                fontWeight: FontWeight.normal,
                                              ),
                                              color: FlutterFlowTheme.of(context)
                                                  .secondaryText,
                                              letterSpacing: 0.0,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
