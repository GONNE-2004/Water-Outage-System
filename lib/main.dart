import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAOi2Yt4BhMhj6DQQJlX39AjqkNPnPg5WE", 
        appId: "1:129452346457:android:bed3b3ae2484666020b548",
        messagingSenderId: "129452346457", 
        projectId: "hachathon-watertracker",
      ),
    );
  } catch (e) {
    debugPrint("Firebase connection: $e");
  }
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: WaterTrackerPage()));
}

class WaterTrackerPage extends StatefulWidget {
  const WaterTrackerPage({super.key});
  @override
  State<WaterTrackerPage> createState() => _WaterTrackerPageState();
}

class _WaterTrackerPageState extends State<WaterTrackerPage> {
  final String areaId = "Kigali_Sector_1";
  String currentUserId = "User_A";
  String gpsStatus = "Awaiting Satellite Sync...";

  // REPORT OUTAGE: Requires 2 unique users to turn the screen RED
  Future<void> _reportNoWater() async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Syncing Location...")));
    try {
      Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high)
      );
      
      setState(() {
        gpsStatus = "Lat: ${pos.latitude.toStringAsFixed(4)}\nLng: ${pos.longitude.toStringAsFixed(4)}";
      });

      DocumentReference docRef = FirebaseFirestore.instance.collection('water_status').doc(areaId);
      
      await docRef.collection('reports').doc(currentUserId).set({
        'timestamp': FieldValue.serverTimestamp(),
        'lat': pos.latitude,
        'lng': pos.longitude,
      });

      var reports = await docRef.collection('reports').get();
      int count = reports.docs.length;
      
      await docRef.set({
        'no_water_count': count, 
        'status': count >= 2 ? 'RED' : 'GREEN'
      }, SetOptions(merge: true));

    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("GPS Error: $e")));
    }
  }

  // REPORT RESTORATION: Requires 2 unique users to turn the screen BLUE again
  Future<void> _reportWaterBack() async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Verifying Restoration...")));
    try {
      DocumentReference docRef = FirebaseFirestore.instance.collection('water_status').doc(areaId);
      
      await docRef.collection('resolutions').doc(currentUserId).set({
        'timestamp': FieldValue.serverTimestamp(),
      });

      var resolutions = await docRef.collection('resolutions').get();
      int resCount = resolutions.docs.length;

      if (resCount >= 2) {
        var reports = await docRef.collection('reports').get();
        for (var doc in reports.docs) { await doc.reference.delete(); }
        for (var doc in resolutions.docs) { await doc.reference.delete(); }

        await docRef.update({'no_water_count': 0, 'status': 'GREEN'});
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Verification noted. Need ${2 - resCount} more user."))
          );
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('water_status').doc(areaId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        var data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        bool isRed = data['status'] == 'RED';
        int count = data['no_water_count'] ?? 0;

        return Scaffold(
          backgroundColor: isRed ? const Color(0xFFB71C1C) : const Color(0xFF0D47A1),
          appBar: AppBar(
            title: Text("Kigali Node: $currentUserId"),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              PopupMenuButton<String>(
                onSelected: (val) => setState(() => currentUserId = val),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: "User_A", child: Text("Login: User A")),
                  PopupMenuItem(value: "User_B", child: Text("Login: User B")),
                  PopupMenuItem(value: "User_C", child: Text("Login: User C")),
                  PopupMenuItem(value: "User_D", child: Text("Login: User D")),
                ],
              )
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(30),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.white24, width: 2),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(Icons.satellite_alt, color: Colors.white70),
                          Text("ZONE: $areaId", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Icon(isRed ? Icons.location_off : Icons.location_on, size: 60, color: isRed ? Colors.orange : Colors.greenAccent),
                      const SizedBox(height: 10),
                      Text(gpsStatus, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 14, fontFamily: 'monospace')),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                Text(isRed ? "OUTAGE CONFIRMED" : "SUPPLY: STABLE", 
                  style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text("Verification: $count/2 Active Reports", 
                  style: const TextStyle(color: Colors.orange, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 60),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange, 
                    minimumSize: const Size(double.infinity, 65),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                  ),
                  onPressed: _reportNoWater, 
                  child: const Text("REPORT DRY TAP", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                if (isRed) ...[
                  const SizedBox(height: 15),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green, 
                      minimumSize: const Size(double.infinity, 65),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                    ),
                    onPressed: _reportWaterBack, 
                    child: const Text("WATER IS BACK", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ]
              ],
            ),
          ),
        );
      },
    );
  }
}