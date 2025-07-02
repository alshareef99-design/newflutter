import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_html_table/flutter_html_table.dart';

class HtmlViewerPage extends StatelessWidget {
  final String html;
  const HtmlViewerPage({super.key, required this.html});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("الخدمات المتاحة"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 2,
              child: Html(
                data: html,
                extensions: const [TableHtmlExtension()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
