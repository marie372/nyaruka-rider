import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/models.dart';
import 'api_service.dart';

/// Socket.IO client — manages real-time connection to backend
class SocketService {
  static const String _serverUrl = 'http://10.0.2.2:3000';

  static IO.Socket? _socket;
  static bool get isConnected => _socket?.connected ?? false;

  // ── Callbacks ─────────────────────────────────────────
  static Function(TripModel)? onTripAccepted;
  static Function(String)? onDriverArrived;
  static Function(String)? onTripStarted;
  static Function(String)? onTripCompleted;
  static Function(String, String?)? onTripCancelled;
  static Function(double lng, double lat)? onDriverLocationUpdate;
  static Function(MessageModel)? onMessageReceived;
  static Function(NotificationModel)? onNotificationReceived;
  static Function(Map<String, dynamic>)? onNewTripRequest; // for driver app

  // ── Connect ───────────────────────────────────────────
  static void connect() {
    if (_socket != null && _socket!.connected) return;

    _socket = IO.io(
      _serverUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setReconnectionDelay(2000)
          .setAuth({'token': ApiService.token})
          .build(),
    );

    _socket!.onConnect((_) {
      print('✅ Socket connected');
    });

    _socket!.onDisconnect((_) {
      print('❌ Socket disconnected');
    });

    _socket!.onConnectError((err) {
      print('Socket connection error: $err');
    });

    _registerEventListeners();
  }

  // ── Disconnect ────────────────────────────────────────
  static void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  // ── Subscribe to a trip's location updates ────────────
  static void subscribeToTrip(String tripId) {
    _socket?.emit('trip:subscribe', {'tripId': tripId});
    _socket?.emit('chat:join', {'tripId': tripId});
  }

  static void unsubscribeFromTrip(String tripId) {
    _socket?.emit('trip:unsubscribe', {'tripId': tripId});
    _socket?.emit('chat:leave', {'tripId': tripId});
  }

  // ── Send chat message ─────────────────────────────────
  static void sendMessage({
    required String tripId,
    required String senderId,
    required String text,
  }) {
    _socket?.emit('message:send', {
      'tripId':   tripId,
      'senderId': senderId,
      'text':     text,
    });
  }

  // ── Mark messages as read ─────────────────────────────
  static void markMessagesRead(String tripId, String userId) {
    _socket?.emit('message:read', {'tripId': tripId, 'userId': userId});
  }

  // ── Cancel trip ───────────────────────────────────────
  static void cancelTrip(String tripId, {String? reason}) {
    _socket?.emit('trip:cancel', {
      'tripId': tripId,
      'reason': reason ?? 'Cancelled by client',
    });
  }

  // ── Driver: update location (every 3s) ────────────────
  static void updateLocation({
    required String driverUserId,
    required double lng,
    required double lat,
    String? tripId,
  }) {
    _socket?.emit('location:update', {
      'driverUserId': driverUserId,
      'lng':          lng,
      'lat':          lat,
      if (tripId != null) 'tripId': tripId,
    });
  }

  // ── Driver: accept trip ───────────────────────────────
  static void acceptTrip(String tripId, String driverUserId) {
    _socket?.emit('trip:accept', {
      'tripId':       tripId,
      'driverUserId': driverUserId,
    });
  }

  // ── Driver: mark arrived ──────────────────────────────
  static void markDriverArrived(String tripId) {
    _socket?.emit('trip:driver_arrived', {'tripId': tripId});
  }

  // ── Driver: start trip ────────────────────────────────
  static void startTrip(String tripId) {
    _socket?.emit('trip:start', {'tripId': tripId});
  }

  // ── Driver: complete trip ─────────────────────────────
  static void completeTrip(String tripId) {
    _socket?.emit('trip:complete', {'tripId': tripId});
  }

  // ── Register all event listeners ──────────────────────
  static void _registerEventListeners() {

    // Trip accepted by driver
    _socket?.on('trip:accepted', (data) {
      final trip = TripModel.fromJson(data['trip']);
      onTripAccepted?.call(trip);
    });

    // Driver arrived at pickup
    _socket?.on('trip:driver_arrived', (data) {
      onDriverArrived?.call(data['tripId']);
    });

    // Trip started
    _socket?.on('trip:started', (data) {
      onTripStarted?.call(data['tripId']);
    });

    // Trip completed
    _socket?.on('trip:completed', (data) {
      onTripCompleted?.call(data['tripId']);
    });

    // Trip cancelled
    _socket?.on('trip:cancelled', (data) {
      onTripCancelled?.call(data['tripId'], data['reason']);
    });

    // Driver location update
    _socket?.on('driver:location', (data) {
      final lng = double.tryParse(data['lng'].toString()) ?? 0;
      final lat = double.tryParse(data['lat'].toString()) ?? 0;
      onDriverLocationUpdate?.call(lng, lat);
    });

    // New chat message
    _socket?.on('message:receive', (data) {
      final msg = MessageModel.fromJson(data);
      onMessageReceived?.call(msg);
    });

    // New in-app notification
    _socket?.on('notification:new', (data) {
      final notif = NotificationModel.fromJson(data);
      onNotificationReceived?.call(notif);
    });

    // New trip request (driver side)
    _socket?.on('trip:new_request', (data) {
      onNewTripRequest?.call(Map<String, dynamic>.from(data));
    });

    // Trip request cancelled (another driver accepted)
    _socket?.on('trip:request_cancelled', (data) {
      print('Trip request cancelled: ${data['tripId']}');
    });
  }
}