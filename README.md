# Lab 12 — Phân tích Prefetch trong NIST Data Leakage Case

Lab khảo sát dấu vết thực thi ứng dụng trên máy PC trong tình huống rò rỉ dữ liệu. Có hai cách sử dụng:

Kho GitHub riêng tư: **https://github.com/dec2609/Lab12**, nhánh `main`. Người clone cần được cấp quyền truy cập và cài Git LFS để tải database Autopsy:

```powershell
git clone https://github.com/dec2609/Lab12.git
Set-Location .\Lab12
git lfs pull
```

Sau khi vào thư mục clone, các lệnh bên dưới đều chạy từ Git root. Bốn phần ảnh NIST và `PECmd.exe` được tải riêng theo hướng dẫn.

### Xem kết quả có sẵn

**Mở [báo cáo tổng hợp theo Phiếu Lab 12](Results/Lab12-Prefetch-report.md)** để đọc kết quả đã đối chiếu với đề và ba PDF nhóm, cùng 17 ảnh phụ lục. Sau đó xem [prefetch-summary.csv](Results/Prefetch/prefetch-summary.csv), `ExecutableName`, `RunCount`, `LastRun`, [timeline](Results/Prefetch/prefetch-summary_Timeline.csv) và [log PECmd](Results/Prefetch/pecmd-console.txt). Không cần tải ảnh đĩa hoặc cài công cụ để đọc kết quả. Bản tổng hợp còn đánh dấu thông tin nhóm, nhật ký và minh chứng cần hoàn thiện trước khi nộp; [bản nháp cũ](Results/Lab12-Prefetch-report-draft.md) giữ làm lịch sử, không dùng làm kết luận hiện tại.

### Tái hiện từ đầu

Làm lần lượt mục 1–5: chuẩn bị Windows/VM → tải đủ E01–E04 vào `Evidence/` và kiểm tra hash → giải nén PECmd vào `Tools/PECmd/` → mở E01 trong Autopsy, trích xuất `.pf` → chạy `scripts/run-pecmd.ps1` → đọc CSV và timeline trong thư mục lần chạy mới. Nếu chỉ muốn phân tích lại các `.pf` đã trích xuất, có thể bắt đầu ở mục 3 rồi chạy script với mặc định `Extracted/`.

Phần Prefetch chính: kiểm tra tính toàn vẹn ảnh đĩa, mở bằng Autopsy, trích xuất Prefetch, tính SHA-256 và phân tích `RunCount`, `LastRun`, timeline bằng PECmd. Đề gọi LastRun là flag. UserAssist/LNK, Google Drive và carving là đối chiếu mở rộng; không suy ra hành vi rò rỉ chỉ từ việc một ứng dụng đã chạy. Lượt tổng hợp ngày 01/12/2026 đã đọc đề gốc mục 1.2–1.3, Lab 12 trang 25–26 và ba PDF nguồn nằm cạnh Lab12; các PDF giữ nguyên ngoài Git root.

## 1. Cây dữ liệu và điều kiện chạy

```text
Lab12/
├── Cases/Lab12-Data-Leakage/   # Case Autopsy đã copy, DB, log, index, báo cáo PhotoRec
├── Downloads/                # Hiện trống
├── Evidence/                 # Tự tải đủ E01–E04; không đưa vào Git
├── Extracted/Prefetch/       # Dữ liệu đã trích xuất, gồm cả slack, DB, ReadyBoot
├── Results/                  # Hash ảnh đĩa, sync_log.log, carved-vol3.csv
│   └── Prefetch/             # CSV và log PECmd gốc; lần chạy mới vào runs/<mã-lần-chạy>/
├── Screenshots/Report/       # 17 ảnh trích nguyên từ PDF và source-map.json
├── Tools/PECmd/              # Có thư mục, hiện trống; tự giải nén công cụ vào đây
└── scripts/run-pecmd.ps1
```

