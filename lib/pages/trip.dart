import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:my_new_app/authen/login.dart';
import 'package:my_new_app/config/config.dart';
import 'package:http/http.dart' as http;
import 'package:my_new_app/model/res/get_trip_res.dart';
import 'package:my_new_app/pages/detail_trip.dart';
import 'package:my_new_app/pages/profile.dart';

class TripsPages extends StatefulWidget {
  final int cid;
  const TripsPages({super.key, required this.cid});

  @override
  State<TripsPages> createState() => _TripsPagesState();
}

class _TripsPagesState extends State<TripsPages> {
  String url = "";
  late List<TripGetResponses> tripGetResponses;
  late List<TripGetResponses> tripZone;

  late Future<void> loadData;

  @override
  void initState() {
    super.initState();
    Configuration.getConfig().then((config) {
      url = config['apiEndpoint'];
    });
    loadData = loadDataAsync();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("รายการท่องเที่ยว"),
        automaticallyImplyLeading: false,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == "logout") {
                Navigator.of(context).popUntil((route) => route.isFirst);
              } else if (value == "profile") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(cid: widget.cid),
                  ),
                );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'profile',
                child: Text('ข้อมูลส่วนตัว'),
              ),
              PopupMenuItem<String>(
                value: 'logout',
                child: Text('ออกจากระบบ'),
              ),
            ],
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginPage()),
            );
          },
        ),
      ),

      // MAIN BODY
      body: Column(
        children: [
          // Horizontal filter buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: FilledButton(
                    onPressed: () {
                      loadDataAsync();
                    },
                    child: const Text("ทั้งหมด"),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: FilledButton(
                    onPressed: () => filZone("เอเชีย"),
                    child: const Text("เอเชีย"),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: FilledButton(
                    onPressed: () => filZone("ยุโรป"),
                    child: const Text("ยุโรป"),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: FilledButton(
                    onPressed: () => filZone("เอเชียตะวันออกเฉียงใต้"),
                    child: const Text("อาเซียน"),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: FilledButton(
                    onPressed: () => filZone("ประเทศไทย"),
                    child: const Text("ไทย"),
                  ),
                ),
              ],
            ),
          ),

          // Trip list
          Expanded(
            child: FutureBuilder(
              future: loadData,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }

                return ListView.builder(
                  itemCount: tripZone.length,
                  itemBuilder: (context, index) {
                    final trips = tripZone[index];
                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(trips.name,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 150,
                                  child: Image.network(trips.coverimage,
                                      fit: BoxFit.cover),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("ประเทศ ${trips.country}"),
                                      Text("ระยะเวลา ${trips.duration} วัน"),
                                      Text("ราคา ${trips.price} บาท"),
                                      const SizedBox(height: 8),
                                      FilledButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  DetailTripPage(
                                                idx: trips.idx,
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text("รายละเอียดเพิ่มเติม"),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> loadDataAsync() async {
    var config = await Configuration.getConfig();
    url = config['apiEndpoint'];

    var res = await http.get(Uri.parse('$url/trips'));
    log(res.body);
    setState(() {
      tripGetResponses = tripGetResponsesFromJson(res.body);
      tripZone = tripGetResponsesFromJson(res.body);
    });
  }

  Future<void> filZone(String zone) async {
    setState(() {
      tripZone =
          tripGetResponses.where((t) => t.destinationZone == zone).toList();
    });
  }
}
