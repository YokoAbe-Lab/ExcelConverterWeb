<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Excel Converter Web</title>

    <!-- CSS（同階層の style.css を参照） -->
    <link rel="stylesheet" href="style.css" />
</head>
<body>

<!-- =========================
     Header
========================= -->
<header class="header">
    <h1>📊 Excel Converter Web</h1>
</header>

<!-- =========================
     Sidebar
========================= -->
<aside class="sidebar">
    <nav>
        <a class="nav-item active" href="<%=request.getContextPath()%>/excel-converter.jsp">📊 データ変換</a>
        <a class="nav-item" href="<%=request.getContextPath()%>/analysis.jsp">🧪 分析</a>
        <a class="nav-item" href="<%=request.getContextPath()%>/log-view.jsp">🧾 ログ管理</a>
        <a class="nav-item" href="<%=request.getContextPath()%>/upload-csv.jsp">📁 CSV取込</a>
        <a class="nav-item" href="#" onclick="toast('設定は準備中です'); return false;">⚙️ 設定</a>
    </nav>
</aside>

<!-- =========================
     Main Content
========================= -->
<main class="content">
    <div class="content-wrapper">

        <div class="dashboard-grid">
            <!-- =========================
                 Left / Main Column
            ========================= -->
            <div class="main-column">

                <!-- Step 1 -->
                <section class="card">
                    <h2>Step 1: ファイル選択</h2>

                    <div id="dropZone" class="drop-zone" role="button" tabindex="0">
                        <p>📁 ここにファイルをドラッグ＆ドロップ</p>
                        <p class="drop-zone-subtitle">または</p>

                        <button id="btnChooseFile" type="button" class="btn btn-primary">
                            ファイルを選択
                        </button>

                        <!-- 実ファイル入力（非表示） -->
                        <input id="fileInput" type="file" style="display:none;"
                               accept=".csv,.xlsx,.xls,.txt" />
                    </div>

                    <div id="fileInfo" style="display:none;">
                        <p><b>選択ファイル:</b> <span id="fileName">-</span></p>
                        <p><b>サイズ:</b> <span id="fileSize">-</span></p>
                        <p><b>種類:</b> <span id="fileType">-</span></p>
                    </div>
                </section>

                <!-- Step 2 -->
                <section class="card">
                    <h2>Step 2: オプション設定</h2>

                    <div class="options-grid">
                        <label>
                            <input id="optHeader" type="checkbox" checked />
                            <span>先頭行をヘッダーとして扱う</span>
                        </label>

                        <label>
                            <input id="optSkipEmpty" type="checkbox" checked />
                            <span>空行をスキップ</span>
                        </label>

                        <label>
                            <input id="optDateNormalize" type="checkbox" />
                            <span>日付形式を統一</span>
                        </label>

                        <label>
                            <input id="optAutoEncoding" type="checkbox" checked />
                            <span>文字コード自動判定</span>
                        </label>
                    </div>

                    <!-- 詳細オプション -->
                    <div id="toggleHeader" class="toggle-header" role="button" tabindex="0">
                        <span>📋 詳細オプション</span>
                        <span id="toggleIcon" class="toggle-icon">▼</span>
                    </div>

                    <div id="detailsContent" class="details-content" style="display:none;">
                        <!-- データ変換ルール -->
                        <div class="detail-section">
                            <h3>データ変換ルール <span class="badge">最大3件</span></h3>

                            <div id="rulesArea"></div>

                            <button id="btnAddRule" type="button" class="btn btn-secondary btn-sm">
                                ＋ ルール追加
                            </button>
                        </div>

                        <!-- 全データ置換 -->
                        <div class="detail-section">
                            <h3>全データ置換</h3>

                            <div id="replaceArea"></div>

                            <button id="btnAddReplace" type="button" class="btn btn-secondary btn-sm">
                                ＋ 置換追加
                            </button>
                        </div>
                    </div>
                </section>

                <!-- 最近の変換履歴（見た目だけ：必要なら後で連動） -->
                <section class="card">
                    <h2>🕒 最近の変換履歴</h2>
                    <div class="history-list" id="historyList">
                        <div class="history-item">
                            <span class="history-file">sample_data.csv → sample_data.xlsx</span>
                            <span class="history-date">-</span>
                        </div>
                    </div>
                </section>

            </div>

            <!-- =========================
                 Right / Action Column
            ========================= -->
            <div class="action-column">

                <!-- Step 3 -->
                <section class="action-buttons">
                    <h3>Step 3: 変換実行</h3>

                    <button id="btnConvert" type="button" class="btn btn-success">🔄 変換</button>
                    <button id="btnPreview" type="button" class="btn btn-info">👁️ プレビュー</button>
                    <button id="btnReset" type="button" class="btn btn-warning">🧹 リセット</button>

                    <!-- ★追加：アップロード/ダウンロード -->
                    <button id="btnUpload" type="button" class="btn btn-primary">⬆️ アップロード</button>
                    <button id="btnDownload" type="button" class="btn btn-secondary" disabled>⬇️ ダウンロード</button>
                </section>

                <!-- Preset -->
                <section class="preset-buttons">
                    <h3>💾 プリセット</h3>

                    <button id="btnPresetSave" type="button" class="btn btn-primary">💾 保存</button>
                    <button id="btnPresetLoad" type="button" class="btn btn-secondary">📂 読込</button>
                    <button id="btnPresetDefault" type="button" class="btn btn-secondary">↩️ 既定に戻す</button>
                </section>

            </div>
        </div>
    </div>
