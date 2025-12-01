// lib/cubits/product_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../models/product.dart';
import '../services/dio_service.dart';

class ProductState {
  final bool loading;
  final List<Product> products;
  final String? error;
  ProductState({this.loading = false, this.products = const [], this.error});
}

class ProductCubit extends Cubit<ProductState> {
  ProductCubit() : super(ProductState());

  Future<void> fetchProducts() async {
    emit(ProductState(loading: true));
    try {
      final response = await DioService.dio.get('/products');
      if (response.statusCode == 200) {
        final body = response.data;
        final List list = body['products'] as List;
        final products = list.map((e) => Product.fromJson(e)).toList();
        emit(ProductState(loading: false, products: products));
      } else {
        emit(ProductState(loading: false, error: 'Failed to load products'));
      }
    } on DioException catch (e) {
      String errorMessage = 'Failed to load products';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      emit(ProductState(loading: false, error: errorMessage));
    } catch (e) {
      emit(ProductState(loading: false, error: e.toString()));
    }
  }
}
