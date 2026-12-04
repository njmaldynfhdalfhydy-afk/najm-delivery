import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // المكتبة الأساسية
import 'package:cloud_firestore/cloud_firestore.dart'; // مكتبة قاعدة البيانات

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ضروري جداً قبل السحاب
  await Firebase.initializeApp(); // تشغيل الربط مع جوجل
  
  runApp(MaterialApp(
    home: NajmDeliveryHome(),
    debugShowCheckedModeBanner: false,
    theme: ThemeData(primarySwatch: Colors.orange),
  ));
}

// بيانات المطاعم والوجبات
class Meal {
  final String name; double price;
  Meal({required this.name, required this.price});
}

class Restaurant {
  final String name, location;
  final List<Meal> menu;
  Restaurant({required this.name, required this.location, required this.menu});
}

class NajmDeliveryHome extends StatefulWidget {
  @override
  _NajmDeliveryHomeState createState() => _NajmDeliveryHomeState();
}

class _NajmDeliveryHomeState extends State<NajmDeliveryHome> {
  // التصنيفات مع تصحيح اسم الأيقونة
  List<Map<String, dynamic>> categories = [
    {"name": "مطاعم", "icon": Icons.restaurant},
    {"name": "سوبر ماركت", "icon": Icons.shopping_cart},
    {"name": "خضروات", "icon": Icons.agriculture}, // تم تصحيح الأيقونة هنا
    {"name": "صيدلية", "icon": Icons.medical_services},
  ];

  List<Restaurant> nearMeRestaurants = [
    Restaurant(
      name: "مطعم السعيد الحديث",
      location: "جولة الحوض",
      menu: [Meal(name: "مندي دجاج", price: 4000), Meal(name: "عقدة لحم", price: 5500)],
    ),
    Restaurant(
      name: "مطعم رويال",
      location: "المسبح",
      menu: [Meal(name: "برجر ملكي", price: 3500), Meal(name: "بيتزا عائلية", price: 6000)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
        return Scaffold(
      appBar: AppBar(
        title: Text("نجم لتوصيل الطلبات"),
        centerTitle: true,
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: Icon(Icons.delivery_dining, color: Colors.white), 
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DriverLoginScreen()),
              );
            },
          ),
        ],
      ), // إغلاق الـ AppBar بشكل صحيح هنا
body: SingleChildScrollView(
        child: Column(
          children: [
            // قسم التصنيفات
            Container(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                reverse: true,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.orange[100],
                          child: Icon(categories[index]['icon'], color: Colors.orange),
                        ),
                        Text(categories[index]['name']),
                      ],
                    ),
                  );
                },
              ),
            ),
            // قائمة المطاعم

ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: nearMeRestaurants.length,
              itemBuilder: (context, index) {
                final res = nearMeRestaurants[index];
                return ListTile(
                  leading: Icon(Icons.store, color: Colors.orange),
                  title: Text(res.name),
                  subtitle: Text(res.location),
                  trailing: Icon(Icons.arrow_forward_ios, size: 15),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(
                      builder: (context) => MenuScreen(restaurant: res)
                    ));
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
class MenuScreen extends StatefulWidget {
  final Restaurant restaurant;
  MenuScreen({required this.restaurant});

  @override
  _MenuScreenState createState() => _MenuScreenState();
}
class _MenuScreenState extends State<MenuScreen> {
  // هذه هي القائمة التي ستحفظ الطلبات مؤقتاً في السلة
  List<Meal> cart = [];
TextEditingController noteController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("منيو ${widget.restaurant.name}"),
        backgroundColor: Colors.orange,
      ),
      body: ListView.builder(
        itemCount: widget.restaurant.menu.length,
        itemBuilder: (context, index) {
          final meal = widget.restaurant.menu[index];
          return ListTile(
            title: Text(meal.name, style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("${meal.price} ريال"),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () {
                setState(() {
                  cart.add(meal); // إضافة الوجبة للسلة
                });
ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("تم إضافة ${meal.name} للسلة"), duration: Duration(seconds: 1)),
                );
              },
              child: Text("طلب", style: TextStyle(color: Colors.white)),
            ),
          );
        },
      ),
      // زر السلة العائم الذي يظهر فقط عند وجود طلبات
      floatingActionButton: cart.isEmpty 
        ? null 
        : FloatingActionButton.extended(
            backgroundColor: Colors.green,
            onPressed: () => _showCartSummary(),
            label: Text("عرض السلة (${cart.length})"),
            icon: Icon(Icons.shopping_cart),
          ),
    );
  }

   void _showCartSummary() {
    double total = cart.fold(0, (sum, item) => sum + item.price);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20, right: 20, top: 20
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("قائمة طلباتك 🛒", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Divider(),
            ...cart.map((item) => ListTile(
              title: Text(item.name),
              trailing: Text("${item.price} ريال"),
            )).toList(),
            
            // حقل ملاحظات العميل الذي سيعمل الآن لأننا عرفنا الـ noteController
            TextField(
              controller: noteController,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: "أضف ملاحظة (مثلاً: بدون بسباس)...",

border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                prefixIcon: Icon(Icons.edit_note),
              ),
            ),
            
            SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("المجموع الإجمالي:", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("$total ريال", style: TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(height: 15),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange, 
                minimumSize: Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
              ),
              onPressed: () {
                Navigator.pop(context);
                _showTrackingStatus(); // تفعيل شاشة التتبع التي سنضعها تحت
              },
              child: Text("تأكيد الطلب والتتبع", style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
  // دالة نظام تتبع الطلب (Tracking)
  void _showTrackingStatus() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("تتبع طلبك 🚚", textAlign: TextAlign.center, style: TextStyle(color: Colors.orange)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatusStep("تم استلام طلبك في نظام نجم", Icons.check_circle, Colors.green),
            _buildStatusStep("المطعم بدأ في تحضير الوجبة", Icons.restaurant, Colors.orange),
            _buildStatusStep("المندوب يستعد للاستلام", Icons.delivery_dining, Colors.grey),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("موافق"))
        ],
      ),
    );
  }

  Widget _buildStatusStep(String title, IconData icon, Color color) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color, fontSize: 13)),
    );
  }
} // هذا القوس يغلق الكلاس - لا تحذفه
  class DriverLoginScreen extends StatelessWidget {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("دخول المناديب 🚚"),
        backgroundColor: Colors.black87,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delivery_dining, size: 100, color: Colors.orange),
            SizedBox(height: 20),
            Text("مرحباً بك في فريق نجم", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 30),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: "رقم الهاتف",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            SizedBox(height: 15),
            TextField(
              controller: passwordController,
              obscureText: true, // لإخفاء كلمة السر
              decoration: InputDecoration(
                labelText: "كلمة المرور",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),

SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: Size(double.infinity, 50),
              ),
              onPressed: () {
                // هنا سنضع لاحقاً كود التحقق من Firebase
                print("محاولة دخول المندوب: ${phoneController.text}");
              },
              child: Text("تسجيل الدخول", style: TextStyle(color: Colors.white, fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}


  
   