Cần Windows hoặc Windows VM, PowerShell 5.1 trở lên, Autopsy và PECmd. Phiên bản xác minh từ bản copy: Autopsy **4.23.1** trong [tệp case](Cases/Lab12-Data-Leakage/Lab12-Data-Leakage.aut) và log; PECmd **2026.10.3** trong [log console](Results/Prefetch/pecmd-console.txt). Chưa xác minh phiên bản PowerShell của VM. Windows 11 là môi trường chạy lab được người chuyển dữ liệu cung cấp; hệ điều hành trong ảnh PC là Windows 7, không phải Windows 11.

### Nguồn gốc kết quả đã lưu

Đã đối chiếu lịch sử chat gốc (nguồn tham khảo nội bộ, không đưa bản TXT lên Git) với console và CSV hiện có:

- **Pilot:** thử 7-Zip trên Windows 11, dùng `PECmd -f` với mẫu dưới `Desktop/Lab12-Pilot/T1/`. Lần đầu dùng đường dẫn ví dụ `C:\Tools\PECmd\PECmd.exe` thất bại; sau đó tìm công cụ trong Downloads và có đầu ra phân tích mẫu. Các thử nghiệm pilot này không phải bộ kết quả NIST trong `Results/Prefetch/`.
- **NIST:** hướng dẫn trích xuất cả thư mục `vol3/Windows/Prefetch` vào `C:\Lab12\Extracted`, tạo thư mục con `Prefetch`. Lệnh được hướng dẫn ở chat và được xác nhận bởi dòng `Command line` trong log đã lưu là:

  ```powershell
  $pecmd = 'C:\Lab12\Tools\PECmd\PECmd.exe'
  $pfRoot = 'C:\Lab12\Extracted'
  $result = 'C:\Lab12\Results\Prefetch'
  & $pecmd -d $pfRoot --csv $result --csvf 'prefetch-summary.csv' |
      Tee-Object -FilePath (Join-Path $result 'pecmd-console.txt')
  ```

  Hướng dẫn còn tính SHA-256 đệ quy mọi `.pf` vào `prefetch-sha256.csv` trước khi gọi PECmd. Chat có đầu ra người dùng gửi **`Processed 95 out of 95 files in 17.5803 seconds`** và hai đường dẫn `prefetch-summary.csv`, `prefetch-summary_Timeline.csv`; log trên đĩa khớp các dòng này, hai CSV hiện đều có **95 dòng dữ liệu**. Đây là bằng chứng lượt phân tích thật trong VM, không phải bằng chứng đã chạy script mới.
- **Kiểm tra hash riêng:** bảng lịch sử `prefetch-sha256.csv` có 130 bản ghi, đối chiếu được **130/130** với `.pf` hiện có, gồm 35 tệp rỗng. Con số này không có nghĩa PECmd đã phân tích 130 tệp và không chứng minh script mới đã chạy thành công. Chưa xác minh thêm cơ chế PECmd chọn/bỏ qua từng tệp rỗng.
- **Script tái hiện hiện tại:** giữ nguyên `scripts/run-pecmd.ps1` sau audit; chưa chạy phân tích bằng PECmd thật trên máy này vì không có executable. Phạm vi kiểm tra script được ghi ở mục 7.

