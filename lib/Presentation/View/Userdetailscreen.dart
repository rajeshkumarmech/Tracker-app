import 'package:eventbooking/Core/Commonwidgets/Custombutton.dart';
import 'package:eventbooking/Core/Theme/texttheme.dart';
import 'package:eventbooking/Core/Utils/Navigator.dart';
import 'package:eventbooking/Data/Service/ApiService.dart';
import 'package:eventbooking/Model/UserModel.dart';
import 'package:eventbooking/Presentation/View/Orderlistscreen.dart';
import 'package:flutter/material.dart';

class Userdetailscreen extends StatefulWidget {
  const Userdetailscreen({super.key});

  @override
  State<Userdetailscreen> createState() => _UserdetailscreenState();
}

class _UserdetailscreenState extends State<Userdetailscreen> {
  late Future<List<userorder>> ordersFuture;

  @override
  void initState() {
    super.initState();
    ordersFuture = UserorderApiService().fetchOrders();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(title: const Text("Users Details"), centerTitle: true),
      body: FutureBuilder<List<userorder>>(
        future: ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final orders = snapshot.data!;

          return Stack(
            children: [
              // List of orders
              ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.04,
                  vertical: height * 0.01,
                ),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];

                  return Container(
                    margin: EdgeInsets.only(bottom: height * 0.02),
                    width: width,
                    child: Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(width * 0.04),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(width * 0.04),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Order ID: ${order.id}",
                              style: TextStyle(
                                fontSize: width * 0.045,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: height * 0.015),
                            _infoRow(
                              icon: Icons.person,
                              label: "Customer",
                              value: order.name ?? "-",
                              width: width,
                            ),
                            SizedBox(height: height * 0.01),
                            _infoRow(
                              icon: Icons.location_on,
                              label: "Address",
                              value:
                                  "${order.address?.street}, ${order.address?.city} - ${order.address?.zipcode}",
                              width: width,
                            ),
                            SizedBox(height: height * 0.01),
                            _infoRow(
                              icon: Icons.delivery_dining,
                              label: "Delivery Agent",
                              value: order.company?.name ?? "Not Assigned",
                              width: width,
                              valueColor: Colors.green,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              //  buttons positioned at bottom
              Positioned(
                bottom: height * 0.02,
                right: width * 0.04,
                left: width * 0.04,
                child: Row(
                  children: [
                    Spacer(),
                    Expanded(
                      child: CustomButton(
                        text: "Order Status",
                        height: height * 0.06,
                        width: width,
                        backgroundColor: Colors.blue,
                        fontSize: width * 0.04,
                        fontType: FontType.poppins,
                        onTap: () {
                          AppNavigator.push(context, OrderListScreen());
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  _infoRow({
    required IconData icon,
    required String label,
    required String value,
    required double width,
    Color valueColor = Colors.black,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: width * 0.06, color: Colors.grey.shade600),
        SizedBox(width: width * 0.02),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(fontSize: width * 0.04, color: Colors.black),
              children: [
                TextSpan(
                  text: "$label: ",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(color: valueColor),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
