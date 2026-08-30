// import 'dart:math';
//
// import 'package:chatflow/utils/app_colors.dart';
// import 'package:chatflow/utils/toast.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_polyline_points/flutter_polyline_points.dart';
// import 'package:flutter_webrtc/flutter_webrtc.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:get/get.dart' hide navigator;
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:logger/logger.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:doctor_application/utils/app_colors.dart';
// import 'package:doctor_application/utils/app_images.dart';
// import 'package:doctor_application/utils/local_storage.dart';
// import 'package:doctor_application/utils/routes.dart';
// import 'package:doctor_application/utils/toast.dart';
// import 'package:doctor_application/view/tracking/model/pickup_location_model.dart';
// import 'package:socket_io_client/socket_io_client.dart' as IO;
//
// class SocketController extends GetxController {
//   late IO.Socket socket;
//   RxBool isConnected = false.obs;
//   RxMap<String, dynamic> liveLocation = <String, dynamic>{}.obs;
//   RxMap<String, dynamic> deliveryResponse = <String, dynamic>{}.obs;
//   RxMap<String, dynamic> callState = <String, dynamic>{}.obs;
//   final pickUpModel = Rxn<PickupLocationModel>();
//   final Logger _logger = Logger();
//   RxBool isLoading = false.obs;
//   RxDouble latitude = 0.0.obs;
//   RxDouble longitude = 0.0.obs;
//
//   GoogleMapController? mapController;
//   Set<Marker> markers = {};
//   PolylinePoints polylinePoints = PolylinePoints();
//   List<LatLng> polylineCoordinates = [];
//   Set<Polyline> polyLines = {};
//   RxBool isPickUp = false.obs;
//   RxBool isDelivered = false.obs;
//   RxString userId = "".obs;
//   final otpCon = TextEditingController();
//
//   /// Audio Call
//   RTCPeerConnection? peerConnection;
//   MediaStream? localStream;
//   RxBool isCaller = false.obs;
//   RxBool inCall = false.obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     initSocket();
//   }
//
//   Future<void> initSocket() async {
//     socket = IO.io(
//       'https://foodsocket.56testing.club:5006',
//       IO.OptionBuilder().setTransports(['websocket']).enableReconnection().build(),
//     );
//
//     final id = await LocalStorage.getUserId();
//     userId.value = id;
//
//     if (userId.value != "") {
//       socket.onConnect((_) {
//         isConnected.value = true;
//         register(userId: userId.value);
//         _logger.i('✅ Socket Connected With: ${userId.value}');
//       });
//
//       socket.onDisconnect((_) {
//         isConnected.value = false;
//         _logger.e('❌ Socket Disconnected');
//       });
//
//       socket.onError((data) => _logger.e('❌ Socket Error: $data'));
//
//       socket.on('new_delivery_request', (data) {
//         polyLines.clear();
//         markers.clear();
//         polylineCoordinates.clear();
//         pickUpModel.value = PickupLocationModel.fromJson(data);
//         Get.defaultDialog(
//           title: "New Order",
//           titleStyle: const TextStyle(fontWeight: FontWeight.bold),
//           barrierDismissible: false,
//           middleText: pickUpModel.value?.orderId ?? "",
//           content: Column(
//             children: [
//               Text("Order Id: ${pickUpModel.value?.orderId}"),
//               const SizedBox(height: 5),
//               Text(
//                   "${pickUpModel.value?.pickupLocation.buildingNumber}, ${pickUpModel.value?.pickupLocation.address}, ${pickUpModel.value?.pickupLocation.pincode}"),
//               const SizedBox(height: 5),
//               Text("Distance: ${pickUpModel.value?.pickupLocation.district}"),
//             ],
//           ),
//           buttonColor: AppColors.green,
//           confirmTextColor: Colors.white,
//           cancelTextColor: AppColors.red,
//           cancel: GestureDetector(
//             onTap: () {
//               socket.emit("delivery_response",
//                   {"delivery_id": userId.value, "order_id": pickUpModel.value?.orderId ?? "", "status": "rejected"});
//               Get.back();
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8),
//                 color: AppColors.red,
//               ),
//               child: const Text("Reject", style: TextStyle(color: AppColors.white)),
//             ),
//           ),
//           confirm: GestureDetector(
//             onTap: () {
//               socket.emit("delivery_response",
//                   {"delivery_id": userId.value, "order_id": pickUpModel.value?.orderId ?? "", "status": "accepted"});
//               startLocationUpdates(userId.value, pickUpModel.value?.orderId ?? "");
//               Get.back();
//               Get.toNamed(Routes.orderTracking);
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8),
//                 color: AppColors.green,
//               ),
//               child: const Text("Accept", style: TextStyle(color: AppColors.white)),
//             ),
//           ),
//           radius: 8,
//         );
//       });
//
//       socket.on("otp_error", (v) {
//         AppUtils.show(v["message"]);
//       });
//
//       socket.on("otp_verified_response", (v) {
//         if (v["status"]) {
//           Get.back();
//           if (isPickUp.value) {
//             orderDelivered();
//           } else {
//             pickUpOrder();
//           }
//           AppUtils.show(v["message"]);
//         } else {
//           AppUtils.show(v["message"]);
//         }
//       });
//
//       /// Audio Call handlers
//       socket.on('incoming_call', (data) async {
//         _logger.i('📞 Incoming call: $data');
//         await _createPeerConnection(data["fromUserId"]);
//         await peerConnection?.setRemoteDescription(RTCSessionDescription(data['offer']['sdp'], data['offer']['type']));
//         RTCSessionDescription answer = await peerConnection!.createAnswer();
//         await peerConnection!.setLocalDescription(answer);
//         socket.emit('answer_call', {
//           'toUserId': data['fromUserId'],
//           'answer': {'sdp': answer.sdp, 'type': answer.type},
//         });
//         inCall.value = true;
//       });
//
//       socket.on('call_answered', (data) async {
//         _logger.i('✅ Call answered: $data');
//         await peerConnection
//             ?.setRemoteDescription(RTCSessionDescription(data['answer']['sdp'], data['answer']['type']));
//         inCall.value = true;
//       });
//
//       socket.on('ice_candidate', (data) async {
//         _logger.i('🧊 Received ICE: $data');
//         if (peerConnection != null) {
//           final candidateData = data['candidate']['candidate'];
//           await peerConnection!.addCandidate(RTCIceCandidate(
//             candidateData['candidate'],
//             candidateData['sdpMid'],
//             candidateData['sdpMLineIndex'],
//           ));
//           // await peerConnection!.addCandidate(RTCIceCandidate(
//           //   data['candidate']['candidate'],
//           //   data['candidate']['sdpMid'],
//           //   data['candidate']['sdpMLineIndex'],
//           // ));
//         }
//       });
//
//       socket.on('call_hungup', (v) {
//         _logger.i('📴 Call hung up by remote');
//         hangUp(v["fromUserId"]);
//       });
//     }
//
//     socket.connect();
//   }
//
//   void register({required String userId}) => socket.emit('register', {"user_id": userId});
//
//   /// Audio Call Setup
//   Future<void> _createPeerConnection(String toUserId) async {
//     if (!await _requestMicPermission()) return;
//
//     Map<String, dynamic> config = {
//       'iceServers': [
//         {
//           'urls': [
//             "stun:103.186.185.139:3478",
//             "turn:103.186.185.139:3478?transport=tcp",
//           ],
//           'username': "webrtcbitspanindia",
//           'credential': "Champion@232333",
//         },
//       ],
//       // 'iceServers': [
//       //   {
//       //     'urls': [
//       //       'stun:stun1.l.google.com:19302',
//       //       'stun:stun2.l.google.com:19302',
//       //     ],
//       //   },
//       //   {'urls': 'turn:openrelay.metered.ca:80', 'username': 'openrelayproject', 'credential': 'openrelayproject'},
//       // ],
//       // 'sdpSemantics': 'unified-plan'
//     };
//
//     peerConnection = await createPeerConnection(config);
//
//     localStream = await navigator.mediaDevices.getUserMedia({'audio': true, 'video': false});
//     _logger.i('🎤 Local audio stream obtained, adding tracks.');
//
//     localStream?.getTracks().forEach((track) {
//       peerConnection?.addTrack(track, localStream!);
//       _logger.i('🎶 Track added: ${track.id}, kind: ${track.kind}');
//     });
//
//     peerConnection?.onTrack = (event) {
//       _logger.i('🎧 onTrack triggered: streams=${event.streams.length}, track kind=${event.track.kind}');
//       if (event.track.kind == 'audio') {
//         _logger.i('✅ Audio track received: ${event.track.id}');
//       }
//     };
//
//     peerConnection?.onIceCandidate = (candidate) {
//       if (candidate.candidate != null) {
//         _logger.i('📡 Sending ICE candidate: ${candidate.candidate}');
//         socket.emit('ice_candidate', {
//           'toUserId': toUserId,
//           'candidate': {
//             'candidate': candidate.candidate,
//             'sdpMid': candidate.sdpMid,
//             'sdpMLineIndex': candidate.sdpMLineIndex,
//           },
//         });
//       }
//     };
//   }
//
//   Future<bool> _requestMicPermission() async {
//     var status = await Permission.microphone.status;
//     if (!status.isGranted) {
//       status = await Permission.microphone.request();
//       if (!status.isGranted) {
//         Get.snackbar("Permission Denied", "Microphone permission is required for calling.");
//         return false;
//       }
//     }
//     return true;
//   }
//
//   generateOtp(String type) async {
//     socket.emit(
//       "send_otp",
//       {
//         "user_id": isPickUp.value ? pickUpModel.value?.customerId : pickUpModel.value?.sellerId,
//         "order_id": pickUpModel.value?.orderId,
//         "type": type
//       },
//     );
//   }
//
//   resendOtp() {
//     socket.emit(
//       "resend_otp",
//       {
//         "user_id": isPickUp.value ? pickUpModel.value?.customerId : pickUpModel.value?.sellerId,
//       },
//     );
//     _logger.i("resend_otp ${isPickUp.value ? pickUpModel.value?.customerId : pickUpModel.value?.sellerId}");
//   }
//
//   // Set Customer id
//   verifyOtp() async {
//     socket.emit(
//       "verify_otp",
//       {
//         "user_id": isPickUp.value ? pickUpModel.value?.customerId : pickUpModel.value?.sellerId,
//         "otp": otpCon.text,
//       },
//     );
//     otpCon.clear();
//   }
//
//   pickUpOrder() async {
//     final userId = await LocalStorage.getUserId();
//
//     socket.emit(
//       "order_picked",
//       {"order_id": pickUpModel.value?.orderId, "delivery_boy_id": userId},
//     );
//     isPickUp.value = true;
//     markers.clear();
//     polyLines.clear();
//     polylineCoordinates.clear();
//
//     markers.add(
//       Marker(
//         markerId: const MarkerId("Driver"),
//         position: LatLng(latitude.value, longitude.value),
//         icon: await BitmapDescriptor.asset(
//           const ImageConfiguration(size: Size(48, 48)),
//           AppImages.driver,
//         ),
//       ),
//     );
//     markers.add(
//       Marker(
//         markerId: const MarkerId("Delivery"),
//         position: LatLng(
//           pickUpModel.value?.deliveryLocation.lat ?? 0.0,
//           pickUpModel.value?.deliveryLocation.lng ?? 0.0,
//         ),
//         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
//       ),
//     );
//     update();
//   }
//
//   orderDelivered() async {
//     final userId = await LocalStorage.getUserId();
//
//     socket.emit(
//       "order_delivered",
//       {"order_id": pickUpModel.value?.orderId, "delivery_boy_id": userId},
//     );
//     isDelivered.value = true;
//     Get.back();
//     markers.clear();
//     polyLines.clear();
//     polylineCoordinates.clear();
//     peerConnection?.close();
//   }
//
//   Future<void> callUser(String toUserId) async {
//     isCaller.value = true;
//     await _createPeerConnection(toUserId);
//     RTCSessionDescription offer = await peerConnection!.createOffer();
//     await peerConnection!.setLocalDescription(offer);
//
//     socket.emit('call_user', {
//       'fromUserId': userId.value,
//       'toUserId': toUserId,
//       'offer': {'sdp': offer.sdp, 'type': offer.type},
//     });
//     _logger.i('📞 Outgoing call initiated to $toUserId');
//   }
//
//   Future<void> _requestPermission() async {
//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
//       await Geolocator.requestPermission();
//     }
//   }
//
//   Future<void> startLocationUpdates(String userId, String orderId) async {
//     isLoading.value = true;
//     await _requestPermission();
//
//     Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
//     latitude.value = position.latitude;
//     longitude.value = position.longitude;
//
//     markers.add(
//       Marker(
//         markerId: const MarkerId("PickUp"),
//         position: LatLng(
//           pickUpModel.value?.pickupLocation.lat ?? 0.0,
//           pickUpModel.value?.pickupLocation.lng ?? 0.0,
//         ),
//         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
//       ),
//     );
//
//     markers.add(
//       Marker(
//         markerId: const MarkerId("Driver"),
//         position: LatLng(latitude.value, longitude.value),
//         icon: await BitmapDescriptor.asset(
//           const ImageConfiguration(size: Size(48, 48)),
//           AppImages.driver,
//         ),
//       ),
//     );
//
//     Geolocator.getPositionStream(
//       locationSettings: const LocationSettings(
//         accuracy: LocationAccuracy.high,
//         distanceFilter: 1,
//       ),
//     ).listen((Position position) {
//       updateLocation(position: position, userId: userId, orderId: orderId);
//     });
//
//     isLoading.value = false;
//   }
//
//   Future<void> updateLocation({
//     required Position position,
//     required String orderId,
//     required String userId,
//   }) async {
//     latitude.value = position.latitude;
//     longitude.value = position.longitude;
//
//     socket.emit('update_location', {
//       "order_id": orderId,
//       "delivery_boy_id": userId,
//       "lat": position.latitude,
//       "lng": position.longitude,
//     });
//
//     await _drawPolylineAndMoveDriver();
//   }
//
//   Future<void> _drawPolylineAndMoveDriver() async {
//     polylineCoordinates.clear();
//
//     PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
//       googleApiKey: "AIzaSyAKgqAyTO5G0rIf8laUc5_gOaF16Qwjg2Y",
//       request: PolylineRequest(
//         origin: PointLatLng(latitude.value, longitude.value),
//         destination: PointLatLng(
//           isPickUp.value
//               ? pickUpModel.value?.deliveryLocation.lat ?? 0.0
//               : pickUpModel.value?.pickupLocation.lat ?? 0.0,
//           isPickUp.value
//               ? pickUpModel.value?.deliveryLocation.lng ?? 0.0
//               : pickUpModel.value?.pickupLocation.lng ?? 0.0,
//         ),
//         mode: TravelMode.driving,
//       ),
//     );
//
//     if (result.points.isNotEmpty) {
//       polylineCoordinates = result.points
//           .map(
//             (point) => LatLng(point.latitude, point.longitude),
//           )
//           .toList();
//
//       polyLines.clear();
//       polyLines.add(
//         Polyline(
//           width: 5,
//           polylineId: const PolylineId("route"),
//           color: AppColors.primary,
//           points: polylineCoordinates,
//         ),
//       );
//
//       double rotation = 0;
//       LatLng currentLatLng = LatLng(latitude.value, longitude.value);
//
//       if (previousLatLng != null) {
//         rotation = calculateBearing(previousLatLng!, currentLatLng);
//       } else {
//         previousLatLng = currentLatLng;
//       }
//
//       await animateMarkerMovement(
//         previousLatLng!,
//         currentLatLng,
//         rotation,
//         const Duration(milliseconds: 500),
//       );
//
//       previousLatLng = currentLatLng;
//     }
//   }
//
//   Future<void> animateMarkerMovement(LatLng from, LatLng to, double rotation, Duration duration) async {
//     const int frameRate = 60;
//     final int totalFrames = (duration.inMilliseconds / (1000 / frameRate)).round();
//
//     for (int i = 0; i <= totalFrames; i++) {
//       double t = i / totalFrames;
//       double lat = from.latitude + (to.latitude - from.latitude) * t;
//       double lng = from.longitude + (to.longitude - from.longitude) * t;
//
//       markers.removeWhere((m) => m.markerId.value == "Driver");
//       markers.add(
//         Marker(
//           markerId: const MarkerId("Driver"),
//           position: LatLng(lat, lng),
//           rotation: rotation,
//           flat: true,
//           icon: await BitmapDescriptor.asset(
//             const ImageConfiguration(size: Size(48, 48)),
//             AppImages.driver,
//           ),
//         ),
//       );
//
//       if (mapController != null) {
//         try {
//           await mapController!.animateCamera(
//             CameraUpdate.newLatLng(LatLng(lat, lng)),
//           );
//         } catch (e) {
//           _logger.e('🚨 animateCamera error: $e');
//         }
//       }
//       update();
//       await Future.delayed(Duration(milliseconds: (1000 / frameRate).round()));
//     }
//   }
//
//   void hangUp(String toUserId, {bool? isCall}) async {
//     if (isCall ?? false) socket.emit('hangup_call', {'fromUserId': userId.value, 'toUserId': toUserId});
//     await peerConnection?.close();
//     peerConnection = null;
//     localStream?.getTracks().forEach((track) => track.stop());
//     localStream = null;
//     inCall.value = false;
//     Get.back();
//   }
//
//   LatLng? previousLatLng;
//
//   double calculateBearing(LatLng start, LatLng end) {
//     double lat1 = start.latitude * (pi / 180);
//     double lon1 = start.longitude * (pi / 180);
//     double lat2 = end.latitude * (pi / 180);
//     double lon2 = end.longitude * (pi / 180);
//
//     double dLon = lon2 - lon1;
//     double y = sin(dLon) * cos(lat2);
//     double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);
//     double bearing = atan2(y, x);
//     bearing = bearing * (180 / pi);
//     bearing = (bearing + 360) % 360;
//     return bearing;
//   }
//
//   @override
//   void onClose() {
//     socket.dispose();
//     super.onClose();
//   }
// }
