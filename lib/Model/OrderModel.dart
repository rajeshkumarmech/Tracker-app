class Order {
  final int id;
  final String customer;
  final String address; 
  final String deliveryAgent;
  DeliveryStatus status;

  Order({
    required this.id,
    required this.customer,
    this.status = DeliveryStatus.pending, required this.address, required this.deliveryAgent,
  });
}
enum DeliveryStatus {
  pending,

  inTransit,
  delivered,
}