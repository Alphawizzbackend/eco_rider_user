import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:http/http.dart' as http;

import '../../Api services/api_services/apiConstants.dart';
import '../../Helper/Colors.dart';
import '../../Helper/extension.dart';
import '../../Helper/loadingwidget.dart';
import '../../Helper/responsive.dart';
import '../../Widget/responsive_layout.dart';
import '../../Model/faqModel.dart';
import '../auth/custumScreen.dart';

class FaqsScrr extends StatefulWidget {
  const FaqsScrr({Key? key}) : super(key: key);

  @override
  State<FaqsScrr> createState() => _FaqsScrrState();
}

class _FaqsScrrState extends State<FaqsScrr> with SafeSetState {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getprivecy();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            customdecorationFORScr(context, "FAQ"),
            ResponsiveFillCard(
              type: OverlayCardType.secondary,
              scrollable: false,
              child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "FAQ",
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppColors.blackTemp,
                            fontSize: 17),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: !isLoading && _failed
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.wifi_off,
                                      size: 40, color: AppColors.onSurfaceMuted),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'The questions could not be loaded.\nPlease check your connection.',
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: getprivecy,
                                    child: const Text('Try Again'),
                                  ),
                                ],
                              ),
                            )
                          : !isLoading && faqList.isEmpty
                          ? const Center(
                              child: Text(
                                'No FAQs Found',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                            )
                          : !isLoading
                          ? ListView.builder(
                              padding: const EdgeInsets.all(15),
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: faqTileDetails(
                                      question: faqList[index].title.trim(),
                                      answer: faqList[index].description,
                                      index: index + 1),
                                );
                              },
                              itemCount: faqList.length,
                            )
                          : Center(child: LoadingWidget2(context)),
                    ),
                  ],
                ),
            )
          ],
        ),
      ),
    );
  }

  int selected = -1;
  Widget faqTileDetails(
      {required String question, required String answer, required int index}) {
    return Column(
      children: [
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 1,
          child: Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppColors.whiteTemp),
            child: ListTile(
              onTap: () {
                setState(() {
                  if (selected == index) {
                    selected = -1;
                  } else {
                    selected = index;
                  }
                });
              },
              title: Text(
                question,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              trailing: Icon(selected == index
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down),
            ),
          ),
        ),
        selected == index
            ? Container(
                padding: EdgeInsets.all(10),
                margin: EdgeInsets.symmetric(horizontal: 5),
                color: AppColors.faqanswerColor.withOpacity(.3),
                width: double.infinity,
                child: faqAnswer(answer))
            : Container(),
      ],
    );
  }

  bool isLoading = false;
  FaqDataModel? faqDataModel;
  List<Faqllist> faqList = [];

  bool _failed = false;

  Future<void> getprivecy() async {
    setState(() {
      isLoading = true;
      _failed = false;
    });
    try {
      final response = await http.post(Uri.parse('${baseUrl}apifaqs'),
          body: {'audience': 'user'}).timeout(const Duration(seconds: 30));
      final reply = jsonDecode(response.body);
      if (response.statusCode != 200) throw const FormatException();
      final data = reply['data'];
      setState(() {
        // Driver questions belong to the driver app.
        faqList = reply['status'] == true && data is List && data.isNotEmpty
            ? FaqDataModel.fromJson(reply)
                .data
                .where((faq) => faq.audience.toLowerCase() != 'driver')
                .toList()
            : [];
      });
    } catch (_) {
      setState(() => _failed = true);
    } finally {
      // THIS ALWAYS RUNS → LOADER WILL ALWAYS STOP
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}

final _markup = RegExp(r'<[a-zA-Z/][^>]*>|&(#\d+|\w+);');

/// Answers are plain text; some older ones contain HTML. Neither shows tags,
/// and the line breaks of the plain ones stay.
Widget faqAnswer(String answer) {
  final text = answer.trim();
  return _markup.hasMatch(text) ? Html(data: text) : Text(text);
}