Tải Autopsy từ [trang tải chính thức](https://www.autopsy.com/download/). Để dễ so sánh, dùng phiên bản tương ứng nếu có; bản công cụ mới có thể tạo schema hoặc kết quả khác.

## 2. Tải ảnh đĩa và đối chiếu hash

1. Mở [NIST CFReDS — Data Leakage Case](https://cfreds-archive.nist.gov/data_leakage_case/data-leakage-case.html).
2. Chọn **Personal Computer (PC) – 'EnCase' Image**, tải đủ bốn liên kết pc.E01, pc.E02, pc.E03, pc.E04. Không chọn bộ DD hoặc Removable Media.
3. Đặt đủ bốn tệp trong `Evidence/` ngay dưới Git root Lab12, giữ các tên `cfreds_2015_data_leakage_pc.E01`, `.E02`, `.E03`, `.E04`. Nếu trình duyệt đổi tên, sửa tên về đúng bộ này. Khi link không tải trực tiếp, thử nhấp phải → Save link as theo hướng dẫn NIST.
4. So SHA-1 từng phần với [bảng hash chính thức NIST](https://cfreds-archive.nist.gov/data_leakage_case/hash_values.html). SHA-256 trong hai CSV của lab là giá trị kiểm tra trước/sau do lab lưu, không phải SHA-256 công bố bởi NIST.

Mọi lệnh tái hiện và kiểm tra Git trong README chạy từ **Git root Lab12** (thư mục có README này). `vmware-project` chỉ là thư mục chứa, không phải Git root. Lệnh sau buộc đủ bốn phần và dừng khi tên, hash hoặc kích thước không khớp:

```powershell
New-Item -ItemType Directory -Path .\Evidence -Force | Out-Null
$expected = Import-Csv .\Results\image-hashes-before.csv
foreach ($part in 1..4) {
    $name = 'cfreds_2015_data_leakage_pc.E0' + $part
    $row = @($expected | Where-Object File -eq $name)
    if ($row.Count -ne 1) { throw "Bang hash thieu/trung ten: $name" }
    $path = Join-Path .\Evidence $name
    $file = Get-Item -LiteralPath $path -ErrorAction Stop
    $sha1 = (Get-FileHash -LiteralPath $path -Algorithm SHA1).Hash
    $sha256 = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
    if ($sha1 -ne $row[0].SHA1 -or $sha256 -ne $row[0].SHA256 -or
        $file.Length -ne [long]$row[0].Bytes) { throw "Hash/size khong khop: $name" }
    [pscustomobject]@{ File = $name; SHA1 = $sha1; SHA256 = $sha256; Match = $true }
}
```

Bảng `before` có cột `File`, `Bytes`, `SHA1`, `NISTMatch`, `SHA256`; bảng `after` có `File`, `Algorithm`, `Hash`. Khi rà soát ngày 30/11/2026, đã đọc hai bảng và đối chiếu theo tên, SHA-256 khớp **4/4** phần E01–E04; SHA-1 trong `before` cũng khớp bảng NIST. Chưa hash lại ảnh thực vì `Evidence/` hiện trống. Sau một lần phân tích mới, chạy lại kiểm tra trên để kiểm tra tính toàn vẹn, giữ nguyên hai CSV minh chứng cũ.

## 3. Tải PECmd

Mở [Eric Zimmerman's Tools](https://ericzimmerman.github.io/), chọn **PECmd** và đúng bản .NET cần dùng; [mã nguồn chính thức](https://github.com/EricZimmerman/PECmd). Giải nén gói tải bằng 7-Zip vào `Tools/PECmd/` từ Git root, sao cho có `Tools/PECmd/PECmd.exe` cùng các tệp phụ thuộc trong gói. Không đưa file thực thi vào repo; `.gitignore` chỉ loại trừ đúng file này và bốn phần ảnh đĩa.

Nếu chạy báo thiếu .NET, đọc phiên bản và kiến trúc runtime mà công cụ yêu cầu rồi cài từ [Microsoft .NET](https://dotnet.microsoft.com/en-us/download/dotnet). Xem mục Requirements and troubleshooting trên trang Eric Zimmerman; tại thời điểm kiểm tra, trang có lựa chọn .NET Framework 4.7.2 và .NET 10. Bản tải mới có thể khác bản 2026.10.3 đã tạo minh chứng. Có thể dùng `dotnet --list-runtimes` để xem runtime .NET hiện có (không liệt kê .NET Framework). Ghi nhận phiên bản mới qua log mỗi lần chạy.

## 4. Trích xuất Prefetch bằng Autopsy

1. Mở Autopsy. Có thể thử mở `Cases/Lab12-Data-Leakage/Lab12-Data-Leakage.aut`.
2. Case copy có đường dẫn cũ `C:\Lab12`. Nếu không mở được hoặc không tìm thấy nguồn, tạo **case mới ở thư mục riêng**, không ghi đè case đã copy. Thêm nguồn **Disk Image or VM File**, chọn `Evidence/cfreds_2015_data_leakage_pc.E01` khi đủ E01–E04 cùng thư mục. Autopsy sẽ đọc bộ phân đoạn từ E01.
3. Trong Data Sources, tìm **vol3 → Windows → Prefetch**. Chọn các tệp `.pf`, dùng Extract File(s) để xuất vào một thư mục riêng, ví dụ `Extracted/Prefetch-rerun/`. Ghi lại đường dẫn nguồn và chụp màn hình cây Prefetch, thao tác trích xuất và kết quả PECmd. Giữ các ảnh thật của lần tái hiện trong thư mục mới dưới `Screenshots/`; ảnh lịch sử đã trích từ PDF nằm trong `Screenshots/Report/`.
4. Có thể chạy lại PECmd ngay trên `Extracted/` đã có mà chưa tải ảnh đĩa. Bộ copy có **130 tệp .pf: 95 không rỗng và 35 rỗng**. Không tự sửa hoặc xóa các tệp rỗng; khi cần xác minh chúng, trích xuất lại vào thư mục mới.

Không chuyển múi giờ chỉ để khớp một mốc mong đợi. Ghi nhận múi giờ cấu hình của case mới nếu chọn trong Autopsy; các `LastRun` bên dưới giữ nguyên theo CSV cũ do chưa xác minh múi giờ của lần xuất PECmd đó.

## 5. Chạy lại PECmd bằng PowerShell

Từ Git root Lab12:

```powershell
powershell.exe -NoProfile -File .\scripts\run-pecmd.ps1
```

Hoặc trong PowerShell đang ở cùng Git root:

```powershell
.\scripts\run-pecmd.ps1
# Dung du lieu vua trich xuat va/hoac cong cu o noi khac:
.\scripts\run-pecmd.ps1 -PECmdPath .\Tools\PECmd\PECmd.exe `
    -PfRoot .\Extracted\Prefetch-rerun -OutputRoot .\Results\Prefetch\runs
```

Mặc định script suy ra Lab12 từ `$PSScriptRoot`, không phụ thuộc `C:\Lab12`. Các đường dẫn tham số tương đối được tính từ thư mục PowerShell đang đứng. Script kiểm tra công cụ và `.pf`, cảnh báo tệp rỗng, tính SHA-256 của mọi `.pf`, chạy lệnh `PECmd -d ... --csv ... --csvf prefetch-summary.csv`, lưu console và kiểm tra mã thoát cùng CSV đầu ra.

Mỗi lần chạy tạo **thư mục con mới** trong `Results/Prefetch/runs/` (hoặc `-OutputRoot`), không ghi đè minh chứng ở `Results/Prefetch/`. Trong thư mục lần chạy tìm `prefetch-sha256.csv`, `pecmd-console.txt`, `prefetch-summary.csv`, và `prefetch-summary_Timeline.csv` do PECmd xuất; có thể có thêm console log riêng của PECmd. Nếu thất bại, giữ thư mục lần chạy để đọc log. Mã thoát 0 không đảm bảo mọi tệp đều parse được: xem cảnh báo và cột `ParsingError`.

Nếu Windows chặn script, có thể dùng `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\run-pecmd.ps1` sau khi đọc script; tùy chọn chỉ áp dụng cho tiến trình này, không thay đổi chính sách toàn máy.

Đọc kết quả có sẵn bằng PowerShell, Excel hoặc trình xem CSV:

```powershell
Import-Csv .\Results\Prefetch\prefetch-summary.csv |
    Select-Object ExecutableName, RunCount, LastRun, ParsingError |
    Format-Table -AutoSize

Import-Csv .\Results\Prefetch\prefetch-summary_Timeline.csv |
    Sort-Object RunTime |
    Select-Object RunTime, ExecutableName, SourceFilename, PathValidated |
    Format-Table -AutoSize
```

- `ExecutableName`: tên chương trình có dấu vết Prefetch.
- `RunCount`: số lần chạy ghi trong artifact; không phải tổng số lần sử dụng được chứng minh bằng mọi nguồn.
- `LastRun`: thời điểm chạy gần nhất trong CSV. Giữ nguyên chuỗi thời gian, chưa gắn UTC hoặc giờ Việt Nam.
- `SourceFilename` vẫn có thể ghi `C:\Lab12\...`: đó là đường dẫn lịch sử lúc xuất, không cần sửa CSV để đọc trên máy mới.

Ví dụ từ CSV gốc (95 dòng, log ghi xử lý 95/95):

| ExecutableName | RunCount | LastRun (nguyên CSV) |
| --- | ---: | --- |
| CCLEANER64.EXE | 2 | 2015-03-25 15:15:50 |
| ERASER.EXE | 2 | 2015-03-25 15:13:30 |
| GOOGLEDRIVESYNC.EXE | 2 | 2015-03-25 15:21:31 |
| WINWORD.EXE | 3 | 2015-03-25 15:24:48 |

## 6. Mở gì để xem kết quả

| Nội dung | Tệp/thư mục đang có | Cách dùng |
| --- | --- | --- |
| Báo cáo tổng hợp | [Lab12-Prefetch-report.md](Results/Lab12-Prefetch-report.md) | Đối chiếu đề và ba PDF, bảy mục Phiếu Lab, 17 ảnh và các điểm còn cần bổ sung |
| Ghi chú cho người rà | [Lab12-report-review-notes.md](Results/Lab12-report-review-notes.md) | Bảng nguồn trang/hình, khác biệt và việc còn lại; không ghép vào phần thân bản nộp |
| Bản nháp lịch sử | [Lab12-Prefetch-report-draft.md](Results/Lab12-Prefetch-report-draft.md) | Trạng thái trước khi nhận ba PDF nhóm, không thay bản tổng hợp |
| Tổng hợp Prefetch | [prefetch-summary.csv](Results/Prefetch/prefetch-summary.csv) | Mở trước; lọc tên, số lần chạy, LastRun và lỗi parse |
| Timeline | [prefetch-summary_Timeline.csv](Results/Prefetch/prefetch-summary_Timeline.csv) | Sắp xếp theo RunTime, chưa đổi múi giờ |
| Hash .pf | [prefetch-sha256.csv](Results/Prefetch/prefetch-sha256.csv) | Hash artifact trong lần chạy gốc |
| Lệnh và console PECmd | [pecmd-console.txt](Results/Prefetch/pecmd-console.txt), [console log riêng](Results/Prefetch/20261118035216_PECmd_2026.10.3_ConsoleLog.txt) | Kiểm tra phiên bản, lệnh cũ và tệp được xử lý |
| Hash ảnh đĩa trước/sau | [before](Results/image-hashes-before.csv), [after](Results/image-hashes-after.csv) | So theo File; SHA256 của before với Hash của after |
| Google Drive | [sync_log.log](Results/sync_log.log) | Log có mốc thời gian với offset -0400, tài khoản và hoạt động đồng bộ; dùng làm đối chiếu bổ sung |
| Carving | [carved-vol3.csv](Results/carved-vol3.csv), [đầu ra PhotoRec](Cases/Lab12-Data-Leakage/ModuleOutput/PhotoRec%20Carver/) | Danh sách 90 mục và các report.xml kỹ thuật; chưa phải chứng minh khôi phục hai tệp mục tiêu |
| Case và log Autopsy | [case .aut](Cases/Lab12-Data-Leakage/Lab12-Data-Leakage.aut), [Log](Cases/Lab12-Data-Leakage/Log/) | Có thể cần tạo case mới do đường dẫn nguồn cũ |

**Ảnh minh chứng:** [Screenshots/Report](Screenshots/Report/) có 17 ảnh nguyên dữ liệu nhúng từ ba PDF, kèm [bảng nguồn](Screenshots/Report/source-map.json). **UserAssist/LNK:** đã đọc ảnh Tuyết/Trâm để tổng hợp, nhưng hive/LNK trích xuất chưa có trong repo để kiểm tra lại byte. Ảnh Hex gán CCleaner còn mâu thuẫn mục đang tô xanh, xem báo cáo. Carving **chưa xác nhận khôi phục được hai tệp**.

Phạm vi carving: danh sách `carved-vol3.csv` (90 jpg) và các `report.xml`; không có payload để mở nội dung hoặc đối chiếu hash. Phần Trâm xác nhận tìm thấy mục tên JPG 0 byte, Unallocated; MP3 chưa tìm thấy trong phạm vi tìm kiếm được mô tả. Đó là tìm theo tên/metadata, không phải xác nhận khôi phục bằng carving.

Các tệp còn thiếu và vị trí nên bổ sung (đây là tên đích đề xuất, chưa tạo tệp thay thế):

Các ảnh Prefetch, Excel, upload, UserAssist, Hex Eraser và metadata JPG đã có trong phụ lục báo cáo tổng hợp. Đề và ba PDF nguồn đã được tìm thấy tại `vmware-project` ở lượt này, thay thế trạng thái thiếu tài liệu của audit trước. Còn cần thông tin nhóm/ngày thực hiện, phiên bản PowerShell, nhật ký tiếp nhận/chỉ đọc và các ảnh cần làm rõ dưới đây.

| Còn thiếu | Vị trí |
| --- | --- |
| Bốn ảnh đĩa để tái trích xuất | `Evidence/cfreds_2015_data_leakage_pc.E01` đến `.E04` — tự tải, không commit |
| PECmd và các phụ thuộc từ gói chính thức | `Tools/PECmd/PECmd.exe` và các tệp đi kèm — executable không commit |
| Ảnh chọn đúng CCleaner và Hex offset 0 để làm rõ Hình 17 | `Screenshots/ccleaner-hex-verified.png` |
| Ảnh truy vấn MP3 có điều kiện/phạm vi/kết quả nếu muốn chứng minh tìm kiếm rộng hơn | `Screenshots/mp3-search-scope.png` |
| Chứng minh hash ảnh trước/sau và thao tác chỉ đọc theo nhật ký thực tế | `Screenshots/image-integrity-readonly.png` hoặc nhiều ảnh có chú thích riêng |
| Tệp carved thật để xác minh nội dung/hash nếu bạn 3 có | `Extracted/Carving/` (kèm nguồn gốc và bảng hash trong `Results/`) |
| PDF nhóm sau khi rà các chỗ đánh dấu và dàn trang | `Results/Lab12-Prefetch-report.pdf` (Markdown tổng hợp và ảnh phụ lục đã có) |
| Artifact và bảng đối chiếu UserAssist/LNK nếu thực hiện mở rộng | `Extracted/UserAssist/`, `Extracted/LNK/`, `Results/userassist-lnk-comparison.csv` và ảnh tương ứng trong `Screenshots/` |

## 7. Git root, LFS và kiểm tra trước khi stage

Git root là `C:/Users/user/Documents/GitHub/vmware-project/Lab12`, nhánh `main`, đã khởi tạo theo yêu cầu ngày 30/11/2026. Remote `origin` là `https://github.com/dec2609/Lab12.git`. Các PDF nguồn, bản chat tham khảo và bản nộp Word độc lập nằm ngoài Git root.

Git LFS **3.7.1** có sẵn. Đã chạy `git lfs install --local` và track **đúng một đường dẫn** `Cases/Lab12-Data-Leakage/autopsy.db`. Nội dung `.gitattributes`:

```gitattributes
Cases/Lab12-Data-Leakage/autopsy.db filter=lfs diff=lfs merge=lfs -text
```

Các quy tắc `-text` bổ sung trong `.gitattributes` giữ nguyên byte của cây Cases/Extracted, CSV/log gốc và ảnh minh chứng, tránh Git tự chuẩn hóa xuống dòng. Chỉ database nêu trên dùng LFS; các chứng cứ còn lại giữ dưới dạng blob Git thông thường.

`git check-attr filter -- Cases/Lab12-Data-Leakage/autopsy.db` xác nhận `filter: lfs`. Database vẫn là tệp gốc **122,830,848 byte (~117.14 MiB)** trên đĩa; LFS chuyển thành pointer trong index khi người dùng stage. Repo đích sau này phải hỗ trợ LFS và có đủ dung lượng. Người clone cần cài Git LFS và chạy `git lfs pull` nếu database chưa được tải. Không thêm quy tắc LFS cho các tệp khác.

Kiểm tra từ Git root:

```powershell
git rev-parse --show-toplevel
git branch --show-current
git lfs version
git check-attr filter -- Cases/Lab12-Data-Leakage/autopsy.db
git status --short
git diff --stat
git check-ignore -v --no-index -- Evidence/cfreds_2015_data_leakage_pc.E01 Evidence/cfreds_2015_data_leakage_pc.E02 Evidence/cfreds_2015_data_leakage_pc.E03 Evidence/cfreds_2015_data_leakage_pc.E04 Tools/PECmd/PECmd.exe
git ls-files -- Evidence/cfreds_2015_data_leakage_pc.E01 Evidence/cfreds_2015_data_leakage_pc.E02 Evidence/cfreds_2015_data_leakage_pc.E03 Evidence/cfreds_2015_data_leakage_pc.E04 Tools/PECmd/PECmd.exe
```

Năm đường dẫn đều được `.gitignore` tại root loại trừ và không được theo dõi. `.gitignore` không tự bỏ tracking nếu sau này có tệp đã được thêm bằng cách khác. Git không lưu thư mục trống: khi clone, tự tạo `Evidence/`, `Tools/PECmd/` lúc tải dữ liệu và công cụ.

Trong phiên chạy bằng tài khoản sandbox, Git có cảnh báo khác chủ sở hữu. Các lệnh kiểm tra dùng `git -c safe.directory=C:/Users/user/Documents/GitHub/vmware-project/Lab12 ...` chỉ cho từng lần gọi; không thêm ngoại lệ toàn máy. Khi dùng tài khoản sở hữu thư mục, chạy các lệnh thường ở trên.

Các tệp/thư mục cần xem trước khi đăng, được giữ nguyên:

| Đường dẫn từ Git root | Điều cần xem |
| --- | --- |
| `Cases/Lab12-Data-Leakage/autopsy.db` | Database 117.14 MiB, đã cấu hình LFS; cần stage cùng `.gitattributes` khi người dùng quyết định |
| `Cases/Lab12-Data-Leakage/ModuleOutput/Image Gallery/drawable.db` | Database dẫn xuất Autopsy, 65,536 byte |
| `Cases/Lab12-Data-Leakage/Cache/` | Hiện trống |
| `Cases/Lab12-Data-Leakage/ModuleOutput/keywordsearch/data/solr8_schema2.3/index/segments_1` | Index 69 byte |
| `Cases/Lab12-Data-Leakage/ModuleOutput/keywordsearch/data/solr8_schema2.3/index/write.lock` | Lock 0 byte, không tự xóa |
| `Cases/Lab12-Data-Leakage/Log/autopsy.log.0` đến `.3` | Log có đường dẫn VM, thông tin máy/người dùng |
| `Results/Prefetch/pecmd-console.txt`, `Results/Prefetch/20261118035216_PECmd_2026.10.3_ConsoleLog.txt` | Log PECmd và đường dẫn lịch sử |
| `Results/sync_log.log` | Email nhân vật trong dataset, đường dẫn, thông tin đồng bộ |
| `Cases/Lab12-Data-Leakage/ModuleOutput/PhotoRec Carver/` | Tám `report.xml` kỹ thuật và `run_log.txt` rỗng, có đường dẫn tạm VM |
| `Extracted/Prefetch/Ag*.db`, `*-slack`, `ReadyBoot/*.fx` | Artifact đã trích xuất, không phải tệp tạm của lượt audit |

Chỉ database `autopsy.db` vượt 100 MiB; giữ toàn cây và chỉ bỏ qua năm tệp tải riêng. Chưa chỉnh sửa chứng cứ, log hoặc CSV gốc.

Kiểm tra kỹ thuật: hash ảnh đĩa trước/sau khớp **4/4**; hash `.pf` lịch sử khớp **130/130**; lượt PECmd gốc có bằng chứng **95/95** từ chat và log, summary/timeline mỗi bảng 95 dòng. Script tái hiện giữ nguyên, đã kiểm tra cú pháp và giả lập các nhánh lỗi, đường dẫn có khoảng trắng, hash, console và thư mục riêng từng lần; **chưa chạy lại với PECmd thật** vì thiếu executable. Múi giờ PECmd chưa xác minh, giữ nguyên chuỗi `LastRun` trong CSV.

Báo cáo tổng hợp và bảng ở mục 6 nêu rõ phần đã có và phần cần bổ sung. Đã trích 17 ảnh nguyên từ PDF nguồn, không tạo ảnh thay thế. Repo lưu quy trình, kết quả và minh chứng; bản nộp Word được soạn độc lập và chứa bảng/ảnh để đọc mà không cần mở repo.
