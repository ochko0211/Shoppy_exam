import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:shop_app/models/Comments.dart';
import 'package:shop_app/models/product_model.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;

class Global_provider extends ChangeNotifier {
  List<ProductModel> products = [];
  List<ProductModel> cartItems = [];
  List<ProductModel> favoriteItems = [];
  int currentIdx = 0;

  User? firebaseUser;

  StreamSubscription? _cartSubscription;
  StreamSubscription? _favoriteSubscription;
  StreamSubscription<QuerySnapshot>? _productCommentSubscription;

  List<ProductComment> _productComments = [];
  List<ProductComment> get productComments => _productComments;

  Future<void> init() async {
    firebaseUser = FirebaseAuth.instance.currentUser;

    FirebaseUIAuth.configureProviders([EmailAuthProvider()]);

    FirebaseAuth.instance.userChanges().listen((user) {
      firebaseUser = user;
      if (firebaseUser != null) {
        _cartSubscription = FirebaseFirestore.instance
            .collection('users')
            .doc(firebaseUser!.uid)
            .collection('cartItems')
            .snapshots()
            .listen((snapshot) {
              cartItems = snapshot.docs
                  .map((doc) => ProductModel().fromJson(doc.data()))
                  .toList();
              notifyListeners();
            });

        _favoriteSubscription = FirebaseFirestore.instance
            .collection('users')
            .doc(firebaseUser!.uid)
            .collection('favorites')
            .snapshots()
            .listen((snapshot) {
              favoriteItems = snapshot.docs
                  .map((doc) => ProductModel().fromJson(doc.data()))
                  .toList();
              notifyListeners();
            });
      } else {
        cartItems = [];
        favoriteItems = [];
        _cartSubscription?.cancel();
        _favoriteSubscription?.cancel();
        _productCommentSubscription?.cancel();
      }
      notifyListeners();
    });
  }

  void productCommentss(String productId) {
    _productCommentSubscription?.cancel();

    _productCommentSubscription = FirebaseFirestore.instance
        .collection('products')
        .doc(productId)
        .collection('comments')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
          _productComments = snapshot.docs
              .map(
                (doc) => ProductComment(
                  productId: productId,
                  name: doc.data()['name'] ?? '',
                  comment: doc.data()['comment'] ?? '',
                ),
              )
              .toList();
          notifyListeners();
        });
  }

  // ------------------- AUTH -------------------
  Future<void> register(String email, String password) async {
    final newUser = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    firebaseUser = newUser.user;

    if (!firebaseUser!.emailVerified) {
      await firebaseUser!.sendEmailVerification();
    }

    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final user = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (!user.user!.emailVerified) {
      throw FirebaseAuthException(
        code: 'email-not-verified',
        message: 'Please verify your email',
      );
    }

    firebaseUser = user.user;
    notifyListeners();
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    firebaseUser = null;
    cartItems = [];
    favoriteItems = [];
    notifyListeners();
  }

  Future<void> forgotPassword(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  void setProducts(List<ProductModel> data) {
    products = data;
    notifyListeners();
  }

  //-------------COMMENT-------------------------------
  Future<DocumentReference> addComment(String productId, String comment) {
    if (firebaseUser == null) {
      throw Exception('Must be logged in');
    }

    return FirebaseFirestore.instance
        .collection('products')
        .doc(productId)
        .collection('comments')
        .add(<String, dynamic>{
          'userId': firebaseUser!.uid,
          'name': firebaseUser!.email!.contains('@')
              ? firebaseUser!.email!.split('@').first
              : firebaseUser!.email,
          'comment': comment,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
  }

  // ------------------- CART -------------------
  Future<void> addCartItem(ProductModel item) async {
    if (firebaseUser == null) throw Exception('Must be logged in');

    final cartRef = FirebaseFirestore.instance
        .collection('users')
        .doc(firebaseUser!.uid)
        .collection('cartItems')
        .doc(item.id.toString());

    if (cartItems.any((e) => e.id == item.id)) {
      final index = cartItems.indexWhere((e) => e.id == item.id);

      final updatedItem = cartItems[index].copyWith(
        count: cartItems[index].count + item.count,
      );
      await cartRef.update(updatedItem.toMap());
    } else {
      await cartRef.set(item.toMap());
    }

    notifyListeners();
  }

  Future<void> increaseCartItem(ProductModel item) async {
    await addCartItem(
      ProductModel(
        id: item.id,
        title: item.title,
        price: item.price,
        image: item.image,
        category: item.category,
        rating: item.rating,
        count: 1,
      ),
    );
  }

  Future<void> decreaseCartItem(ProductModel item) async {
    final index = cartItems.indexWhere((e) => e.id == item.id);
    if (index != -1) {
      if (cartItems[index].count > 1) {
        cartItems[index].count -= 1;
        final cartRef = FirebaseFirestore.instance
            .collection('users')
            .doc(firebaseUser!.uid)
            .collection('cartItems');

        final snapshot = await cartRef.where('id', isEqualTo: item.id).get();
        for (var doc in snapshot.docs) {
          await doc.reference.update(cartItems[index].toMap());
        }
        notifyListeners();
      } else {
        await removeCartItem(item);
      }
    }
  }

  Future<void> removeCartItem(ProductModel item) async {
    if (firebaseUser == null) return;

    final cartRef = FirebaseFirestore.instance
        .collection('users')
        .doc(firebaseUser!.uid)
        .collection('cartItems');

    final snapshot = await cartRef.where('id', isEqualTo: item.id).get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }

    cartItems.removeWhere((e) => e.id == item.id);
    notifyListeners();
  }

  // ------------------- FAVORITES -------------------
  Future<void> toggleFavorite(ProductModel item) async {
    if (firebaseUser == null) throw Exception('Нэвтрээгүй байна');

    final favRef = FirebaseFirestore.instance
        .collection('users')
        .doc(firebaseUser!.uid)
        .collection('favorites')
        .doc(item.id.toString());

    if (isFavorite(item.id!)) {
      await favRef.delete();
    } else {
      await favRef.set(item.toMap());
    }

    notifyListeners();
  }

  bool isFavorite(int id) => favoriteItems.any((item) => item.id == id);

  double get totalAmount =>
      cartItems.fold(0, (sum, item) => sum + (item.price! * item.count));

  void changeCurrentIdx(int idx) {
    currentIdx = idx;
    notifyListeners();
  }
}
