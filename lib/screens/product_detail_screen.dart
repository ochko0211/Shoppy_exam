import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/models/product_model.dart';
import 'package:shop_app/providers/globalProvider.dart';
import 'package:shop_app/widgets/Comments.dart';

// ignore: camel_case_types
class Product_detail extends StatelessWidget {
  final ProductModel product;
  const Product_detail(this.product, {super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<Global_provider>(
      builder: (context, provider, child) {
        provider.productCommentss(product.id.toString());
        return Scaffold(
          appBar: AppBar(backgroundColor: Color(0xFF8E24AA)),
          body: Column(
            children: [
              Image.network(product.image!, height: 200),
              Text(
                product.title!,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(product.description!, style: const TextStyle(fontSize: 16)),
              Text(
                'PRICE: \$${product.price}',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              ProductComments(
                productId: product.id.toString(),
                addComment: (productId, comment) =>
                    provider.addComment(productId, comment),
                comments: provider.productComments,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: Color(0xFF8E24AA),
            onPressed: () {
              provider.addCartItem(product);
            },
            child: Icon(Icons.shopping_cart),
          ),
        );
      },
    );
  }
}
