<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.io.*" %>
<%@ page import="java.nio.file.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.*" %>
<%
    String LOG_BASE_PATH = "D:/pleiades/2025-12/workspace/ExcelConverterWeb/logs/";
    
    // ログファイル一覧を取得
    File logDir = new File(LOG_BASE_PATH);
    File[] logFiles = logDir.listFiles((dir, name) -> name.endsWith(".log"));
    
    // サンプルデータ（実際のログがない場合）
    List<Map<String, String>> sampleLogs = new ArrayList<>();
    Map<String, String> log1 = new HashMap<>();
    log1.put("timestamp", "2026-01-16 10:12:03");
    log1.put("category", "UPLOAD");
    log1.put("result", "OK");
    log1.put("trackingId", "T-20260116-001");
    log1.put("memo", "CSVなりゆき成功");
    sampleLogs.add(log1);
    
    Map<String, String> log2 = new HashMap<>();
    log2.put("timestamp", "2026-01-16 10:13:15");
    log2.put("category", "CONVERT");
    log2.put("result", "NG");
    log2.put("trackingId", "T-20260116-002");
    log2.put("memo", "変換失敗：ファイル形式エラー");
    sampleLogs.add(log2);
    
    Map<String, String> log3 = new HashMap<>();
    log3.put("timestamp", "2026-01-16 10:18:40");
    log3.put("category", "DOWNLOAD");
    log3.put("result", "OK");
    log3.put("trackingId", "T-20260116-003");
    log3.put("memo", "ダウンロード成功");
    sampleLogs.add(log3);
