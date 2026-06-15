class ProductModel {
  dynamic id, price, image, name, description, category, rating, reviews;
  bool inStock;
  int stock;
  List<String> sizes;

  ProductModel({
    required this.id,
    required this.price,
    required this.name,
    required this.reviews,
    required this.description,
    required this.category,
    required this.rating,
    required this.image,
    this.inStock = true,
    this.stock = -1, // -1 = unknown / unlimited
    this.sizes = const [],
  });

  factory ProductModel.fromJson(Map<String, dynamic> product) {
    // Parse inStock — can be bool, int, or null
    bool parsedInStock = true;
    final rawStock = product['inStock'] ?? product['in_stock'] ?? product['stock'];
    if (rawStock is bool) {
      parsedInStock = rawStock;
    } else if (rawStock is int) {
      parsedInStock = rawStock > 0;
    } else if (rawStock is String) {
      parsedInStock = rawStock.toLowerCase() != 'false' && rawStock != '0';
    }

    // Parse stock quantity
    int parsedStockQty = -1;
    final rawQty = product['stock'] ?? product['quantity'] ?? product['stock_quantity'];
    if (rawQty is int) {
      parsedStockQty = rawQty;
    } else if (rawQty is String) {
      parsedStockQty = int.tryParse(rawQty) ?? -1;
    }

    // Parse sizes
    List<String> parsedSizes = [];
    final rawSizes = product['sizes'] ?? product['available_sizes'];
    if (rawSizes is List) {
      parsedSizes = rawSizes.map((e) => e.toString()).toList();
    }

    return ProductModel(
      id: product['id'],
      image: product['image'],
      reviews: product['reviews'],
      price: product['price'],
      name: product['name'],
      description: product['description'],
      category: product['category'],
      rating: product['rating'],
      inStock: parsedInStock,
      stock: parsedStockQty,
      sizes: parsedSizes,
    );
  }

  ProductModel fromJson(Map<String, dynamic> json) {
    return ProductModel.fromJson(json);
  }

  factory ProductModel.init() {
    return ProductModel(
      id: '',
      price: '',
      name: '',
      category: '',
      reviews: '',
      description: '',
      rating: '',
      image: '',
    );
  }

  fromJsonList(List<dynamic> jsonList) {
    List<ProductModel> data = [];
    for (var post in jsonList) {
      data.add(ProductModel.fromJson(post));
    }
    return data;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'price': price,
        'name': name,
        'reviews': reviews,
        'category': category,
        'description': description,
        'image': image,
        'inStock': inStock,
        'stock': stock,
        'sizes': sizes,
      };
}
