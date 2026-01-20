<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CSV アップロード - Excel Converter</title>
    <link rel="stylesheet" href="style.css">
    <style>
        .upload-container {
            max-width: 800px;
            margin: 50px auto;
            padding: 30px;
            background: white;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        .upload-area {
            border: 2px dashed #7c3aed;
            border-radius: 10px;
            padding: 50px;
            text-align: center;
            margin: 30px 0;
            background: #f8f7ff;
            transition: all 0.3s;
        }
        
        .upload-area:hover {
            border-color: #6d28d9;
            background: #f3f0ff;
        }
        
        .upload-area.drag-over {
            border-color: #6d28d9;
            background: #ede9fe;
        }
        
        .file-input-wrapper {
            position: relative;
            display: inline-block;
        }
        
        .file-input {
            display: none;
        }
        
        .file-input-label {
            display: inline-block;
            padding: 12px 30px;
            background: #7c3aed;
            color: white;
            border-radius: 5px;
            cursor: pointer;
            font-weight: bold;
            transition: background 0.3s;
        }
        
        .file-input-label:hover {
            background: #6d28d9;
        }
        
        .file-info {
            margin-top: 20px;
            padding: 15px;
            background: #ede9fe;
            border-radius: 5px;
            display: none;
        }
        
        .upload-btn {
            padding: 12px 40px;
            background: #7c3aed;
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: background 0.3s;
            margin-top: 20px;
        }
        
        .upload-btn:hover {
            background: #6d28d9;
        }
        
        .upload-btn:disabled {
            background: #ccc;
            cursor: not-allowed;
        }
        
        .message {
            padding: 15px;
            border-radius: 5px;
            margin: 20px 0;
            display: none;
        }
        
        .message.success {
            background: #d1fae5;
            color: #065f46;
            border: 1px solid #6ee7b7;
        }
        
        .message.error {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fca5a5;
        }
        
        .csv-format {
            background: #f9fafb;
            padding: 20px;
            border-radius: 5px;
            margin: 20px 0;
            border-left: 4px solid #7c3aed;
        }
        
        .csv-format h3 {
            margin-top: 0;
            color: #7c3aed;
        }
        
        .csv-format code {
            display: block;
            background: white;
            padding: 15px;
            border-radius: 5px;
            overflow-x: auto;
            font-family: 'Courier New', monospace;
            font-size: 14px;
            margin-top: 10px;
        }
        
        .progress-bar {
            width: 100%;
            height: 30px;
            background: #e5e7eb;
            border-radius: 5px;
            overflow: hidden;
            margin: 20px 0;
            display: none;
        }
        
        .progress-bar-fill {
            height: 100%;
            background: linear-gradient(90deg, #7c3aed, #a78bfa);
            width: 0%;
            transition: width 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="top-bar">
        <h1>📤 CSV データアップロード</h1>
        <p>ログデータを CSV ファイルからインポートします</p>
        <a href="index.html" class="home-link">← ホームへ戻る</a>
    </div>

    <div class="upload-container">
        <!-- メッセージ表示エリア -->
        <div id="message" class="message"></div>

        <!-- CSV フォーマット説明 -->
        <div class="csv-format">
            <h3>📋 CSV ファイルの形式</h3>
            <p>以下の形式で CSV ファイルを用意してください：</p>
            <code>timestamp,type,result,tracking_id,memo
2026-01-16 10:12:35,UPLOAD,OK,T-202601-001,CSVファイルのアップロード成功
2026-01-16 10:13:20,CONVERT,OK,T-202601-002,変換処理が正常に完了
2026-01-16 10:14:05,DOWNLOAD,NG,T-202601-003,ファイルサイズエラー</code>
            
            <ul style="margin-top: 15px; color: #6b7280;">
                <li><strong>timestamp</strong>: 日時（YYYY-MM-DD HH:MM:SS 形式）</li>
                <li><strong>type</strong>: 種別（UPLOAD/CONVERT/DOWNLOAD）</li>
                <li><strong>result</strong>: 結果（OK/NG）</li>
                <li><strong>tracking_id</strong>: 追跡ID（一意の識別子）</li>
                <li><strong>memo</strong>: メモ（任意のテキスト）</li>
            </ul>
        </div>

        <!-- アップロードフォーム -->
        <form id="uploadForm" action="csv-upload" method="post" enctype="multipart/form-data">
            <div class="upload-area" id="uploadArea">
                <div>
                    <p style="font-size: 48px; margin: 0;">📂</p>
                    <p style="font-size: 18px; color: #6b7280; margin: 10px 0;">
                        ファイルをドラッグ＆ドロップ<br>または
                    </p>
                    
                    <div class="file-input-wrapper">
                        <input type="file" 
                               id="csvFile" 
                               name="csvFile" 
                               class="file-input" 
                               accept=".csv"
                               required>
                        <label for="csvFile" class="file-input-label">
                            📁 ファイルを選択
                        </label>
                    </div>
                </div>
            </div>

            <!-- ファイル情報表示 -->
            <div id="fileInfo" class="file-info">
                <strong>選択されたファイル：</strong><span id="fileName"></span><br>
                <strong>ファイルサイズ：</strong><span id="fileSize"></span>
            </div>

            <!-- プログレスバー -->
            <div id="progressBar" class="progress-bar">
                <div id="progressBarFill" class="progress-bar-fill">0%</div>
            </div>

            <!-- アップロードボタン -->
            <div style="text-align: center;">
                <button type="submit" id="uploadBtn" class="upload-btn" disabled>
                    ⬆️ アップロードして DB に保存
                </button>
            </div>
        </form>
    </div>

    <script>
        const uploadArea = document.getElementById('uploadArea');
        const fileInput = document.getElementById('csvFile');
        const fileInfo = document.getElementById('fileInfo');
        const fileName = document.getElementById('fileName');
        const fileSize = document.getElementById('fileSize');
        const uploadBtn = document.getElementById('uploadBtn');
        const uploadForm = document.getElementById('uploadForm');
        const message = document.getElementById('message');
        const progressBar = document.getElementById('progressBar');
        const progressBarFill = document.getElementById('progressBarFill');

        // ファイル選択時
        fileInput.addEventListener('change', function(e) {
            const file = e.target.files[0];
            if (file) {
                displayFileInfo(file);
            }
        });

        // ドラッグ＆ドロップ
        uploadArea.addEventListener('dragover', function(e) {
            e.preventDefault();
            uploadArea.classList.add('drag-over');
        });

        uploadArea.addEventListener('dragleave', function(e) {
            e.preventDefault();
            uploadArea.classList.remove('drag-over');
        });

        uploadArea.addEventListener('drop', function(e) {
            e.preventDefault();
            uploadArea.classList.remove('drag-over');
            
            const file = e.dataTransfer.files[0];
            if (file && file.name.endsWith('.csv')) {
                fileInput.files = e.dataTransfer.files;
                displayFileInfo(file);
            } else {
                showMessage('CSV ファイルを選択してください', 'error');
            }
        });

        // ファイル情報表示
        function displayFileInfo(file) {
            fileName.textContent = file.name;
            fileSize.textContent = (file.size / 1024).toFixed(2) + ' KB';
            fileInfo.style.display = 'block';
            uploadBtn.disabled = false;
        }

        // フォーム送信
        uploadForm.addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new FormData(uploadForm);
            
            uploadBtn.disabled = true;
            uploadBtn.textContent = '⏳ アップロード中...';
            progressBar.style.display = 'block';
            message.style.display = 'none';

            // 疑似プログレスバー
            let progress = 0;
            const progressInterval = setInterval(function() {
                progress += 10;
                if (progress <= 90) {
                    progressBarFill.style.width = progress + '%';
                    progressBarFill.textContent = progress + '%';
                }
            }, 200);

            // Ajax でアップロード
            fetch('csv-upload', {
                method: 'POST',
                body: formData
            })
            .then(response => response.json())
            .then(data => {
                clearInterval(progressInterval);
                progressBarFill.style.width = '100%';
                progressBarFill.textContent = '100%';
                
                setTimeout(function() {
                    progressBar.style.display = 'none';
                    uploadBtn.disabled = false;
                    uploadBtn.textContent = '⬆️ アップロードして DB に保存';
                    
                    if (data.success) {
                        showMessage('✅ ' + data.count + ' 件のデータを正常に保存しました！', 'success');
                        uploadForm.reset();
                        fileInfo.style.display = 'none';
                        uploadBtn.disabled = true;
                    } else {
                        showMessage('❌ エラー: ' + data.message, 'error');
                    }
                }, 500);
            })
            .catch(error => {
                clearInterval(progressInterval);
                progressBar.style.display = 'none';
                uploadBtn.disabled = false;
                uploadBtn.textContent = '⬆️ アップロードして DB に保存';
                showMessage('❌ アップロードに失敗しました: ' + error, 'error');
            });
        });

        // メッセージ表示
        function showMessage(text, type) {
            message.textContent = text;
            message.className = 'message ' + type;
            message.style.display = 'block';
        }
    </script>
</body>
</html>
