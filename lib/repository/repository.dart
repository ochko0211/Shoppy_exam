import 'package:shop_app/models/product_model.dart';
import 'package:shop_app/services/httpservices.dart';

class MyRepository {
  final HttpService httpService = HttpService();
  MyRepository();

  Future<List<ProductModel>?> fetchProductData() async {
    try {
      dynamic jsonData = await httpService.getData('products', null);
      return ProductModel.fromList(jsonData);
    } catch (e) {
      throw Exception('Error fetching product data');
    }
  }
}
