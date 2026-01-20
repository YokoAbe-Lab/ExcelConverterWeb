package servlet;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

/**
 * Excel変換ツール：まずは「CSVを受け取れる」ことを最優先にしたServletです。
 * - URL: /convert
 * - 受け取り: multipart/form-data の file input（name="csvFile"）
 * - いまは変換しない：受け取ったファイル名・サイズ・先頭数行だけ返します
 */
@WebServlet("/convert")
@MultipartConfig(
        // 小さいファイルはメモリ、一定以上は一時ファイルに（Tomcatが管理）
        fileSizeThreshold = 1024 * 1024,        // 1MB
        maxFileSize = 50L * 1024 * 1024,        // 50MB
        maxRequestSize = 60L * 1024 * 1024     // 60MB
)
public class ExcelConvertServlet extends HttpServlet {

    /**
     * ブラウザで /convert を直接開いた時の表示（404をやめるための保険）
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");

        try (PrintWriter out = response.getWriter()) {
            out.println("<!DOCTYPE html>");
            out.println("<html><head><meta charset='UTF-8'><title>convert</title></head><body>");
            out.println("<h2>Excel変換ツール /convert</h2>");
            out.println("<p>このURLは、CSVアップロード(POST)の受け取り口です。</p>");
            out.println("<p>画面は <a href='excel-converter.jsp'>excel-converter.jsp</a> から開いてください。</p>");
            out.println("</body></html>");
        }
    }

    /**
     * CSVファイルを受け取る（ここが本命）
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 文字化け防止（multipartでも先に指定）
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");

        try (PrintWriter out = response.getWriter()) {
            // ★ input の name="csvFile" と合わせる
            Part filePart = request.getPart("csvFile");

            if (filePart == null || filePart.getSize() == 0) {
                out.println("<p style='color:red;'>CSVが選択されていません。</p>");
                out.println("<p><a href='excel-converter.jsp'>戻る</a></p>");
                return;
            }

            String submittedFileName = filePart.getSubmittedFileName();
            long size = filePart.getSize();

            out.println("<!DOCTYPE html>");
            out.println("<html><head><meta charset='UTF-8'><title>受け取りOK</title></head><body>");
            out.println("<h2>✅ CSVを受け取りました</h2>");
            out.println("<p>ファイル名：" + escapeHtml(submittedFileName) + "</p>");
            out.println("<p>サイズ：" + size + " bytes</p>");

            // 先頭数行を表示（大容量でも暴走しないように上限を決める）
            out.println("<h3>先頭10行プレビュー</h3>");
            out.println("<pre style='background:#f6f6ff; padding:12px; border-radius:10px;'>");

            try (InputStream is = filePart.getInputStream();
                 BufferedReader br = new BufferedReader(new InputStreamReader(is, StandardCharsets.UTF_8))) {

                for (int i = 1; i <= 10; i++) {
                    String line = br.readLine();
                    if (line == null) break;
                    out.println(escapeHtml(line));
                }
            }

            out.println("</pre>");
            out.println("<p>次はこのCSVを解析して、Excel出力に進みます。</p>");
            out.println("<p><a href='excel-converter.jsp'>戻る</a></p>");
            out.println("</body></html>");

        } catch (Exception ex) {
            // 例外が出ても、画面で原因を見える化（開発中の迷子防止）
            try (PrintWriter out = response.getWriter()) {
                out.println("<p style='color:red;'>エラー：" + escapeHtml(ex.toString()) + "</p>");
                out.println("<p><a href='excel-converter.jsp'>戻る</a></p>");
            }
        }
    }

    /**
     * 超ミニHTMLエスケープ（画面にそのまま出しても崩れないように）
     */
    private static String escapeHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
}
