void downloadFileWeb({
  required String fileName,
  required String content,
  String mimeType = 'text/html',
}) {}

void printOrSavePdfWeb({
  required String htmlContent,
  required String title,
}) {}

void pickFileWeb({
  required void Function(String content, String fileName) onLoaded,
  String accept = '.csv,text/csv,text/plain',
}) {}
