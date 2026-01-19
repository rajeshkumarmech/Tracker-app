
import 'package:eventbooking/Core/Commonwidgets/Custombutton.dart';
import 'package:eventbooking/Core/Theme/texttheme.dart';
import 'package:eventbooking/Core/Utils/Navigator.dart';
import 'package:eventbooking/Model/OrderModel.dart';
import 'package:eventbooking/Presentation/View/LiveLocation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final List<Order> orders = [
    Order(
      id: 1,
      customer: "Rajesh",
      address: "123 MG Road, Chennai",
      deliveryAgent: "Suresh",
    ),
    Order(
      id: 2,
      customer: "Anita",
      address: "45 Park Street, Kolkata",
      deliveryAgent: "Ramesh",
    ),
    Order(
      id: 3,
      customer: "Karan",
      address: "78 Brigade Road, Bangalore",
      deliveryAgent: "Rahul",
    ),
  ];

  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  @override
  void initState() {
    super.initState();
    initNotifications();
    // Initialize all order statuses to "inTransit"
    for (var order in orders) {
      order.status = DeliveryStatus.inTransit;
    }
  }

  void initNotifications() {
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> showStatusNotification(Order order) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'delivery_channel',
          'Delivery Status',
          channelDescription: 'Notifications for delivery updates',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      order.id,
      'Order #${order.id} Status Update',
      'Status changed to ${order.status.name.toUpperCase()}',
      platformDetails,
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Orders"),
        backgroundColor: Colors.white,
        leading: Container(),
        actions: [
          IconButton(
            onPressed: () {
              AppNavigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back_ios_new),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, i) {
              final order = orders[i];

              return Card(
                color: Colors.white,
                margin: EdgeInsets.symmetric(
                  horizontal: w * 0.04,
                  vertical: h * 0.01,
                ),
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(w * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order title
                      SupportText(
                        text: "Order #${order.id} - ${order.customer}",
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        fontType: FontType.poppins,
                      ),

                      SizedBox(height: h * 0.008),

                      // Address
                      SupportText(
                        text: "Address: ${order.address}",
                        fontSize: 15,
                        fontWeight: FontWeight.normal,
                        color: Colors.grey[800]!,
                        fontType: FontType.poppins,
                      ),

                      SizedBox(height: h * 0.005),

                      // Delivery Agent
                      SupportText(
                        text: "Delivery Agent: ${order.deliveryAgent}",
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.green[700]!,
                        fontType: FontType.poppins,
                      ),

                      SizedBox(height: h * 0.01),

                      // Dropdown for Delivery Status
                      DropdownButton<DeliveryStatus>(
                        value: order.status,
                        onChanged: (status) {
                          setState(() {
                            order.status = status!;
                          });
                          // Show notification
                          showStatusNotification(order);
                        },
                        items: DeliveryStatus.values.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(
                              status.name.toUpperCase(),
                              style: const TextStyle(color: Colors.black87),
                            ),
                          );
                        }).toList(),
                        dropdownColor: Colors.white,
                        iconEnabledColor: Colors.teal,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Floating buttons
          Positioned(
            bottom: h * 0.02,
            left: w * 0.04,
            right: w * 0.04,
            child: Row(
              children: [
                Spacer(),
                Expanded(
                  child: CustomButton(
                    text: "Track Location ",
                    height: h * 0.06,
                    width: w,
                    backgroundColor: Colors.orange,
                    fontSize: w * 0.04,
                    fontType: FontType.poppins,
                    onTap: () {
                      AppNavigator.push(context, LiveLocationMapScreen());
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: Colors.grey[100],
    );
  }
}
