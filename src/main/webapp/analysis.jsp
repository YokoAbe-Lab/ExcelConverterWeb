<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>分析 - Excel変換ツール</title>
<link rel="stylesheet" href="css/style.css">
<style>
/* 中央寄せ＋最大幅 */
.container {
  width: min(920px, calc(100% - 32px));
  margin: 0 auto;
}

/* トップ（紫背景） */
.top {
  background: #182233;
  border-bottom: 1px solid rgba(255,255,255,.10);
  padding: 18px 0 14px;
}
.top .title {
  margin: 0;
  font-size: 22px;
  font-weight: 700;
  color: #fff;
}
.top .subtitle {
  margin: 4px 0 0;
  font-size: 13px;
  color: #fff;
  opacity: .75;
}

/* 戻るリンク */
.back-link {
  display: inline-block;
  margin-top: 12px;
  color: #9b87f5;
  text-decoration: none;
  font-size: 14px;
}
.back-link:hover {
  text-decoration: underline;
}

/* メインコンテンツ */
.main {
  padding: 32px 0;
}

/* セクション */
.section {
  background: #fff;
  border-radius: 8px;
  padding: 24px;
  margin-bottom: 24px;
  box-shadow: 0 1px 3px rgba(0,0,0,.08);
}
.section-title {
  margin: 0 0 16px;
  font-size: 18px;
  font-weight: 600;
  color: #1a1a1a;
}

/* 統計カード */
.stats {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 16px;
  margin-bottom: 24px;
}
.stat-card {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: #fff;
  padding: 20px;
  border-radius: 8px;
  text-align: center;
}
.stat-label {
  font-size: 13px;
  opacity: .85;
  margin-bottom: 8px;
}
.stat-value {
  font-size: 32px;
  font-weight: 700;
  margin: 0;
}

/* テーブル */
.table-wrapper {
  overflow-x: auto;
}
table {
  width: 100%;
  border-collapse: collapse;
  font-size: 14px;
}
th, td {
  text-align: left;
  padding: 12px 16px;
  border-bottom: 1px solid #e5e7eb;
}
th {
  background: #f9fafb;
  font-weight: 600;
  color: #374151;
}
tr:hover {
  background: #f9fafb;
}

/* バッジ */
.badge {
  display: inline-block;
  padding: 4px 10px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 500;
}
.badge-primary {
  background: #ede9fe;
  color: #7c3aed;
}
.badge-success {
  background: #d1fae5;
  color: #059669;
}
.badge-warning {
  background: #fef3c7;
  color: #d97706;
}

/* チャートプレースホルダー */
.chart-placeholder {
  background: #f3f4f6;
  border: 2px dashed #d1d5db;
  border-radius: 8px;
  padding: 48px;
  text-align: center;
  color: #6b7280;
  font-size: 14px;
}

/* ボタン */
.btn {
  display: inline-block;
  padding: 10px 20px;
  border-radius: 6px;
  font-size: 14px;
  font-weight: 500;
  text-decoration: none;
  cursor: pointer;
  border: none;
  transition: all .2s;
}
.btn-primary {
  background: #9b87f5;
  color: #fff;
}
.btn-primary:hover {
  background: #7c3aed;
}
.btn-secondary {
  background: #e5e7eb;
  color: #374151;
}
.btn-secondary:hover {
  background: #d1d5db;
}
</style>
</head>
<body style="margin:0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; background: #f9fafb; color: #1a1a1a;">

<!-- トップバー -->
<div class="top">
  <div class="container">
    <h1 class="title">分析</h1>
    <p class="subtitle">処理データの統計と傾向を確認します</p>
    <a href="<%=request.getContextPath()%>/index.html" class="back-link">← ホームへ戻る</a>
  </div>
</div>

<!-- メインコンテンツ -->
<div class="main">
  <div class="container">

    <!-- 統計サマリー -->
    <div class="section">
      <h2 class="section-title">📊 統計サマリー</h2>
      <div class="stats">
        <div class="stat-card">
          <div class="stat-label">総処理件数</div>
          <p class="stat-value">1,234</p>
        </div>
        <div class="stat-card">
          <div class="stat-label">成功率</div>
          <p class="stat-value">98.5%</p>
        </div>
        <div class="stat-card">
          <div class="stat-label">平均処理時間</div>
          <p class="stat-value">2.3秒</p>
        </div>
        <div class="stat-card">
          <div class="stat-label">今日の処理</div>
          <p class="stat-value">47</p>
        </div>
      </div>
    </div>

    <!-- 処理履歴（種別ごと） -->
    <div class="section">
      <h2 class="section-title">📈 処理種別ごとの集計</h2>
      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>種別</th>
              <th>件数</th>
              <th>成功</th>
              <th>失敗</th>
              <th>成功率</th>
              <th>平均時間</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td><span class="badge badge-primary">UPLOAD</span></td>
              <td>524</td>
              <td>520</td>
              <td>4</td>
              <td>99.2%</td>
              <td>0.8秒</td>
            </tr>
            <tr>
              <td><span class="badge badge-success">CONVERT</span></td>
              <td>487</td>
              <td>476</td>
              <td>11</td>
              <td>97.7%</td>
              <td>3.2秒</td>
            </tr>
            <tr>
              <td><span class="badge badge-warning">DOWNLOAD</span></td>
              <td>223</td>
              <td>223</td>
              <td>0</td>
              <td>100%</td>
              <td>0.5秒</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- 時系列グラフ（プレースホルダー） -->
    <div class="section">
      <h2 class="section-title">📉 時系列推移</h2>
      <div class="chart-placeholder">
        グラフ表示エリア（将来実装予定）<br>
        <small>Chart.js / Google Charts 等で描画します</small>
      </div>
    </div>

    <!-- エラー傾向 -->
    <div class="section">
      <h2 class="section-title">⚠️ エラー傾向（直近10件）</h2>
      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>日時</th>
              <th>種別</th>
              <th>エラー内容</th>
              <th>追跡ID</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td>2026-01-17 08:45:12</td>
              <td><span class="badge badge-success">CONVERT</span></td>
              <td>ファイル形式が不正です</td>
              <td>T-20260117-045</td>
            </tr>
            <tr>
              <td>2026-01-16 15:23:40</td>
              <td><span class="badge badge-primary">UPLOAD</span></td>
              <td>ファイルサイズ超過（10MB制限）</td>
              <td>T-20260116-089</td>
            </tr>
            <tr>
              <td>2026-01-16 10:13:15</td>
              <td><span class="badge badge-success">CONVERT</span></td>
              <td>変換失敗：/convert 404</td>
              <td>T-20260116-002</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <!-- アクション -->
    <div class="section" style="text-align: center;">
      <button class="btn btn-primary" onclick="alert('CSV エクスポート機能は準備中です')">📥 CSV でエクスポート</button>
      <button class="btn btn-secondary" onclick="location.reload()">🔄 再読み込み</button>
    </div>

  </div>
</div>

<footer style="text-align: center; padding: 24px; color: #6b7280; font-size: 13px;">
  © ExcelConverterWeb
</footer>

</body>
</html>
