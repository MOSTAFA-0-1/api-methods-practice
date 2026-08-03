// This is a generated file - do not edit.
//
// Generated from gps.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// A single GPS fix.
class GpsPoint extends $pb.GeneratedMessage {
  factory GpsPoint({
    $core.double? latitude,
    $core.double? longitude,
    $core.double? altitude,
    $core.double? accuracy,
    $core.double? speed,
    $core.double? bearing,
    $fixnum.Int64? timestampMs,
  }) {
    final result = create();
    if (latitude != null) result.latitude = latitude;
    if (longitude != null) result.longitude = longitude;
    if (altitude != null) result.altitude = altitude;
    if (accuracy != null) result.accuracy = accuracy;
    if (speed != null) result.speed = speed;
    if (bearing != null) result.bearing = bearing;
    if (timestampMs != null) result.timestampMs = timestampMs;
    return result;
  }

  GpsPoint._();

  factory GpsPoint.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GpsPoint.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GpsPoint',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'gps'),
      createEmptyInstance: create)
    ..aD(1, _omitFieldNames ? '' : 'latitude')
    ..aD(2, _omitFieldNames ? '' : 'longitude')
    ..aD(3, _omitFieldNames ? '' : 'altitude')
    ..aD(4, _omitFieldNames ? '' : 'accuracy')
    ..aD(5, _omitFieldNames ? '' : 'speed')
    ..aD(6, _omitFieldNames ? '' : 'bearing')
    ..aInt64(7, _omitFieldNames ? '' : 'timestampMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GpsPoint clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GpsPoint copyWith(void Function(GpsPoint) updates) =>
      super.copyWith((message) => updates(message as GpsPoint)) as GpsPoint;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GpsPoint create() => GpsPoint._();
  @$core.override
  GpsPoint createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GpsPoint getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GpsPoint>(create);
  static GpsPoint? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get latitude => $_getN(0);
  @$pb.TagNumber(1)
  set latitude($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLatitude() => $_has(0);
  @$pb.TagNumber(1)
  void clearLatitude() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get longitude => $_getN(1);
  @$pb.TagNumber(2)
  set longitude($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLongitude() => $_has(1);
  @$pb.TagNumber(2)
  void clearLongitude() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get altitude => $_getN(2);
  @$pb.TagNumber(3)
  set altitude($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAltitude() => $_has(2);
  @$pb.TagNumber(3)
  void clearAltitude() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get accuracy => $_getN(3);
  @$pb.TagNumber(4)
  set accuracy($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAccuracy() => $_has(3);
  @$pb.TagNumber(4)
  void clearAccuracy() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get speed => $_getN(4);
  @$pb.TagNumber(5)
  set speed($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSpeed() => $_has(4);
  @$pb.TagNumber(5)
  void clearSpeed() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get bearing => $_getN(5);
  @$pb.TagNumber(6)
  set bearing($core.double value) => $_setDouble(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBearing() => $_has(5);
  @$pb.TagNumber(6)
  void clearBearing() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get timestampMs => $_getI64(6);
  @$pb.TagNumber(7)
  set timestampMs($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTimestampMs() => $_has(6);
  @$pb.TagNumber(7)
  void clearTimestampMs() => $_clearField(7);
}

/// A batch of GPS points for payload benchmarks.
class GpsTrack extends $pb.GeneratedMessage {
  factory GpsTrack({
    $core.Iterable<GpsPoint>? points,
    $core.String? deviceId,
    $core.String? sessionId,
  }) {
    final result = create();
    if (points != null) result.points.addAll(points);
    if (deviceId != null) result.deviceId = deviceId;
    if (sessionId != null) result.sessionId = sessionId;
    return result;
  }

  GpsTrack._();

  factory GpsTrack.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GpsTrack.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GpsTrack',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'gps'),
      createEmptyInstance: create)
    ..pPM<GpsPoint>(1, _omitFieldNames ? '' : 'points',
        subBuilder: GpsPoint.create)
    ..aOS(2, _omitFieldNames ? '' : 'deviceId')
    ..aOS(3, _omitFieldNames ? '' : 'sessionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GpsTrack clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GpsTrack copyWith(void Function(GpsTrack) updates) =>
      super.copyWith((message) => updates(message as GpsTrack)) as GpsTrack;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GpsTrack create() => GpsTrack._();
  @$core.override
  GpsTrack createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GpsTrack getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GpsTrack>(create);
  static GpsTrack? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<GpsPoint> get points => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get deviceId => $_getSZ(1);
  @$pb.TagNumber(2)
  set deviceId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeviceId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeviceId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get sessionId => $_getSZ(2);
  @$pb.TagNumber(3)
  set sessionId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSessionId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSessionId() => $_clearField(3);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
