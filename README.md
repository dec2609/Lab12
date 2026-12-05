# Lab 12 — Prefetch: bằng chứng thực thi

Repository **Public**: [dec2609/Lab12](https://github.com/dec2609/Lab12), nhánh `main`. Dataset: **NIST CFReDS 2015 Data Leakage Case**, ảnh Personal Computer (PC), Windows 7, EnCase E01–E04.

<a id="overview"></a>
## Overview

Lab xác định chương trình có dấu vết thực thi, **RunCount** và **LastRun — flag của bài**. Prefetch là nội dung chính; UserAssist/LNK và log Google Drive là nguồn đối chiếu. Carving chỉ được trình bày theo phạm vi đã kiểm tra.

| Mục tiêu | Cách thể hiện trong repository |
| --- | --- |
| **Integrity — toàn vẹn** | Giữ nguyên artifact, CSV/log, ảnh và hash. `.gitattributes` ngăn chuẩn hóa xuống dòng trên dữ liệu bằng chứng. |
| **Reproducibility — khả năng tái lập** | Có Prefetch trích xuất, lệnh gốc, phiên bản công cụ và script PowerShell; lượt chạy mới ghi vào thư mục riêng. |
| **Traceability — khả năng truy vết** | Kết luận dẫn đến CSV/log, vị trí artifact và hình; `source-map.json` ghi PDF, trang, hình, hash PDF và ảnh. |

**Đọc để trình bày:** [báo cáo tổng hợp](Results/Lab12-Prefetch-report.md) → [summary](Results/Prefetch/prefetch-summary.csv) / [timeline](Results/Prefetch/prefetch-summary_Timeline.csv) → [ảnh minh chứng](Screenshots/Report/) → [đối chiếu nguồn và giới hạn](Results/Lab12-report-review-notes.md). Chỉ đọc kết quả thì không cần tải ảnh đĩa, công cụ hoặc database LFS.

## Mục lục

1. [Overview và ba mục tiêu](#overview)
2. [Kết quả và phạm vi kết luận](#findings)
3. [Cấu trúc GitHub và thư mục local](#structure)
4. [Tài liệu và đường truy vết](#evidence-map)
5. [Môi trường và clone repository](#setup)
6. [Quy trình và PowerShell script](#workflow)
7. [Kiểm tra tính toàn vẹn](#integrity)
8. [Git LFS, ignore và bảo toàn byte](#git-policy)
9. [Thông tin công khai và giới hạn bàn giao](#handover)
10. [Nguồn tham khảo](#references)

<a id="findings"></a>
## 1. Kết quả và phạm vi kết luận

Các giá trị lấy từ [CSV PECmd lịch sử](Results/Prefetch/prefetch-summary.csv), không phải một lượt phân tích mới:

| ExecutableName | RunCount | LastRun — nguyên CSV |
| --- | ---: | --- |
| `GOOGLEDRIVESYNC.EXE` | 2 | 2015-03-25 15:21:31 |
| `ERASER.EXE` | 2 | 2015-03-25 15:13:30 |
| `CCLEANER64.EXE` | 2 | 2015-03-25 15:15:50 |

- **Thực nghiệm lịch sử:** log PECmd ghi xử lý **95/95** tệp; summary/timeline mỗi bảng có **95 dòng dữ liệu**. Bộ trích xuất có **130 `.pf`**, gồm **95 không rỗng, 35 rỗng**. Không đồng nhất số tệp hash với số tệp PECmd phân tích.
- **Đối chiếu toàn vẹn:** SHA-256 hai bảng ảnh đĩa trước/sau khớp **4/4**; hash Prefetch khớp **130/130** với artifact hiện có. Không có ảnh đĩa trong repo để tính lại hash ở lần bàn giao này.
- **Giới hạn:** Prefetch không xác định chắc chắn người trực tiếp chạy hoặc tác vụ đã làm. Múi giờ PECmd chưa xác minh; không mặc định UTC/giờ Việt Nam. Không kết luận Eraser/CCleaner đã xóa hai tệp mục tiêu.
- **Nguồn bổ sung:** log Google Drive ghi upload và đồng bộ xóa với offset `-0400`; mục JPG còn lại có metadata 0 byte, Unallocated. Chưa xác nhận khôi phục nội dung JPG/MP3 bằng carving; ảnh Hex được chú thích CCleaner còn mâu thuẫn mục đang chọn.

Kết quả kiểm thử script được ghi riêng ở mục 5, không dùng thay bằng chứng thực nghiệm.

<a id="structure"></a>
## 2. Cấu trúc GitHub và thư mục local

### Đã được Git theo dõi, có trên GitHub

```text
Lab12/
├── README.md
├── .gitignore
├── .gitattributes
├── Cases/Lab12-Data-Leakage/
│   ├── Lab12-Data-Leakage.aut
│   ├── autopsy.db                         # Git LFS
│   ├── Config/, Log/, ModuleOutput/       # Case, log, index, báo cáo PhotoRec
│   └── SolrCore.properties
├── Extracted/Prefetch/                    # .pf và artifact trích xuất khác
├── Results/
│   ├── Lab12-Prefetch-report.md           # Báo cáo hiện hành
│   ├── Lab12-report-review-notes.md       # Đối chiếu nguồn, kiểm tra, giới hạn
│   ├── Lab12-Prefetch-report-draft.md     # Nháp lịch sử, không dùng để nộp
│   ├── image-hashes-before.csv
│   ├── image-hashes-after.csv
│   ├── sync_log.log
│   ├── carved-vol3.csv
│   └── Prefetch/                         # 2 console log, hash, summary, timeline
├── Screenshots/Report/                    # 17 ảnh và source-map.json
└── scripts/run-pecmd.ps1
```

`Extracted/Prefetch/` gồm cả `.pf`, `*-slack`, database, `Layout.ini`, `PfSvPerfStats.bin` và `ReadyBoot/`. Giữ như bản trích xuất lịch sử; script chỉ lấy `.pf`. Case đã bàn giao gồm log, index và lock lịch sử; không tự dọn hoặc sửa database để làm gọn repo.

### Tự chuẩn bị ở local — không có trong bản clone

Git không lưu thư mục trống. Các đường dẫn sau không được coi là nội dung có sẵn trên GitHub:

| Đường dẫn từ Git root | Vai trò |
| --- | --- |
| `Evidence/` | Tự tải đủ E01–E04 từ NIST khi tái trích xuất; không commit ảnh đĩa. |
| `Tools/PECmd/` | Giải nén PECmd và phụ thuộc từ nguồn chính thức; không commit gói công cụ. |
| `Downloads/` | Tải tạm nếu cần; không cần để đọc kết quả. |
| `Cases/LocalRuns/` | Tạo case mới khi tái hiện, bảo vệ case lịch sử. |
| `Extracted/LocalRuns/` | Artifact mới trích xuất, tách khỏi bản lịch sử. |
| `Results/Prefetch/runs/<run-id>/` | Script tự tạo cho mỗi lượt mới; rà soát trước khi chia sẻ. |

Các đường dẫn local trên được `.gitignore` loại trừ. PDF đề, ba PDF nguồn của nhóm và bản Word/PDF nộp riêng không nằm trong repository này; nguồn từng ảnh được ghi trong `source-map.json`.

<a id="evidence-map"></a>
## 3. Tài liệu và đường truy vết

| Nội dung | Tệp / thư mục | Vai trò |
| --- | --- | --- |
| Báo cáo | [Lab12-Prefetch-report.md](Results/Lab12-Prefetch-report.md) | Câu hỏi, phương pháp, đáp án, kết luận và 17 hình phụ lục. |
| Đối chiếu và bàn giao | [Lab12-report-review-notes.md](Results/Lab12-report-review-notes.md) | Nguồn hình, khác biệt, kiểm tra kỹ thuật và điểm chưa xác nhận. |
| PECmd | [summary](Results/Prefetch/prefetch-summary.csv), [timeline](Results/Prefetch/prefetch-summary_Timeline.csv) | ExecutableName, RunCount, LastRun/RunTime, ParsingError, đường dẫn. |
| Lệnh và phiên bản | [console](Results/Prefetch/pecmd-console.txt), [log riêng](Results/Prefetch/20261118035216_PECmd_2026.10.3_ConsoleLog.txt) | Bằng chứng lượt phân tích gốc, giữ đường dẫn lịch sử. |
| Hash ảnh đĩa | [before](Results/image-hashes-before.csv), [after](Results/image-hashes-after.csv) | SHA-1/NIST, SHA-256 trước/sau từng phân đoạn. |
| Hash artifact | [prefetch-sha256.csv](Results/Prefetch/prefetch-sha256.csv) | SHA-256 của 130 `.pf` khi lưu kết quả. |
| Ảnh và nguồn | [Screenshots/Report](Screenshots/Report/), [source-map.json](Screenshots/Report/source-map.json) | Truy ngược PDF, trang, hình và hash. |
| Đối chiếu bổ sung | [sync_log.log](Results/sync_log.log), [carved-vol3.csv](Results/carved-vol3.csv), [PhotoRec](Cases/Lab12-Data-Leakage/ModuleOutput/PhotoRec%20Carver/) | Hoạt động đồng bộ, danh sách 90 JPG và log kỹ thuật; không thay payload khôi phục. |
| Autopsy | [case .aut](Cases/Lab12-Data-Leakage/Lab12-Data-Leakage.aut), [log](Cases/Lab12-Data-Leakage/Log/) | Ngữ cảnh phân tích cũ; database qua LFS, ảnh đĩa tải riêng. |

Ví dụ truy vết: `GOOGLEDRIVESYNC.EXE` trong đáp án → hàng tương ứng ở summary → đường dẫn artifact → Hình 1–2 → mục nguồn trong `source-map.json`. Không sửa `C:\Lab12\...` trong CSV/log thành đường dẫn máy mới.

<a id="setup"></a>
## 4. Môi trường và clone repository

**Đọc tài liệu:** trình duyệt/trình xem Markdown/CSV. **Tái phân tích:** Windows/VM, PowerShell 5.1 trở lên, PECmd và runtime theo gói tải. **Tái trích xuất:** thêm Autopsy và đủ E01–E04.

Phiên bản có căn cứ: Autopsy **4.23.1** ở case/phần Prefetch, **4.3.0** trong ảnh phần Trâm; PECmd **2026.10.3** theo log tạo CSV; Registry Explorer **2026.10.2** trong hình. Phiên bản PowerShell VM gốc chưa ghi nhận. Windows 11 là máy phân tích, Windows 7 là hệ điều hành trong evidence.

```powershell
git clone https://github.com/dec2609/Lab12.git
Set-Location .\Lab12
# Khi cần mở database case, cài Git LFS rồi tải object:
git lfs install --local
git lfs pull
```

Repo Public có thể đọc/clone mà không cần được cấp quyền riêng. Tải object LFS còn phụ thuộc kết nối/hạn mức dịch vụ. Mọi lệnh bên dưới chạy từ **Git root Lab12**, không phải thư mục cha chứa các lab.

<a id="workflow"></a>
## 5. Quy trình và PowerShell script

### 5.1. Quy trình phân tích

1. Tải **Personal Computer (PC) — EnCase** từ [NIST](https://cfreds-archive.nist.gov/data_leakage_case/data-leakage-case.html). Đặt đủ `cfreds_2015_data_leakage_pc.E01`–`.E04` trong `Evidence/`; so SHA-1 với [NIST](https://cfreds-archive.nist.gov/data_leakage_case/hash_values.html), SHA-256/kích thước với bảng lịch sử.
2. Mở E01 trong Autopsy khi đủ bốn phân đoạn. Case bàn giao tham chiếu `C:\Lab12`; nếu không tìm thấy nguồn, tạo case mới ở `Cases/LocalRuns/`, không sửa case lịch sử.
3. Trích `vol3/Windows/Prefetch` vào thư mục mới dưới `Extracted/LocalRuns/`. Ghi nguồn, công cụ, múi giờ, hash bản trích xuất. Không xóa `.pf` rỗng để làm khớp số lượng.
4. Tải [PECmd chính thức](https://ericzimmerman.github.io/), giải nén vào `Tools/PECmd/`, chuẩn bị runtime theo gói. Chạy script trên thư mục mới hoặc `Extracted/` có sẵn.
5. Đọc summary, timeline, console, `ParsingError`; đối chiếu artifact/hình trước khi kết luận. Giữ offset Google Drive và timestamp PECmd khi chưa xác minh quy đổi liên nguồn.

Chỉ phân tích lại `.pf` có sẵn thì bắt đầu ở bước 4; việc này không xác minh lại ảnh đĩa hoặc thao tác trích xuất gốc.

### 5.2. Vai trò của run-pecmd.ps1

[Script](scripts/run-pecmd.ps1) xác định Git root từ `$PSScriptRoot`, kiểm tra công cụ/đầu vào, cảnh báo tệp rỗng, hash SHA-256 mọi `.pf`, gọi PECmd và lưu console. Script kiểm tra mã thoát và summary có dữ liệu. Mỗi lượt tạo thư mục riêng bằng timestamp và GUID, không ghi đè CSV/log cũ. Chạy trên working copy đã chuẩn bị.

| Tham số | Mặc định | Ý nghĩa |
| --- | --- | --- |
| `-PECmdPath` | `Tools/PECmd/PECmd.exe` | Công cụ đã chuẩn bị. |
| `-PfRoot` | `Extracted/` | Tìm `.pf` đệ quy. |
| `-OutputRoot` | `Results/Prefetch/runs/` | Thư mục cha của mỗi lượt mới. |

Mặc định tính từ vị trí script; tham số tương đối truyền vào được giải từ thư mục PowerShell đang đứng.

```powershell
# Chạy lại trên .pf có sẵn; cần PECmd tại đường dẫn mặc định:
powershell.exe -NoProfile -File .\scripts\run-pecmd.ps1

# Dùng bản trích xuất mới:
.\scripts\run-pecmd.ps1 -PECmdPath .\Tools\PECmd\PECmd.exe `
    -PfRoot .\Extracted\LocalRuns\Prefetch `
    -OutputRoot .\Results\Prefetch\runs

# Đọc kết quả lịch sử, không chạy phân tích:
Import-Csv .\Results\Prefetch\prefetch-summary.csv |
    Select-Object ExecutableName, RunCount, LastRun, ParsingError |
    Format-Table -AutoSize
```

Mỗi lượt có hash, console, summary và timeline do PECmd xuất. Script hiện kiểm tra summary, **không kiểm tra riêng sự tồn tại của timeline**. Mã thoát 0 không bảo đảm mọi tệp parse được; phải xem cảnh báo và `ParsingError`.

**Kiểm thử:** tài liệu trước ghi nhận kiểm tra cú pháp và giả lập nhánh lỗi/đầu ra. Lần bàn giao hiện tại chỉ kiểm tra lại parser và nhánh thiếu executable; chưa chạy lại với PECmd thật vì chưa có công cụ. Không coi kiểm thử script là một lượt forensic; 95/95 là kết quả lịch sử có log riêng.

<a id="integrity"></a>
## 6. Kiểm tra tính toàn vẹn

[Bảng trước](Results/image-hashes-before.csv): `File`, `Bytes`, `SHA1`, `NISTMatch`, `SHA256`; [bảng sau](Results/image-hashes-after.csv): `File`, `Algorithm`, `Hash`. SHA-1 đối chiếu NIST; SHA-256 do nhóm tính cho **từng tệp phân đoạn**, không phải hash chung cả ổ đĩa hoặc SHA-256 NIST công bố.

Sau khi tải ảnh vào local, kiểm tra mà không ghi đè các bảng cũ:

```powershell
$expected = Import-Csv .\Results\image-hashes-before.csv
foreach ($part in 1..4) {
    $name = 'cfreds_2015_data_leakage_pc.E0' + $part
    $row = @($expected | Where-Object File -eq $name)
    if ($row.Count -ne 1) { throw "Missing or duplicate hash row: $name" }
    $path = Join-Path .\Evidence $name
    $file = Get-Item -LiteralPath $path -ErrorAction Stop
    $sha1 = (Get-FileHash -LiteralPath $path -Algorithm SHA1).Hash
    $sha256 = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
    if ($sha1 -ne $row[0].SHA1 -or $sha256 -ne $row[0].SHA256 -or
        $file.Length -ne [long]$row[0].Bytes) { throw "Hash/size mismatch: $name" }
    [pscustomobject]@{ File = $name; SHA1 = $sha1; SHA256 = $sha256; Match = $true }
}
```

Hash không thay chain of custody/nhật ký chỉ đọc. Lần bàn giao này đối chiếu bảng đã lưu và artifact hiện có; **không tải/hash lại ảnh đĩa**. Kiểm tra ảnh theo source-map xác nhận byte ảnh đã lưu, không phải tái kiểm tra PDF nguồn không có trong repo.

<a id="git-policy"></a>
## 7. Git LFS, ignore và bảo toàn byte

- [`.gitattributes`](.gitattributes) giữ `-text` cho case, artifact, CSV/log lịch sử và ảnh. Chỉ `Cases/Lab12-Data-Leakage/autopsy.db` dùng `filter=lfs diff=lfs merge=lfs -text`.
- Database local **122.830.848 byte**; Git lưu LFS pointer. `git lfs fsck` kiểm tra object local, không tự xác nhận hạn mức hoặc khả năng tải trên mọi máy.
- [`.gitignore`](.gitignore) loại ảnh đĩa, gói công cụ, tải tạm và lượt tái hiện local. Không bỏ tracking artifact/case đã có. Ignore không xóa dữ liệu đã theo dõi hoặc dữ liệu trong lịch sử Git.

```powershell
git status --short
git lfs ls-files
git lfs fsck
git check-attr filter text -- Cases/Lab12-Data-Leakage/autopsy.db
git check-ignore -v --no-index -- Evidence/cfreds_2015_data_leakage_pc.E01 Tools/PECmd/PECmd.exe Results/Prefetch/runs/example/prefetch-summary.csv
git diff --stat
git diff --check
```

Chỉ stage tài liệu/đầu ra đã rà soát. Bản cập nhật bàn giao không chuyển thêm artifact sang LFS hoặc viết lại lịch sử.

<a id="handover"></a>
## 8. Thông tin công khai và giới hạn bàn giao

Đã bỏ đường dẫn workspace cá nhân và ghi chú vận hành nội bộ khỏi hướng dẫn hiện hành. Bản Public không cần MSSV/danh sách định danh đầy đủ của nhóm; thông tin hành chính cho giảng viên được hoàn thiện trong bản nộp riêng. Không tự điền giờ tiếp nhận, phiên bản PowerShell hoặc kết quả chưa có nguồn.

**Dữ liệu còn hiện diện để giữ traceability:** CSV/log có `C:\Lab12\...`; log Autopsy/PhotoRec có profile VM `student`; artifact/log Google Drive có tài khoản/email, SID và đường dẫn của nhân vật dataset. LFS không che nội dung database. Ảnh gốc có thể hiển thị giao diện VM. Không biên tập lại các chứng cứ này. Quét mẫu token/private key trên văn bản không phải đánh giá đầy đủ binary/database hoặc toàn bộ lịch sử Git.

| Vấn đề còn tồn tại | Phạm vi bàn giao |
| --- | --- |
| Nhật ký tiếp nhận, giờ trích xuất/kiểm tra cuối, thao tác chỉ đọc | Nguồn bàn giao chưa đủ chi tiết; không dựng lại thời gian. |
| PowerShell VM, múi giờ PECmd/UserAssist | Chưa xác minh; không gán phiên bản/giờ suy đoán. |
| Hive/LNK và payload carved | Chưa có bản trích xuất tương ứng trong repo để kiểm tra byte độc lập. |
| Ảnh Hex CCleaner | Mục tô xanh mâu thuẫn chú thích; không kết luận đích shortcut. |
| Phạm vi tìm MP3 | Thiếu ảnh truy vấn đủ điều kiện/phạm vi để khẳng định tìm toàn ảnh. |
| PDF đề/nguồn nhóm và bản nộp riêng | Không phân phối trong repo; bảng nguồn và ảnh đã có. Repo không chứa PDF cuối Lab12. |
| Bản nháp lịch sử | `Results/Lab12-Prefetch-report-draft.md` giữ nguyên; các ô chờ điền/mô tả cũ trong đó không phản ánh báo cáo hiện hành. |

Xem [ghi nhận bàn giao](Results/Lab12-report-review-notes.md#handover-checks) để biết kết quả kiểm tra và giới hạn rà soát Public. Không khẳng định đã khôi phục đầy đủ dữ liệu hoặc xác định cá nhân gây rò rỉ.

<a id="references"></a>
## 9. Nguồn tham khảo

- [NIST CFReDS — Data Leakage Case](https://cfreds-archive.nist.gov/data_leakage_case/data-leakage-case.html) và [SHA-1 tệp tải](https://cfreds-archive.nist.gov/data_leakage_case/hash_values.html).
- [Autopsy](https://www.autopsy.com/download/).
- [Eric Zimmerman's Tools](https://ericzimmerman.github.io/) và [PECmd](https://github.com/EricZimmerman/PECmd).
- Đề và PDF nhóm: tên/trang/hình tại [báo cáo](Results/Lab12-Prefetch-report.md) và [source-map.json](Screenshots/Report/source-map.json).
