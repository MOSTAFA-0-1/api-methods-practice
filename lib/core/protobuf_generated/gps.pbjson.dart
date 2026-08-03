// This is a generated file - do not edit.
//
// Generated from gps.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use gpsPointDescriptor instead')
const GpsPoint$json = {
  '1': 'GpsPoint',
  '2': [
    {'1': 'latitude', '3': 1, '4': 1, '5': 1, '10': 'latitude'},
    {'1': 'longitude', '3': 2, '4': 1, '5': 1, '10': 'longitude'},
    {'1': 'altitude', '3': 3, '4': 1, '5': 1, '10': 'altitude'},
    {'1': 'accuracy', '3': 4, '4': 1, '5': 1, '10': 'accuracy'},
    {'1': 'speed', '3': 5, '4': 1, '5': 1, '10': 'speed'},
    {'1': 'bearing', '3': 6, '4': 1, '5': 1, '10': 'bearing'},
    {'1': 'timestamp_ms', '3': 7, '4': 1, '5': 3, '10': 'timestampMs'},
  ],
};

/// Descriptor for `GpsPoint`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gpsPointDescriptor = $convert.base64Decode(
    'CghHcHNQb2ludBIaCghsYXRpdHVkZRgBIAEoAVIIbGF0aXR1ZGUSHAoJbG9uZ2l0dWRlGAIgAS'
    'gBUglsb25naXR1ZGUSGgoIYWx0aXR1ZGUYAyABKAFSCGFsdGl0dWRlEhoKCGFjY3VyYWN5GAQg'
    'ASgBUghhY2N1cmFjeRIUCgVzcGVlZBgFIAEoAVIFc3BlZWQSGAoHYmVhcmluZxgGIAEoAVIHYm'
    'VhcmluZxIhCgx0aW1lc3RhbXBfbXMYByABKANSC3RpbWVzdGFtcE1z');

@$core.Deprecated('Use gpsTrackDescriptor instead')
const GpsTrack$json = {
  '1': 'GpsTrack',
  '2': [
    {
      '1': 'points',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.gps.GpsPoint',
      '10': 'points'
    },
    {'1': 'device_id', '3': 2, '4': 1, '5': 9, '10': 'deviceId'},
    {'1': 'session_id', '3': 3, '4': 1, '5': 9, '10': 'sessionId'},
  ],
};

/// Descriptor for `GpsTrack`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gpsTrackDescriptor = $convert.base64Decode(
    'CghHcHNUcmFjaxIlCgZwb2ludHMYASADKAsyDS5ncHMuR3BzUG9pbnRSBnBvaW50cxIbCglkZX'
    'ZpY2VfaWQYAiABKAlSCGRldmljZUlkEh0KCnNlc3Npb25faWQYAyABKAlSCXNlc3Npb25JZA==');
