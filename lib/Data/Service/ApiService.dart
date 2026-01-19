import 'package:dio/dio.dart';
import 'package:eventbooking/Core/Utils/ApiUrl.dart';
import 'package:eventbooking/Model/UserModel.dart';

class UserorderApiService{
   final Dio _dio = Dio(); // Using Dio 

  // Example API (JSONPlaceholder users) in public Api
  

  Future<List<userorder>> fetchOrders() async {
    try {
      final response = await _dio.get(ApiUrl.baseUrl + ApiUrl.usersEndpoint);

      if (response.statusCode == 200) {
        List list = response.data;
        return list.map((e) => userorder.fromJson(e)).toList();
      } else {
        throw Exception("Failed to load orders");
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

}