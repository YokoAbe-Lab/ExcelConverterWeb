package servlet;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import com.google.gson.Gson;

/**
 * CSV アップロードサーブレット
 * CSV ファイルを読み込んで logs テーブルに一括保存
 */
@WebServlet("/upload")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
    maxFileSize = 1024 * 1024 * 50,       // 50MB
    maxRequestSize = 1024 * 1024 * 100    // 100MB
)
public class CsvUploadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    // データベース接続情報
    private static final String DB_URL = "jdbc:mysql://localhost:3306/excel_converter?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Tokyo";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "mysql2026";  // ← あなたが設定したパスワードに変更してください
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        Map<String, Object> result = new HashMap<>();
        
        try {
            // ファイルを取得
            Part filePart = request.getPart("csvFile");
            
            if (filePart == null || filePart.getSize() == 0) {
                result.put("success", false);
                result.put("message", "ファイルが選択されていません");
                out.print(new Gson().toJson(result));
                return;
            }
            
            // ファイル名確認
            String fileName = getFileName(filePart);
            if (!fileName.toLowerCase().endsWith(".csv")) {
                result.put("success", false);
                result.put("message", "CSV ファイルを選択してください");
                out.print(new Gson().toJson(result));
                return;
            }
            
            // CSV を読み込み
            List<LogData> logDataList = parseCSV(filePart.getInputStream());
            
            if (logDataList.isEmpty()) {
                result.put("success", false);
                result.put("message", "有効なデータが見つかりませんでした");
                out.print(new Gson().toJson(result));
                return;
            }
            
            // DB に保存
            int savedCount = saveToDatabase(logDataList);
            
            result.put("success", true);
            result.put("count", savedCount);
            result.put("message", savedCount + " 件のデータを保存しました");
            
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "エラーが発生しました: " + e.getMessage());
        }
        
        out.print(new Gson().toJson(result));
        out.flush();
    }
    
    /**
     * ファイル名を取得
     */
    private String getFileName(Part part) {
        String contentDisposition = part.getHeader("content-disposition");
        String[] items = contentDisposition.split(";");
        for (String item : items) {
            if (item.trim().startsWith("filename")) {
                return item.substring(item.indexOf("=") + 2, item.length() - 1);
            }
        }
        return "";
    }
    
    /**
     * CSV を解析して LogData のリストに変換
     */
    private List<LogData> parseCSV(InputStream inputStream) throws IOException {
        List<LogData> logDataList = new ArrayList<>();
        
        try (BufferedReader br = new BufferedReader(new InputStreamReader(inputStream, "UTF-8"))) {
            String line;
            boolean isFirstLine = true;
            int lineNumber = 0;
            
            while ((line = br.readLine()) != null) {
                lineNumber++;
                
                // ヘッダー行をスキップ
                if (isFirstLine) {
                    isFirstLine = false;
                    continue;
                }
                
                // 空行をスキップ
                if (line.trim().isEmpty()) {
                    continue;
                }
                
                try {
                    LogData logData = parseLine(line);
                    if (logData != null) {
                        logDataList.add(logData);
                    }
                } catch (Exception e) {
                    System.err.println("行 " + lineNumber + " の解析エラー: " + e.getMessage());
                }
            }
        }
        
        return logDataList;
    }
    
    /**
     * CSV の1行を解析
     * フォーマット: timestamp,type,result,tracking_id,memo
     */
    private LogData parseLine(String line) throws Exception {
        // カンマで分割（簡易版）
        String[] fields = line.split(",", -1);
        
        if (fields.length < 5) {
            throw new Exception("カラム数が不足しています");
        }
        
        LogData logData = new LogData();
        
        // timestamp のパース
        String timestampStr = fields[0].trim();
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        logData.timestamp = new Timestamp(sdf.parse(timestampStr).getTime());
        
        // type
        logData.type = fields[1].trim();
        if (!logData.type.equals("UPLOAD") && !logData.type.equals("CONVERT") && !logData.type.equals("DOWNLOAD")) {
            throw new Exception("無効な type: " + logData.type);
        }
        
        // result
        logData.result = fields[2].trim();
        if (!logData.result.equals("OK") && !logData.result.equals("NG")) {
            throw new Exception("無効な result: " + logData.result);
        }
        
        // tracking_id
        logData.trackingId = fields[3].trim();
        
        // memo
        logData.memo = fields[4].trim();
        
        return logData;
    }
    
    /**
     * DB に一括保存
     */
    private int saveToDatabase(List<LogData> logDataList) throws SQLException {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int savedCount = 0;
        
        try {
            // MySQL ドライバをロード
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // DB 接続
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
            conn.setAutoCommit(false);  // トランザクション開始
            
            String sql = "INSERT INTO logs (timestamp, type, result, tracking_id, memo) VALUES (?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            
            for (LogData logData : logDataList) {
                pstmt.setTimestamp(1, logData.timestamp);
                pstmt.setString(2, logData.type);
                pstmt.setString(3, logData.result);
                pstmt.setString(4, logData.trackingId);
                pstmt.setString(5, logData.memo);
                pstmt.addBatch();
            }
            
            int[] results = pstmt.executeBatch();
            conn.commit();  // コミット
            
            for (int result : results) {
                if (result > 0) {
                    savedCount++;
                }
            }
            
        } catch (ClassNotFoundException e) {
            System.err.println("MySQL ドライバが見つかりません: " + e.getMessage());
            throw new SQLException("MySQL ドライバが見つかりません", e);
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();  // ロールバック
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            throw e;
        } finally {
            if (pstmt != null) {
                try { pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
            }
            if (conn != null) {
                try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
            }
        }
        
        return savedCount;
    }
    
    /**
     * ログデータを格納するクラス
     */
    private static class LogData {
        Timestamp timestamp;
        String type;
        String result;
        String trackingId;
        String memo;
    }
}
