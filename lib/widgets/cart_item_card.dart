import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:university_laba_app/models/menu_item.dart';

class CartItemCard extends StatelessWidget {
  final MenuItem item;
  final int amount;
  final VoidCallback increaseAmount;
  final VoidCallback decreaseAmount;

  const CartItemCard({
    super.key,
    required this.item,
    required this.amount,
    required this.increaseAmount,
    required this.decreaseAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color.fromRGBO(255, 255, 255, 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: item.previewImage,
                    fit: BoxFit.cover,
                    height: 164,
                    width: 128,
                  ),
                ),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${(item.price * amount).toStringAsFixed(2)} ₽',
                        style: TextStyle(fontSize: 16),
                      ),
                      SizedBox(height: 64),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: increaseAmount,
                            child: Icon(Icons.add),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                '$amount',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: decreaseAmount,
                            child: Icon(Icons.remove),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
