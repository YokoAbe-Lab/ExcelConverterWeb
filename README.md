# ExcelConverterWeb

CSV / Excel のアップロード → 変換 → ダウンロードを行う Webツール（JSP + Servlet）

## できること
- CSV/Excel をアップロード
- 変換処理（サーブレットで処理）
- 画面：excel-converter.jsp / upload-csv.jsp / analysis.jsp / log-view.jsp

## フォルダ構成（重要）
- `src/main/java/servlet/`
  - `CsvUploadServlet.java`
  - `ExcelConvertServlet.java`
- `src/main/webapp/`
  - `excel-converter.jsp`
  - `upload-csv.jsp`
  - `analysis.jsp`
  - `log-view.jsp`
  - `style.css`
  - `WEB-INF/web.xml`

## 実行環境
- Tomcat 10.x
- Java 21（例：Adoptium 21）

## 起動方法（ざっくり）
1. Eclipseでプロジェクトをインポート
2. Tomcat 10 を設定
3. `excel-converter.jsp` を開いて動作確認

## メモ
- `build/` は Git 管理対象外（.gitignore 済み）
