import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lsc/Models/user_document.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/ui_provider.dart';

class UserDocumentsPage extends StatefulWidget {
  const UserDocumentsPage({super.key});

  @override
  _UserDocumentsPageState createState() => _UserDocumentsPageState();
}

class _UserDocumentsPageState extends State<UserDocumentsPage> {
  late Future<List<UserDocument>> _documentsFuture;

  @override
  void initState() {
    super.initState();
    _documentsFuture = OtherApis.getUserDocuments();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('document-library')),
        backgroundColor: customColors.secondary,
      ),
      body: FutureBuilder<List<UserDocument>>(
        future: _documentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text(
                    '${localizations.translate("globalError")}: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
                child: Text(localizations.translate("no_documents_found")));
          }

          final documents = snapshot.data!;
          return ListView.builder(
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final doc = documents[index];
              return ListTile(
                title: Text(doc.title ?? 'N/A'),
                subtitle: Text(doc.creation?.split(' ').first ?? ''),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          DocumentContentView(docName: doc.name),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class DocumentContentView extends StatelessWidget {
  final String docName;

  const DocumentContentView({super.key, required this.docName});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('view-document')),
        backgroundColor: customColors.secondary,
      ),
      body: FutureBuilder<UserDocumentContent>(
        future: OtherApis.getUserDocumentContent(docName),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text(
                    '${localizations.translate("globalError")}: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return Center(
                child: Text(localizations.translate("no_content_found")));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Html(data: snapshot.data!.content),
          );
        },
      ),
    );
  }
}