%>
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ログ管理 - ExcelConverterWeb</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <!-- ヘッダー（固定） -->
    <div class="header">
        <h1>ログ</h1>
        <p style="font-size: 0.8rem; margin-top: 0.2rem;">処理履歴の確認と後追いができます。ほぼリアルタイムで更新されます。</p>
    </div>

    <!-- サイドバー（固定） -->
    <div class="sidebar">
        <nav>
            <a href="index.html">← ホームへ戻る</a>
            <a href="log-view.jsp">📊 ログ管理</a>
            <a href="analysis.jsp">📈 分析</a>
            <a href="upload-csv.jsp">📁 CSV取込</a>
        </nav>
    </div>

    <!-- メインコンテンツ（スクロール可能） -->
    <div class="content">
        <div class="content-wrapper">
            
            <!-- 統計カード -->
            <div class="stats-grid">
                <div class="stat-card">
                    <h3>総件数</h3>
                    <div class="stat-value">10</div>
                </div>
                <div class="stat-card">
                    <h3>UPLOAD</h3>
                    <div class="stat-value">4</div>
                </div>
                <div class="stat-card">
                    <h3>CONVERT</h3>
                    <div class="stat-value">5</div>
                </div>
                <div class="stat-card">
                    <h3>DOWNLOAD</h3>
                    <div class="stat-value">3</div>
                </div>
                <div class="stat-card">
                    <h3>成功</h3>
                    <div class="stat-value">8</div>
                </div>
                <div class="stat-card">
                    <h3>失敗</h3>
                    <div class="stat-value">2</div>
                </div>
            </div>

            <!-- 詳細検索 -->
            <div class="search-card">
                <h3>🔍 詳細検索</h3>
                
                <div class="search-grid">
                    <!-- 追跡ID -->
                    <div class="control-group">
                        <label>追跡ID:</label>
                        <input type="text" id="searchId" placeholder="例: T-2026">
                    </div>
                    
                    <!-- 種別 -->
                    <div class="control-group">
                        <label>種別:</label>
                        <select id="searchCategory">
                            <option value="">すべて</option>
                            <option value="UPLOAD">UPLOAD</option>
                            <option value="CONVERT">CONVERT</option>
                            <option value="DOWNLOAD">DOWNLOAD</option>
                        </select>
                    </div>
                    
                    <!-- 結果 -->
                    <div class="control-group">
                        <label>結果:</label>
                        <select id="searchResult">
                            <option value="">すべて</option>
                            <option value="OK">成功</option>
                            <option value="NG">失敗</option>
                        </select>
                    </div>
                    
                    <!-- メモ -->
                    <div class="control-group">
                        <label>メモ:</label>
                        <input type="text" id="searchMemo" placeholder="キーワード検索">
                    </div>
                    
                    <!-- 期間（2列に跨る） -->
                    <div class="control-group full-width">
                        <label>期間:</label>
                        <div class="date-range">
                            <input type="date" id="searchDateFrom">
                            <span>〜</span>
                            <input type="date" id="searchDateTo">
                        </div>
                    </div>
                </div>
                
                <!-- ボタン -->
                <div class="button-group">
                    <button class="btn btn-primary" onclick="searchLogs()">🔍 検索</button>
                    <button class="btn btn-secondary" onclick="clearSearch()">📋 クリア</button>
                </div>
            </div>

            <!-- ログ一覧 -->
            <div class="logs-card">
                <h3>📋 ログ一覧</h3>
                <p style="font-size: 0.85rem; color: #64748B; margin-bottom: 0.5rem;">検索結果: 10件</p>
                
                <!-- 一括操作ボタン -->
                <div class="bulk-actions">
                    <button class="btn btn-danger" onclick="deleteLogs()">🗑️ 選択項目を削除</button>
                    <button class="btn btn-primary" onclick="exportCSV()">📥 CSV出力</button>
                </div>
                
                <!-- ログテーブル -->
                <div class="log-table-wrapper">
                    <table class="log-table">
                        <thead>
                            <tr>
                                <th><input type="checkbox" id="selectAll" onclick="toggleSelectAll()"></th>
                                <th>日時</th>
                                <th>種別</th>
                                <th>結果</th>
                                <th>追跡ID</th>
                                <th>メモ</th>
                                <th>操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <%
                            for (Map<String, String> log : sampleLogs) {
                                String resultClass = "OK".equals(log.get("result")) ? "info" : "error";
                            %>
                            <tr>
                                <td><input type="checkbox" class="log-checkbox"></td>
                                <td><%= log.get("timestamp") %></td>
                                <td><span class="log-level info"><%= log.get("category") %></span></td>
                                <td><span class="log-level <%= resultClass %>"><%= log.get("result") %></span></td>
                                <td><%= log.get("trackingId") %></td>
                                <td><%= log.get("memo") %></td>
                                <td>
                                    <div class="action-buttons-inline">
                                        <button class="btn btn-primary" onclick="viewDetail('<%= log.get("trackingId") %>')">詳細</button>
                                        <button class="btn btn-danger" onclick="deleteLog('<%= log.get("trackingId") %>')">削除</button>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                            <!-- さらに多くのデータを追加してスクロールをテスト -->
                            <% for (int i = 4; i <= 20; i++) { %>
                            <tr>
                                <td><input type="checkbox" class="log-checkbox"></td>
                                <td>2026-01-16 10:<%= String.format("%02d", i) %>:00</td>
                                <td><span class="log-level info">UPLOAD</span></td>
                                <td><span class="log-level info">OK</span></td>
                                <td>T-20260116-<%= String.format("%03d", i) %></td>
                                <td>テストデータ <%= i %></td>
                                <td>
                                    <div class="action-buttons-inline">
                                        <button class="btn btn-primary">詳細</button>
                                        <button class="btn btn-danger">削除</button>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- 下部の余白（スクロール確保用） -->
            <div style="height: 3rem;"></div>

        </div>
    </div>

    <script>
        function searchLogs() {
            alert('検索機能は実装中です');
        }

        function clearSearch() {
            document.getElementById('searchId').value = '';
            document.getElementById('searchCategory').value = '';
            document.getElementById('searchResult').value = '';
            document.getElementById('searchMemo').value = '';
            document.getElementById('searchDateFrom').value = '';
            document.getElementById('searchDateTo').value = '';
        }

        function toggleSelectAll() {
            const selectAll = document.getElementById('selectAll');
            const checkboxes = document.querySelectorAll('.log-checkbox');
            checkboxes.forEach(cb => cb.checked = selectAll.checked);
        }

        function deleteLogs() {
            const checkboxes = document.querySelectorAll('.log-checkbox:checked');
            if (checkboxes.length === 0) {
                alert('削除する項目を選択してください');
                return;
            }
            if (confirm(`${checkboxes.length}件のログを削除しますか？`)) {
                alert('削除機能は実装中です');
            }
        }

        function exportCSV() {
            alert('CSV出力機能は実装中です');
        }

        function viewDetail(trackingId) {
            alert('詳細表示: ' + trackingId);
        }

        function deleteLog(trackingId) {
            if (confirm('このログを削除しますか？')) {
                alert('削除: ' + trackingId);
            }
        }
    </script>
</body>
</html>
