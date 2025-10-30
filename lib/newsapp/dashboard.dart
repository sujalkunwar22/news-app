import 'package:flutter/material.dart';
import 'package:newsappp/api/newsapicall.dart';
import 'package:newsappp/core/static.dart';
import 'package:newsappp/model/newsapimodel.dart';
import 'package:newsappp/newsapp/detailpage.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {

  verticalCard(size, heading, date, actionbutton, String url, Articles article) {
    return GestureDetector(
      onTap: () {
        staticfile.clickedarticle = article;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => const DetailPage(), // Changed to DetailPage
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(left: 15, top: 15),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  height: 100,
                  width: 150,
                  decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(15)
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.error_outline, color: Colors.grey),
                        );
                      },
                    ),
                  ),
                ),
                const Positioned(
                  left: 50,
                  top: 25,
                  child: Icon(Icons.play_circle, color: Colors.white, size: 40),
                )
              ],
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: size.width / 2,
                  child: Text(
                    heading ?? 'No Title',
                    style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 20
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Container(
                      width: 100,
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(15)
                      ),
                      child: Center(
                        child: Text(
                          actionbutton ?? 'Unknown',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Container(
                      width: 120,
                      child: Text(
                        _formatDateTime(date),
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 12
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  horizontalCard(size, heading, date, String url) {
    return Stack(
      children: [
        Container(
          height: size.height / 5,
          width: size.width / 1.5,
          margin: const EdgeInsets.only(left: 10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.black26
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.error_outline, color: Colors.grey),
                );
              },
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          left: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: size.width / 1.8,
                child: Text(
                  heading ?? 'No Title',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                _formatDateTime(date),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.normal
                ),
              )
            ],
          ),
        ),
        const Positioned(
          right: 15,
          bottom: 15,
          child: Icon(Icons.play_circle, color: Colors.white, size: 30),
        )
      ],
    );
  }

  // Date formatting function
  String _formatDateTime(String? dateTimeString) {
    if (dateTimeString == null) return 'Unknown date';

    try {
      DateTime dateTime = DateTime.parse(dateTimeString);

      // Format: "MMM dd, yyyy • hh:mm a"
      String month = _getMonthAbbreviation(dateTime.month);
      String day = dateTime.day.toString();
      String year = dateTime.year.toString();
      String hour = dateTime.hour % 12 == 0 ? '12' : (dateTime.hour % 12).toString();
      String minute = dateTime.minute.toString().padLeft(2, '0');
      String period = dateTime.hour < 12 ? 'AM' : 'PM';

      return '$month $day, $year • $hour:$minute $period';
    } catch (e) {
      return 'Invalid date';
    }
  }

  // Function to get month abbreviation
  String _getMonthAbbreviation(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  Future<newsapi?>? _futurenewsapidata;

  @override
  void initState() {
    super.initState();
    apicall();
  }

  apicall() {
    _futurenewsapidata = newsapicall().getnewsapidata();
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 60),
          // Horizontal list future builder
          FutureBuilder(
            future: _futurenewsapidata,
            builder: (context, AsyncSnapshot<newsapi?> snapshot) {
              switch (snapshot.connectionState) {
                case ConnectionState.none:
                case ConnectionState.active:
                case ConnectionState.waiting:
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                case ConnectionState.done:
                  if (snapshot.hasData) {
                    newsapi? data = snapshot.data;
                    List<Articles>? articledata = data!.articles!;
                    return Container(
                      height: size.height / 5,
                      child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.zero,
                          itemCount: articledata.length,
                          itemBuilder: (BuildContext context, int index) {
                            return horizontalCard(
                              size,
                              articledata[index].title,
                              articledata[index].publishedAt,
                              articledata[index].urlToImage ?? '',
                            );
                          }
                      ),
                    );
                  } else {
                    return const Center(
                      child: Text('Failed to load news'),
                    );
                  }
              }
            },
          ),

          // Vertical list future builder
          FutureBuilder(
            future: _futurenewsapidata,
            builder: (context, AsyncSnapshot<newsapi?> snapshot) {
              switch (snapshot.connectionState) {
                case ConnectionState.none:
                case ConnectionState.active:
                case ConnectionState.waiting:
                  return const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                case ConnectionState.done:
                  if (snapshot.hasData) {
                    newsapi? data = snapshot.data;
                    List<Articles>? articledata = data!.articles!;
                    return Expanded(
                      child: ListView.builder(
                          scrollDirection: Axis.vertical,
                          padding: EdgeInsets.zero,
                          itemCount: articledata.length,
                          itemBuilder: (BuildContext context, int index) {
                            return verticalCard(
                              size,
                              articledata[index].title,
                              articledata[index].publishedAt,
                              articledata[index].source?.name,
                              articledata[index].urlToImage ?? '',
                              articledata[index],
                            );
                          }
                      ),
                    );
                  } else {
                    return const Expanded(
                      child: Center(
                        child: Text('Failed to load news'),
                      ),
                    );
                  }
              }
            },
          ),
        ],
      ),
    );
  }
}