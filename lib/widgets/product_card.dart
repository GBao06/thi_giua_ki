import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/helpers.dart';

/// Card dạng dọc để đặt trong lưới 2 cột:
/// ảnh ở trên, thông tin ở giữa, nút ở dưới cùng.
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onBuyNow;
  final VoidCallback onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onBuyNow,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero, // khoảng cách giữa các ô do GridView lo
      clipBehavior: Clip.antiAlias,
      // InkWell bọc cả card: bấm chỗ nào cũng onTap, riêng 2 nút bên dưới
      // tự xử lý sự kiện của nó nên không kích hoạt onTap của card.
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Chỉ dùng 1 ảnh chính (thumbnail) ở trang danh sách
              SizedBox(
                height: 120,
                width: double.infinity,
                child: Image.network(
                  product.thumbnail,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) =>
                      const Center(child: Icon(Icons.broken_image)),
                ),
              ),
              const SizedBox(height: 6),
              // Expanded: phần thông tin chiếm hết chỗ còn lại,
              // đẩy hàng nút xuống sát đáy card.
              Expanded(child: _buildInfo()),
              _buildButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 14),
            Text(
              ' ${product.rating.toStringAsFixed(1)}',
              style: const TextStyle(fontSize: 12),
            ),
            Expanded(
              child: Text(
                ' (${product.reviewCount} đánh giá)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        // Wrap để tự xuống dòng nếu màn hình hẹp
        Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '-${product.discountPercentage.round()}%',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
            Text(
              formatPrice(product.price),
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
        ),
        Text(
          formatPrice(product.discountedPrice),
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  // Card hẹp nên "Thêm vào giỏ" là nút icon, "Mua ngay" là nút chữ
  Widget _buildButtons() {
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: onBuyNow,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 36),
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white
              ),
              child: const Text('Mua ngay', style: TextStyle(fontSize: 13)),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 36,
            height: 36,
            child: OutlinedButton(
              onPressed: onAddToCart,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(36, 36),
              ),
              child: const Tooltip(
                message: 'Thêm vào giỏ',
                child: Icon(Icons.add_shopping_cart, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}