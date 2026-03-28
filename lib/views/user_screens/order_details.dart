import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:jms/view_models/my_order_view_model.dart';
import 'package:jms/helper/snackbar_helper.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '/helper/style.dart' as style;
import '/views/user_screens/order.dart';

class OrderDetailPage extends StatefulWidget {
  final Order order;

  const OrderDetailPage({super.key, required this.order});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  // Placeholder for rider's live location (TODO: Replace with actual rider coords)
  LatLng get _destinationCoords {
    final lat = double.tryParse(widget.order.latitude.toString()) ?? 0.0;
    final lng = double.tryParse(widget.order.longitude.toString()) ?? 0.0;
    return LatLng(lat, lng);
  }

  // Sample from Karachi

  @override
  void initState() {
    super.initState();
    if (widget.order.status >= 3) {
      // Start periodic location polling for destination address
      final viewModel = Provider.of<MyOrderViewModel>(context, listen: false);
      viewModel.startRiderLocationPolling(int.parse(widget.order.orderId));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Show error snackbar if location error occurs
    final viewModel = Provider.of<MyOrderViewModel>(context);
    if (viewModel.errorMessage != null && viewModel.errorMessage!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showWarningSnackbar(context, viewModel.errorMessage!);
        }
      });
    }
  }

  @override
  void dispose() {
    // Stop location polling to prevent memory leaks
    if (widget.order.status >= 3) {
      final viewModel = Provider.of<MyOrderViewModel>(context, listen: false);
      viewModel.stopRiderLocationPolling();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: style.appColor),
        title: Text('Order ID: ${widget.order.orderId}'),
        centerTitle: false,
        titleTextStyle: style.pageTitle(),
      ),
      body: Consumer<MyOrderViewModel>(
        builder: (context, viewModel, _) {
          // Calculate distance when destination location updates
          if (viewModel.riderLocation != null) {
            viewModel.calculateDistance(_destinationCoords);
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _section('Order Date', widget.order.orderDate),
                _statusSection(),
                _destinationSection(viewModel),
                _costSection(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _section(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: style.bottomBorder(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _boldTitle(title),
          const SizedBox(height: 10),
          Text(content, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _statusSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: style.bottomBorder(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _boldTitle('Order Status'),
          const SizedBox(height: 10),
          Image.asset(getStatusImage(widget.order.status),
              height: 200, width: double.infinity),
          const SizedBox(height: 10),
          Text(getStatusMessage(widget.order.status),
              style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _destinationSection(MyOrderViewModel viewModel) {
    final riderLoc = viewModel.riderLocation;

    if (riderLoc == null) {
      String waitMessage = 'Fetching live location...';

      // Show context-specific messages based on order status
      if (widget.order.status == 1) {
        waitMessage = 'Order confirmed. Waiting for dispatch...';
      } else if (widget.order.status == 2) {
        waitMessage = 'Order processing...';
      } else if (widget.order.status == 3) {
        waitMessage = 'Rider assigned. Loading location...';
      }

      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Destination',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                )),
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    waitMessage,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final LatLng riderCoords = LatLng(
      riderLoc.riderLatitude,
      riderLoc.riderLongitude,
    );

    final LatLng? destinationCoords = (riderLoc.destinationLatitude != null &&
            riderLoc.destinationLongitude != null)
        ? LatLng(riderLoc.destinationLatitude!, riderLoc.destinationLongitude!)
        : null;

    print('🛵 Rider: ${riderCoords.latitude}, ${riderCoords.longitude}');
    if (destinationCoords != null) {
      print(
          '📍 Destination: ${destinationCoords.latitude}, ${destinationCoords.longitude}');
    } else {
      print('⚠️ Destination coordinates unavailable');
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: style.bottomBorder(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _boldTitle('Destination'),
          const SizedBox(height: 10),
          Text(
            riderLoc.address,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 15),
          if (viewModel.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                viewModel.errorMessage!,
                style: const TextStyle(
                  color: Colors.orange,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          if (destinationCoords != null)
            FutureBuilder<List<LatLng>>(
              future:
                  viewModel.fetchRoutePoints(riderCoords, destinationCoords),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return Text('Error fetching route: ${snapshot.error}');
                }

                final routePoints = snapshot.data ?? [];

                return Column(
                  children: [
                    SizedBox(
                      height: 250,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: riderCoords,
                          initialZoom: 14,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                            subdomains: const ['a', 'b', 'c'],
                            userAgentPackageName: 'com.jal.rider',
                          ),

                          // Markers
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: riderCoords,
                                width: 60,
                                height: 60,
                                child: const Icon(
                                  Icons.delivery_dining,
                                  color: Colors.red,
                                  size: 40,
                                ),
                              ),
                              Marker(
                                point: destinationCoords,
                                width: 60,
                                height: 60,
                                child: const Icon(
                                  Icons.location_pin,
                                  color: Colors.green,
                                  size: 40,
                                ),
                              ),
                            ],
                          ),

                          // Actual road-following route polyline
                          if (routePoints.isNotEmpty)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: routePoints,
                                  color: Colors.blue,
                                  strokeWidth: 4.0,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            )
          else
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Destination coordinates not available.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
        ],
      ),
    );
  }

  Widget _costSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: style.bottomBorder(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _boldTitle('Total Cost'),
          const SizedBox(height: 15),
          Text(
            'Rs.${widget.order.totalAmount}',
            style: const TextStyle(fontFamily: 'semi-bold', fontSize: 18),
          ),
          const SizedBox(height: 10),
          const Text(
            'You can check your order detail here. Thank you for ordering.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _boldTitle(String val) {
    return Text(
      val,
      style: const TextStyle(fontFamily: 'medium', fontSize: 16),
    );
  }

  String getStatusImage(int status) {
    switch (status) {
      case 0:
        return 'assets/images/1.gif';
      case 1:
        return 'assets/images/2.gif';
      case 2:
        return 'assets/images/3.gif';
      case 3:
        return 'assets/images/4.gif';
      case 4:
        return 'assets/images/5.gif';
      default:
        return 'assets/images/default.gif';
    }
  }

  String getStatusMessage(int status) {
    switch (status) {
      case 0:
        return 'Ordered';
      case 1:
        return 'Assigned';
      case 2:
        return 'Preparing';
      case 3:
        return 'Dispatched';
      case 4:
        return 'Delivered';
      default:
        return 'Unknown';
    }
  }
}
