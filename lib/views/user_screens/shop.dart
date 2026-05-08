import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jms/helper/style.dart';
import 'package:jms/models/user_model.dart';
import 'package:jms/routes/app_routes.dart';
import 'package:provider/provider.dart';
import 'package:jms/view_models/auth/user_view_model.dart';
import 'package:carousel_slider/carousel_slider.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});
  static const String page_id = 'Shop';

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  late Future<List<Item>> futureProducts;
  late Future<List<BannerItem>> futureBanners;

  @override
  void initState() {
    super.initState();
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    final user = userViewModel.currentUser;
    futureProducts = userViewModel.fetchProducts(user?.referralCode ?? '');
    futureBanners = userViewModel.fetchBanners(user?.referralCode ?? '');
    if (kDebugMode) {
      print("USER REFEREL CODE ${user?.referralCode}");
    }
  }

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context);
    final user = userViewModel.currentUser;
    debugPrint("comapny image${user?.companyImg}");

    if (user == null) {
      return const Center(child: Text('No user data available'));
    }
    debugPrint(user.companyImg);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 45,
                height: 45,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.network(
                      '${user.companyImg}',
                      loadingBuilder: (BuildContext context, Widget child,
                          ImageChunkEvent? loadingProgress) {
                        if (loadingProgress == null) {
                          return child;
                        } else {
                          return Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        }
                      },
                      errorBuilder: (BuildContext context, Object error,
                          StackTrace? stackTrace) {
                        return Container(
                          color: Colors.grey.shade100,
                          child: const Icon(Icons.image_not_supported,
                              size: 20, color: Colors.grey),
                        );
                      },
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome to',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'regular',
                        color: Colors.grey,
                        letterSpacing: 0.3,
                      ),
                    ),
                    SizedBox(
                      height: 24,
                      child: AnimatedTextKit(
                        animatedTexts: [
                          TyperAnimatedText(
                            '${user.companyName}',
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontFamily: 'semi-bold',
                              color: appColor,
                              letterSpacing: 0.2,
                            ),
                            speed: const Duration(milliseconds: 200),
                          )
                        ],
                        repeatForever: true,
                        pause: const Duration(milliseconds: 1000),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            futureProducts =
                userViewModel.fetchProducts(user.referralCode ?? '');
            futureBanners = userViewModel.fetchBanners(user.referralCode ?? '');
          });
        },
        child: _buildBody(user),
      ),
    );
  }

  Widget _buildBody(User? user) {
    if (user == null) {
      return const Center(child: Text('No user data available'));
    }
    return SafeArea(
      top: false,
      bottom: true,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSlider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 28, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedTextKit(
                    animatedTexts: [
                      TyperAnimatedText(
                        "Products",
                        textStyle: const TextStyle(
                          fontSize: 26,
                          fontFamily: 'semi-bold',
                          color: Colors.black,
                          letterSpacing: 0.3,
                        ),
                        speed: const Duration(milliseconds: 150),
                      ),
                    ],
                    pause: const Duration(milliseconds: 500),
                  ),
                  const SizedBox(height: 20),
                  FutureBuilder<List<Item>>(
                    future: futureProducts,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        if (kDebugMode) {
                          print('Error: ${snapshot.error}');
                        }
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                            child: Text('No products available'));
                      } else {
                        final products = snapshot.data!;
                        return GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.88,
                          children: List.generate(products.length, (index) {
                            return _buildSingleProduct(products[index]);
                          }),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration searchBox() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintText: 'Search for products',
      filled: true,
      fillColor: Colors.white,
      border: searchBorder(),
      focusedBorder: searchBorder(),
      enabledBorder: searchBorder(),
    );
  }

  OutlineInputBorder searchBorder() {
    return const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide:
            BorderSide(color: Color.fromARGB(255, 224, 239, 250), width: 1));
  }

  List<BannerItem> localBanners = [
    BannerItem(
        name: 'Avocado 5% OFF',
        banner_img: 'assets/images/avocado.png',
        status: "0"),
    BannerItem(
        name: 'Free delivery every purchase',
        banner_img: 'assets/images/grapes.png',
        status: "0"),
    BannerItem(
        name: 'Free lettuce on every purchase',
        banner_img: 'assets/images/kale.png',
        status: "1"),
    BannerItem(
        name: '12% OFF on Mango',
        banner_img: 'assets/images/mango.png',
        status: "0"),
  ];

  Widget _buildSlider() {
    return FutureBuilder<List<BannerItem>>(
      future: futureBanners,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          if (kDebugMode) {
            print('Error: ${snapshot.error}');
          }
          return _buildLocalBannerSlider(localBanners);
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildLocalBannerSlider(localBanners);
        } else {
          final banners = snapshot.data!;
          return _buildNetworkBannerSlider(banners);
        }
      },
    );
  }

  Widget _buildNetworkBannerSlider(List<BannerItem> banners) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: SizedBox(
        width: double.infinity,
        height: 220,
        child: CarouselSlider.builder(
          itemCount: banners.length,
          options: CarouselOptions(
            autoPlay: true,
            autoPlayCurve: Curves.easeInOut,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 900),
            enlargeCenterPage: true,
            enlargeStrategy: CenterPageEnlargeStrategy.scale,
            viewportFraction: 0.85,
            scrollPhysics: const BouncingScrollPhysics(),
          ),
          itemBuilder: (context, index, realIndex) {
            final banner = banners[index];
            return AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    spreadRadius: 0,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      banner.banner_img,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.error,
                            color: Colors.grey, size: 32),
                      ),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.4),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLocalBannerSlider(List<BannerItem> localBanners) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: SizedBox(
        width: double.infinity,
        height: 220,
        child: CarouselSlider(
          options: CarouselOptions(
            autoPlay: true,
            enlargeCenterPage: false,
            viewportFraction: 0.9,
            enlargeStrategy: CenterPageEnlargeStrategy.height,
          ),
          items: localBanners.map((banner) {
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.grey.shade100,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    spreadRadius: 0,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: SizedBox(
                  height: 140,
                  width: 140,
                  child: Image.asset(
                    banner.banner_img,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSingleProduct(Item product) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.productDetailPage,
          arguments: {
            'itemImage': product.itemImg,
            'itemName': product.name,
            'itemPrice': product.salePrice,
            'id': product.id,
          },
        );
      },
      borderRadius: BorderRadius.circular(16),
      splashColor: appColor.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              spreadRadius: 0,
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              spreadRadius: 0,
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 11, 11, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Container with Badge
                Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 88,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey.shade50,
                        border: Border.all(
                          color: Colors.grey.shade100,
                          width: 0.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          product.itemImg,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            color: Colors.grey.shade100,
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey.shade400,
                              size: 28,
                            ),
                          ),
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: SizedBox(
                                width: 26,
                                height: 26,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    appColor.withValues(alpha: 0.6),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                // Product Name & Price
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        product.name,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontFamily: 'medium',
                          color: Colors.grey.shade900,
                          height: 1.35,
                          letterSpacing: 0.1,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            "Rs. ",
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'regular',
                              color: Colors.grey.shade600,
                              letterSpacing: 0.1,
                            ),
                          ),
                          Text(
                            "${product.salePrice}",
                            style: const TextStyle(
                              fontSize: 14,
                              fontFamily: 'semi-bold',
                              color: appColor,
                              letterSpacing: 0.25,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