</main>

<!-- Toast -->
<div id="toast" class="toast"></div>

<script>
/* =========================================
   Excel Converter Web (JSP)
   - アップロード/ダウンロード ボタン追加
   - 変換は /convert へPOST（JSON/Blobどちらも対応）
   - アップロードは /upload へPOST（失敗なら案内）
   ========================================= */

(() => {
    // JSPのコンテキストパス
    const ctx = "<%= request.getContextPath() %>";

    // DOM
    const dropZone = document.getElementById("dropZone");
    const btnChooseFile = document.getElementById("btnChooseFile");
    const fileInput = document.getElementById("fileInput");

    const fileInfo = document.getElementById("fileInfo");
    const fileName = document.getElementById("fileName");
    const fileSize = document.getElementById("fileSize");
    const fileType = document.getElementById("fileType");

    const optHeader = document.getElementById("optHeader");
    const optSkipEmpty = document.getElementById("optSkipEmpty");
    const optDateNormalize = document.getElementById("optDateNormalize");
    const optAutoEncoding = document.getElementById("optAutoEncoding");

    const toggleHeader = document.getElementById("toggleHeader");
    const toggleIcon = document.getElementById("toggleIcon");
    const detailsContent = document.getElementById("detailsContent");

    const rulesArea = document.getElementById("rulesArea");
    const replaceArea = document.getElementById("replaceArea");
    const btnAddRule = document.getElementById("btnAddRule");
    const btnAddReplace = document.getElementById("btnAddReplace");

    const btnConvert = document.getElementById("btnConvert");
    const btnPreview = document.getElementById("btnPreview");
    const btnReset = document.getElementById("btnReset");

    const btnUpload = document.getElementById("btnUpload");
    const btnDownload = document.getElementById("btnDownload");

    const btnPresetSave = document.getElementById("btnPresetSave");
    const btnPresetLoad = document.getElementById("btnPresetLoad");
    const btnPresetDefault = document.getElementById("btnPresetDefault");

    // 状態
    let currentFile = null;
    let lastDownloadUrl = "";     // 変換結果 or サーバから返されたURL
    let lastUploadInfo = null;    // アップロード結果（JSONを保持）

    // =========================
    // Toast
    // =========================
    const toastEl = document.getElementById("toast");
    window.toast = (msg) => {
        toastEl.textContent = msg;
        toastEl.classList.add("show");
        setTimeout(() => toastEl.classList.remove("show"), 2200);
    };

    // =========================
    // ファイル選択（クリック）
    // =========================
    btnChooseFile.addEventListener("click", () => fileInput.click());
    fileInput.addEventListener("change", () => {
        if (!fileInput.files || fileInput.files.length === 0) return;
        setFile(fileInput.files[0]);
    });

    // =========================
    // Drag & Drop
    // =========================
    dropZone.addEventListener("dragover", (e) => {
        e.preventDefault();
        dropZone.style.borderColor = "var(--primary)";
    });

    dropZone.addEventListener("dragleave", (e) => {
        e.preventDefault();
        dropZone.style.borderColor = "";
    });

    dropZone.addEventListener("drop", (e) => {
        e.preventDefault();
        dropZone.style.borderColor = "";
        const f = e.dataTransfer.files && e.dataTransfer.files[0];
        if (f) setFile(f);
    });

    // Enterで選択できるように
    dropZone.addEventListener("keydown", (e) => {
        if (e.key === "Enter") fileInput.click();
    });

    // =========================
    // 詳細オプション開閉
    // =========================
    const toggleDetails = () => {
        const isOpen = detailsContent.style.display !== "none";
        detailsContent.style.display = isOpen ? "none" : "block";
        toggleIcon.textContent = isOpen ? "▼" : "▲";
    };
    toggleHeader.addEventListener("click", toggleDetails);
    toggleHeader.addEventListener("keydown", (e) => {
        if (e.key === "Enter") toggleDetails();
    });

    // =========================
    // ルール / 置換（UIだけ：後でサーバ連動OK）
    // =========================
    const maxRules = 3;

    function addRuleRow(rule = {}) {
        const count = rulesArea.querySelectorAll(".rule-item").length;
        if (count >= maxRules) {
            toast("ルールは最大3件です");
            return;
        }

        const row = document.createElement("div");
        row.className = "rule-item";

        // 例として固定候補（必要なら後で増やせます）
        row.innerHTML = `
            <select class="rule-field">
                <option value="">項目選択</option>
                <option value="date">日付</option>
                <option value="number">数値</option>
                <option value="text">文字</option>
            </select>
            <select class="rule-from">
                <option value="">現在の形式</option>
                <option value="auto">自動</option>
                <option value="yyyy/mm/dd">yyyy/mm/dd</option>
                <option value="mm/dd">mm/dd</option>
            </select>
            <select class="rule-to">
                <option value="">変換後の形式</option>
                <option value="yyyy/mm/dd">yyyy/mm/dd</option>
                <option value="mm/dd">mm/dd</option>
            </select>
            <button type="button" class="btn btn-danger btn-sm">×</button>
        `;

        // 初期値
        if (rule.field) row.querySelector(".rule-field").value = rule.field;
        if (rule.from) row.querySelector(".rule-from").value = rule.from;
        if (rule.to) row.querySelector(".rule-to").value = rule.to;

        // 削除
        row.querySelector("button").addEventListener("click", () => row.remove());

        rulesArea.appendChild(row);
    }

    function addReplaceRow(rep = {}) {
        const row = document.createElement("div");
        row.className = "replacement-item";

        row.innerHTML = `
            <input class="rep-from" type="text" placeholder="置換前のテキスト" />
            <span>→</span>
            <input class="rep-to" type="text" placeholder="置換後のテキスト" />
            <button type="button" class="btn btn-danger btn-sm">×</button>
        `;

        if (rep.from) row.querySelector(".rep-from").value = rep.from;
        if (rep.to) row.querySelector(".rep-to").value = rep.to;

        row.querySelector("button").addEventListener("click", () => row.remove());

        replaceArea.appendChild(row);
    }

    btnAddRule.addEventListener("click", () => addRuleRow());
    btnAddReplace.addEventListener("click", () => addReplaceRow());

    // 初期で1行だけ表示（見栄え用）
    addRuleRow();
    addReplaceRow();

    // =========================
    // ファイル設定
    // =========================
    function setFile(file) {
        currentFile = file;

        fileInfo.style.display = "block";
        fileName.textContent = file.name;
        fileSize.textContent = formatBytes(file.size);
        fileType.textContent = file.type || "(不明)";

        // 変換結果はリセット
        lastDownloadUrl = "";
        btnDownload.disabled = true;

        toast("ファイルを選択しました");
    }

    function formatBytes(bytes) {
        if (!bytes && bytes !== 0) return "-";
        const units = ["B", "KB", "MB", "GB"];
        let i = 0;
        let v = bytes;
        while (v >= 1024 && i < units.length - 1) {
            v = v / 1024;
            i++;
        }
        return `${v.toFixed(1)} ${units[i]}`;
    }

    // =========================
    // オプション収集
    // =========================
    function collectOptions() {
        const rules = Array.from(rulesArea.querySelectorAll(".rule-item")).map(row => ({
            field: row.querySelector(".rule-field").value,
            from: row.querySelector(".rule-from").value,
            to: row.querySelector(".rule-to").value
        })).filter(r => r.field || r.from || r.to);

        const replacements = Array.from(replaceArea.querySelectorAll(".replacement-item")).map(row => ({
            from: row.querySelector(".rep-from").value,
            to: row.querySelector(".rep-to").value
        })).filter(r => r.from || r.to);

        return {
            header: !!optHeader.checked,
            skipEmpty: !!optSkipEmpty.checked,
            dateNormalize: !!optDateNormalize.checked,
            autoEncoding: !!optAutoEncoding.checked,
            rules,
            replacements
        };
    }

    // =========================
    // プレビュー（簡易）
    // =========================
    btnPreview.addEventListener("click", async () => {
        if (!currentFile) {
            toast("先にファイルを選択してください");
            return;
        }

        // CSVやtxtは先頭だけ表示（xlsxは簡易不可）
        const name = currentFile.name.toLowerCase();
        if (name.endsWith(".csv") || name.endsWith(".txt")) {
            const text = await currentFile.text();
            const head = text.split(/\r?\n/).slice(0, 30).join("\n");
            const w = window.open("", "_blank");
            w.document.write(`<pre style="font-family: monospace; white-space: pre-wrap;">${escapeHtml(head)}</pre>`);
        } else {
            toast("Excelのプレビューはサーバ側プレビューに切替予定です");
        }
    });

    function escapeHtml(str) {
        return String(str)
            .replaceAll("&", "&amp;")
            .replaceAll("<", "&lt;")
            .replaceAll(">", "&gt;");
    }

    // =========================
    // リセット
    // =========================
    btnReset.addEventListener("click", () => {
        currentFile = null;
        lastDownloadUrl = "";
        lastUploadInfo = null;

        fileInput.value = "";
        fileInfo.style.display = "none";

        btnDownload.disabled = true;

        // ルール・置換は初期状態へ
        rulesArea.innerHTML = "";
        replaceArea.innerHTML = "";
        addRuleRow();
        addReplaceRow();

        // オプション初期化
        optHeader.checked = true;
        optSkipEmpty.checked = true;
        optDateNormalize.checked = false;
        optAutoEncoding.checked = true;

        toast("リセットしました");
    });

    // =========================
    // ★アップロード（/upload）
    // =========================
    btnUpload.addEventListener("click", async () => {
        if (!currentFile) {
            toast("先にファイルを選択してください");
            return;
        }

        try {
            btnUpload.disabled = true;
            toast("アップロード中…");

            const fd = new FormData();
            fd.append("csvFile", currentFile);

            const res = await fetch(`${ctx}/upload`, {
            	  method: "POST",
            	  body: fd
            	});


            if (!res.ok) {
                toast("アップロード失敗（/upload 未実装の可能性）");
                return;
            }

            const ct = (res.headers.get("content-type") || "").toLowerCase();
            if (ct.includes("application/json")) {
                lastUploadInfo = await res.json();
                toast("アップロード完了");
            } else {
                toast("アップロード完了（応答形式がJSONではありません）");
            }

        } catch (e) {
            toast("アップロード中にエラー");
        } finally {
            btnUpload.disabled = false;
        }
    });

    // =========================
    // 変換（/convert）
    // - JSONなら downloadUrl を探す
    // - Blobならその場でダウンロードし、URLも保持
    // =========================
    btnConvert.addEventListener("click", async () => {
        if (!currentFile) {
            toast("先にファイルを選択してください");
            return;
        }

        try {
            btnConvert.disabled = true;
            toast("変換中…");

            const options = collectOptions();

            const fd = new FormData();
            fd.append("file", currentFile);
            fd.append("options", new Blob([JSON.stringify(options)], { type: "application/json" }));

            const res = await fetch(`${ctx}/convert`, {
                method: "POST",
                body: fd
            });

            if (!res.ok) {
                toast("変換に失敗しました");
                return;
            }

            const ct = (res.headers.get("content-type") || "").toLowerCase();

            // 1) JSON
            if (ct.includes("application/json")) {
                const json = await res.json();

                // いろんなキーに対応（レジリエンス）
                const url =
                    json.downloadUrl ||
                    json.url ||
                    json.download ||
                    json.fileUrl ||
                    "";

                if (url) {
                    lastDownloadUrl = url;
                    btnDownload.disabled = false;
                    toast("変換完了（ダウンロードできます）");
                } else {
                    toast("変換完了（downloadUrl が見つかりません）");
                }
                return;
            }

            // 2) Blob（ファイル直返し）
            const blob = await res.blob();
            const objectUrl = URL.createObjectURL(blob);
            lastDownloadUrl = objectUrl;
            btnDownload.disabled = false;

            // 自動保存（ファイル名は元ファイルから推測）
            const outName = guessOutputName(currentFile.name);
            triggerDownload(objectUrl, outName);

            toast("変換完了（自動ダウンロード）");

        } catch (e) {
            toast("変換中にエラー");
        } finally {
            btnConvert.disabled = false;
        }
    });

    function guessOutputName(inputName) {
        const base = inputName.replace(/\.[^/.]+$/, "");
        return base + "_converted.xlsx";
    }

    function triggerDownload(url, filename) {
        const a = document.createElement("a");
        a.href = url;
        a.download = filename || "download.xlsx";
        document.body.appendChild(a);
        a.click();
        a.remove();
    }

    // =========================
    // ★ダウンロード（保持しているURLへ）
    // =========================
    btnDownload.addEventListener("click", () => {
        if (!lastDownloadUrl) {
            toast("ダウンロードURLがありません");
            return;
        }

        // 相対URLなら ctx を付ける
        const isAbsolute = /^https?:\/\//i.test(lastDownloadUrl) || lastDownloadUrl.startsWith("blob:");
        const url = isAbsolute ? lastDownloadUrl : `${ctx}${lastDownloadUrl}`;

        // blob URL は aタグDL、通常URLは遷移
        if (url.startsWith("blob:")) {
            triggerDownload(url, "download.xlsx");
        } else {
            window.location.href = url;
        }
    });

    // =========================
    // プリセット（localStorage）
    // =========================
    const presetKey = "ecw_preset_v1";

    btnPresetSave.addEventListener("click", () => {
        const preset = {
            options: collectOptions()
        };
        localStorage.setItem(presetKey, JSON.stringify(preset));
        toast("プリセットを保存しました");
    });

    btnPresetLoad.addEventListener("click", () => {
        const raw = localStorage.getItem(presetKey);
        if (!raw) {
            toast("保存されたプリセットがありません");
            return;
        }
        try {
            const preset = JSON.parse(raw);
            applyPreset(preset);
            toast("プリセットを読込しました");
        } catch (e) {
            toast("プリセットが壊れています");
        }
    });

    btnPresetDefault.addEventListener("click", () => {
        localStorage.removeItem(presetKey);
        toast("既定に戻しました（保存プリセット削除）");
    });

    function applyPreset(preset) {
        if (!preset || !preset.options) return;

        const o = preset.options;

        optHeader.checked = !!o.header;
        optSkipEmpty.checked = !!o.skipEmpty;
        optDateNormalize.checked = !!o.dateNormalize;
        optAutoEncoding.checked = !!o.autoEncoding;

        rulesArea.innerHTML = "";
        (o.rules || []).slice(0, maxRules).forEach(r => addRuleRow(r));
        if (rulesArea.children.length === 0) addRuleRow();

        replaceArea.innerHTML = "";
        (o.replacements || []).forEach(r => addReplaceRow(r));
        if (replaceArea.children.length === 0) addReplaceRow();
    }

})();
</script>

</body>
</html>
