import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:newsappp/api/newsapicall.dart';
import 'package:newsappp/core/static.dart';
import 'package:newsappp/model/newsapimodel.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  // Function to format date and time
  String formatDateTime(String? dateTimeString) {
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

  // Function to format date only (without time)
  String formatDateOnly(String? dateTimeString) {
    if (dateTimeString == null) return 'Unknown date';

    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      String month = _getMonthAbbreviation(dateTime.month);
      String day = dateTime.day.toString();
      String year = dateTime.year.toString();

      return '$month $day, $year';
    } catch (e) {
      return 'Invalid date';
    }
  }

  // Share function using share_plus
  void _shareArticle() {
    final article = staticfile.clickedarticle;

    String shareText = '''
${article?.title ?? 'Check out this news!'}

${article?.description ?? ''}

Read more: ${article?.url ?? ''}

Published by: ${article?.author ?? 'Unknown author'} on ${formatDateOnly(article?.publishedAt)}
''';

    Share.share(
      shareText,
      subject: article?.title ?? 'Interesting News Article',
    );
  }

  verticalCard(size, heading, date, actionbutton, String url, Articles? article) {
    return GestureDetector(
      onTap: () {
        staticfile.clickedarticle = article;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => const DetailPage(),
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
                        formatDateTime(date),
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

  headerCard(size) {
    return Column(
      children: [
        Stack(
          children: [
            Image.network(
              staticfile.clickedarticle?.urlToImage ?? '',
              fit: BoxFit.fill,
              height: size.height / 3.5,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: size.height / 3.5,
                  color: Colors.grey[300],
                  child: const Icon(Icons.article, size: 50, color: Colors.grey),
                );
              },
            ),
            Container(
              color: Colors.black26,
              height: size.height / 3.5,
              width: size.width,
              child: const Icon(Icons.play_circle, size: 55, color: Colors.white),
            ),
            Positioned(
              left: 20,
              top: 15,
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 25),
              ),
            ),
            Positioned(
              right: 20,
              top: 15,
              child: GestureDetector(
                onTap: _shareArticle,
                child: const Icon(Icons.share, color: Colors.white, size: 25),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(15),
          child: Text(
            staticfile.clickedarticle?.title?.toUpperCase() ?? 'NO TITLE AVAILABLE',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                staticfile.clickedarticle?.author ?? 'Unknown Author',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Text(
                formatDateOnly(staticfile.clickedarticle?.publishedAt),
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(15),
          child: Text(
            staticfile.clickedarticle?.description ?? 'No description available',
            style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 14),
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const Divider(height: 20, thickness: 1),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          width: size.width,
          child: const Text(
            'Related News',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
      ],
    );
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
      body: Container(
        height: size.height,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 40),
              headerCard(size),
              FutureBuilder(
                future: _futurenewsapidata,
                builder: (context, AsyncSnapshot<newsapi?> snapshot) {
                  switch (snapshot.connectionState) {
                    case ConnectionState.none:
                    case ConnectionState.active:
                    case ConnectionState.waiting:
                      return const Center(child: CircularProgressIndicator());
                    case ConnectionState.done:
                      if (snapshot.hasData) {
                        newsapi? data = snapshot.data;
                        List<Articles>? articledata = data!.articles!;
                        return Container(
                          height: size.height / 1.4,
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
                            },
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
            ],
          ),
        ),
      ),
    );
  }
}