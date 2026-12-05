<style>
@media print {
  @page { size: A4; margin: 16mm; }
  body { font-family: Arial, sans-serif; font-size: 10.5pt; line-height: 1.23; }
  h1 { font-size: 15pt; } h2 { font-size: 12pt; } h3 { font-size: 11pt; }
  h1, h2, h3 { margin: 8pt 0 5pt; break-after: avoid; }
  p { margin: 5pt 0; } table { border-collapse: collapse; width: 100%; font-size: 9pt; }
  th, td { border: 1px solid #888; padding: 4px; vertical-align: top; overflow-wrap: anywhere; }
  tr, img { break-inside: avoid; } code { font-size: 8.5pt; overflow-wrap: anywhere; }
  .page-break, .appendix-figure { break-before: page; page-break-before: always; }
  img { max-width: 100%; height: auto; } a { color: inherit; text-decoration: none; }
}
</style>

# PHIẾU LAB 12 — PREFETCH: BẰNG CHỨNG THỰC THI

## 1. Thông tin chung

**Bản Public của bài thực hành nhóm Lab12.** Thông tin hành chính (họ tên đầy đủ, MSSV, lớp, số nhóm) được hoàn thiện trong bản nộp riêng cho giảng viên, không công bố thêm ở đây. **Thời gian thực hiện:** giữ theo từng dấu mốc nguồn ở mục 4; chưa đủ nhật ký để xác định một ngày thực hiện chung. **Bộ chứng cứ:** NIST CFReDS Data Leakage Case, ảnh PC Windows 7, EnCase E01–E04.

Ba mục tiêu bàn giao: **Integrity** (giữ nguyên và đối chiếu hash), **Reproducibility** (quy trình, công cụ và script chạy lại), **Traceability** (kết luận liên kết tới artifact, CSV/log và hình). Xem [README](../README.md) và [kiểm tra bàn giao](Lab12-report-review-notes.md#handover-checks).

Đã đối chiếu trực tiếp đề `DIGITALFORENSICS_HANDSON_ban_sua.pdf`: Lab 12 trang 25–26; mẫu Phiếu Lab mục 1.2 trang 8; bộ chứng cứ mục 1.3 trang 8–9. **LastRun là flag**. Prefetch là phần chính; UserAssist/LNK, Google Drive và carving là kiểm chứng mở rộng. Phần thân dự kiến bốn trang, phụ lục tách riêng; cần kiểm tra phân trang khi xuất PDF sau cập nhật. Nguồn A/B/C và số hình thống nhất được khai báo ở phụ lục.

## 2. Tiếp nhận chứng cứ

Tên đầy đủ các phần là `cfreds_2015_data_leakage_pc.E01` đến `.E04`. [Bảng tiếp nhận](image-hashes-before.csv) ghi SHA-1 đối chiếu NIST đều `NISTMatch=True`; đây là thuật toán hash công bố, khác SHA-256 do nhóm tính cho từng tệp phân đoạn. SHA-256 khi nhận và [sau phân tích](image-hashes-after.csv) đã được ghép theo tên và đối chiếu **4/4 khớp**:

| Phần | Kích thước (byte) | SHA-256 lúc nhận = sau phân tích |
| --- | ---: | --- |
| E01 | 2147463521 | `E6365E44F1004252171ACB73E6779BE05277CBD57D09D7FEBED22D2463A956A9` |
| E02 | 2147452984 | `3BC1C1CAB227031E0A209972511D1E030F7CB60B76A89DB0DB7B412F56B660DF` |
| E03 | 2147469124 | `F45A0CD89B1F1A6A805771014F2DCEF42497BA421C7EDF1597EE50B5CA6C0B3C` |
| E04 | 1382823825 | `33CD294E44BE91C5147296675FDBB40C270471480C4A1998D3A59FEA3D944099` |

Đây là đối chiếu **hai bảng đã lưu**, không phải tính lại ảnh đĩa tại lần tổng hợp: `Evidence/` hiện trống. Hash [Prefetch trích xuất](Prefetch/prefetch-sha256.csv) là phép kiểm khác: 130/130 tệp hiện có khớp, gồm 35 tệp rỗng. Hash Registry ở B, trang 12, Hình 7 chỉ ghi nhận bản trích xuất, chưa có hash độc lập của hive trong ảnh để so sánh. **Giới hạn hồ sơ:** chưa có nhật ký tiếp nhận đầy đủ và minh chứng cách bảo đảm chỉ đọc; hash khớp không thay thế minh chứng thao tác chỉ đọc theo đề.

## 3. Công cụ, phiên bản và múi giờ hiển thị

| Công cụ | Phiên bản/căn cứ | Quy tắc thời gian |
| --- | --- | --- |
| Autopsy | A/B và case đã lưu: **4.23.1**; ảnh phần Trâm: **4.3.0** | A/B hiển thị **PDT**; phần Trâm hiển thị **UTC** trên danh sách tệp; đây là metadata hệ thống tệp |
| PECmd | Log sinh CSV gốc: **2026.10.3**; B trang 2 khai **2026.11.0**, chưa có log lượt đó | Giữ nguyên `LastRun`/`RunTime` CSV, chưa gán múi giờ |
| Registry Explorer | **2026.10.2**, Hình 7–9 | Giữ nguyên Last Executed; chưa xác minh cách chuẩn hóa giữa công cụ và PECmd |
| Windows 11 VM, PowerShell | Hình 11: VM đặt `Pacific Standard Time`, BaseUtcOffset `-08:00`; **phiên bản PowerShell của VM gốc chưa được xác minh** | Cấu hình VM không tự chứng minh múi giờ hệ thống gốc hoặc timestamp của công cụ |

Log Google Drive ghi rõ `-0400`, nên giữ offset này. Không quy đổi giờ PECmd từ múi giờ VM, không dùng thời gian tạo/sửa bản trích xuất năm 2026 làm giờ vụ việc năm 2015.

<div class="page-break"></div>

## 4. Nhật ký điều tra

Thời gian dưới đây là dấu mốc nguồn, **không phải** timestamp thực thi chương trình; chưa điền các giờ thao tác không có nhật ký.

| Thời gian theo nguồn | Thao tác/lệnh | Kết quả | Hình/căn cứ |
| --- | --- | --- | --- |
| Chưa có timestamp tiếp nhận trong nguồn bàn giao | Tính SHA-1 và SHA-256 E01–E04 | Bốn `NISTMatch=True`; lưu bảng trước | `image-hashes-before.csv` |
| Chưa có timestamp thao tác trích xuất | Autopsy: `vol3/Windows/Prefetch` → Extract | Bản sao dưới `Extracted/Prefetch/` | Hình 1 |
| Tên log: `20261118035216`, múi giờ chưa rõ | `PECmd.exe -d C:\Lab12\Extracted --csv C:\Lab12\Results\Prefetch --csvf prefetch-summary.csv` | **Processed 95 out of 95 files**, summary/timeline đều 95 dòng | Console gốc; Hình 2, 4 |
| 29/11/2026, theo ngày chụp VM ở B | Trích `Users/informant/NTUSER.DAT`, đọc UserAssist, tính SHA-256 | Hai mục shortcut; ghi hash hive/log | Hình 5–11 |
| 29–30/11/2026, theo ngày chụp VM ở C | Duyệt Google Drive và Public Desktop; xem metadata/Hex | JPG có dấu vết tên; đích Eraser đọc được | Hình 12–17 |
| Chưa có timestamp kiểm tra cuối | Tính SHA-256 ảnh sau phân tích | Ghép tên với bảng trước: 4/4 khớp | `image-hashes-after.csv` |

Lệnh trên là lượt NIST gốc, tách khỏi pilot 7-Zip Windows 11. Script [run-pecmd.ps1](../scripts/run-pecmd.ps1) dùng đường dẫn tương đối, ghi lần mới vào thư mục riêng; đã kiểm tra cú pháp và giả lập, **chưa chạy lại bằng PECmd thật** trên bản repo do thiếu executable.

## 5. Bảng đáp án

### 5.1. Chương trình nào đã chạy, lần cuối khi nào, bao nhiêu lần?

Nguồn quyết định giá trị: [prefetch-summary.csv](Prefetch/prefetch-summary.csv), đối chiếu [timeline](Prefetch/prefetch-summary_Timeline.csv); ba hàng có `ParsingError=False`. Quy ước **P = `vol3/Windows/Prefetch/`** trong ảnh `cfreds_2015_data_leakage_pc.E01`; ghép P với tên `.pf` dưới đây để có vị trí đầy đủ.

| Chương trình/EXE | LastRun — flag (nguyên CSV) | RunCount | Vị trí `.pf` trong ảnh | Hình | Giải thích |
| --- | --- | ---: | --- | --- | --- |
| Google Drive Sync — `GOOGLEDRIVESYNC.EXE` | **2015-03-25 15:21:31** | **2** | P + `GOOGLEDRIVESYNC.EXE-841A0D94.pf` | 1–2 | Có dấu vết thực thi ứng dụng đồng bộ |
| Eraser — `ERASER.EXE` | **2015-03-25 15:13:30** | **2** | P + `ERASER.EXE-CE61944A.pf` | 2, 4 | Dấu vết EXE cài đặt, chưa biết tác vụ đã dùng |
| CCleaner — `CCLEANER64.EXE` | **2015-03-25 15:15:50** | **2** | P + `CCLEANER64.EXE-779BD542.pf` | 2, 4 | Dấu vết thực thi, chưa chứng minh đã xóa dữ liệu |

Ảnh Excel chỉ hiển thị tới phút; lấy **giây từ CSV**, không coi phút hiển thị là dữ liệu mâu thuẫn. Hình 4 xác nhận tên/đường dẫn và số đếm, nhưng không hiện đầy đủ cột LastRun. Không cộng bản `ERASER 6.2.0.2962.EXE` (RunCount 1, LastRun `2015-03-25 14:50:14`, đường dẫn `Users/informant/Desktop/Download/`) vào `ERASER.EXE` trong `Program Files/Eraser/`.

<div class="page-break"></div>

### 5.2. UserAssist và shortcut bổ sung ngữ cảnh gì?

B, trang 3–8, Hình 1–5 gốc (Hình 5–9 chung): hive `vol3/Users/informant/NTUSER.DAT`; khóa `Software\Microsoft\Windows\CurrentVersion\Explorer\UserAssist\{F4E57C4B-2036-45F0-A9AB-443BCFE33D9F}\Count`. GUID lấy từ thanh đường dẫn trong ảnh, sửa lỗi thiếu ký tự trong văn bản B.

| Mục UserAssist trong hive informant | Run Counter | Last Executed (nguyên công cụ) | Đối chiếu Prefetch |
| --- | ---: | --- | --- |
| `C:\Users\Public\Desktop\Eraser.lnk` | **1** | **2015-03-25 15:12:28** | `ERASER.EXE`: RunCount **2**, LastRun **15:13:30** cùng ngày |
| `C:\Users\Public\Desktop\CCleaner.lnk` | **1** | **2015-03-25 15:15:50** | `CCLEANER64.EXE`: RunCount **2**, LastRun **15:15:50** cùng ngày |

Đây là **hai cơ chế đếm khác nhau**, không sửa 1 thành 2 hoặc cộng chúng. UserAssist bổ sung liên hệ với **hồ sơ informant**, không định danh chắc chắn người trực tiếp thao tác. Mốc Eraser khác và mốc CCleaner giống nhau về chuỗi hiển thị; chưa đủ cơ sở kết luận thứ tự hay cùng sự kiện khi chưa chuẩn hóa múi giờ.

Hình 15–16 (C, trang 9–10, Hình 4–5) có `vol3/Users/Public/Desktop/Eraser.lnk`, 1747 byte, Unallocated; Hex chứa `C:\Program Files\Eraser\Eraser.exe`, khớp phần đường dẫn `PROGRAM FILES\ERASER\ERASER.EXE` trong FullPath Prefetch. Đó là kiểm chứng đích liên quan, không chứng minh lần chạy bắt nguồn từ shortcut này.

Với `CCleaner.lnk` (822 byte, Unallocated), C trang 11, Hình 6 chú thích dữ liệu đầu là `89 50 4E 47 0D 0A 1A 0A` (PNG). **Đích shortcut chưa xác minh được.** Hình 17 vẫn tô xanh dòng **Eraser.lnk** trong danh sách dù chú thích là CCleaner: cần ảnh chụp chọn đúng CCleaner để xác nhận dữ liệu đang xem thuộc mục nào; chưa quy kết dữ liệu PNG chắc chắn thuộc CCleaner.lnk.

### 5.3. Từ Prefetch tới log và các tệp Google Drive còn lại

`FilesLoaded` của Google Drive Sync dẫn tới `\DEVICE\HARDDISKVOLUME2\USERS\INFORMANT\APPDATA\LOCAL\GOOGLE\DRIVE\USER_DEFAULT\SYNC_LOG.LOG`. Bản trích là [sync_log.log](sync_log.log); vị trí trong ảnh: `vol3/Users/informant/AppData/Local/Google/Drive/user_default/sync_log.log` (A trang 2–3; Hình 3).

| Sự kiện trong log client ngày 23/03/2015, offset `-0400` | Vị trí/căn cứ | Ý nghĩa |
| --- | --- | --- |
| **16:32:45,415**: `Worker successfully completed`, `Direction.UPLOAD`, `Action.CREATE` | Dòng **1417**, Hình 3 | Upload hai tệp: `happy_holiday.jpg` **440517 byte**, `do_u_wanna_build_a_snow_man.mp3` **6844294 byte** |
| **16:42:20,072**: `Direction.UPLOAD`, `Action.DELETE` | Dòng **1633**, JPG | Log ghi đồng bộ thao tác xóa JPG |
| **16:42:22,709**: `Direction.UPLOAD`, `Action.DELETE` | Dòng **1640**, MP3 | Log ghi đồng bộ thao tác xóa MP3 |

Upload ngày 23/03 và LastRun ngày 25/03 là **các sự kiện riêng**, không đồng nhất. Không gọi `Action.DELETE` là upload nội dung mới; log client chưa thay thế xác nhận máy chủ hoặc chứng minh tính nhạy cảm của tệp.

Phần Trâm (C trang 4–8, Hình 1–3; Hình 12–14 chung) tìm thấy **dấu vết tên** `vol3/Users/informant/Google Drive/happy_holiday.jpg`, Size **0 byte**, File Name Allocation **Unallocated**; chưa xác nhận nội dung. Với MP3, C trang 8 và 13–15 ghi **chưa tìm thấy mục phù hợp trong phạm vi tìm kiếm đã thực hiện**. Không diễn giải thành “hai tệp đều không có dấu vết”, “đã khôi phục” hoặc “chưa từng tồn tại”.

<div class="page-break"></div>

### 5.4. Phạm vi carving và khả năng khôi phục

[carved-vol3.csv](carved-vol3.csv) có **90 mục, tất cả phần mở rộng jpg**; [đầu ra PhotoRec](../Cases/Lab12-Data-Leakage/ModuleOutput/PhotoRec%20Carver/) có tám `report.xml`. Đây là lượt kiểm tra **danh sách và nhật ký carving**, không có payload để nhận dạng nội dung/hash với hai tệp mục tiêu. C **không có mục hoặc ảnh chứng minh khôi phục bằng carving**. Không biến kết quả tìm theo tên của Trâm thành kết quả carving. **Chưa xác nhận khôi phục nội dung JPG hoặc MP3**; đây là giới hạn của phần mở rộng, không phải flag chính của Lab 12.

## 6. Ba câu hỏi giải thích bắt buộc

**1. Prefetch chứng minh được gì, có xác định ai chạy không?** Các bản ghi `.pf` và kết quả PECmd hỗ trợ chương trình đã được thực thi, số đếm và mốc thực thi cuối được artifact lưu. Flag là **LastRun**, không phải Created/Modified của `.pf`. Prefetch không tự chứng minh tài khoản hay cá nhân trực tiếp chạy, chức năng đã dùng hoặc ý đồ. UserAssist trong hive informant thu hẹp ngữ cảnh hồ sơ, vẫn không đồng nhất hồ sơ với một con người.

**2. Vì sao RunCount không chính xác tuyệt đối?** Đây là bộ đếm của cơ chế Prefetch trên artifact còn lại, không phải nhật ký mọi lần tạo tiến trình. Artifact có thể bị xóa/tạo lại, bị thay thế hoặc không được cập nhật đầy đủ; cấu hình có thể tắt Prefetch. Windows 7 lưu một mốc LastRun, không lưu toàn bộ các lần chạy; vì thế RunCount 2 và PreviousRun trống không mâu thuẫn. UserAssist theo dõi những tương tác riêng nên Run Counter 1 không bác bỏ Prefetch 2. Chưa xác định các cơ chế mất/cập nhật nào thực sự xảy ra trong case này.

**3. Kết hợp nguồn nào để củng cố kết luận?** UserAssist/NTUSER.DAT cho ngữ cảnh hồ sơ; LNK hợp lệ bổ sung đường dẫn đích; Amcache có thể bổ sung thông tin executable nhưng chưa được phân tích ở đây. Thực tế nhóm có UserAssist Eraser/CCleaner (Hình 8–9), Hex Eraser (Hình 16), và Google Drive log (Hình 3). Mỗi nguồn giữ riêng ý nghĩa, số đếm và múi giờ. Không có căn cứ để kết luận Eraser/CCleaner đã xóa hai tệp nêu trong log.

## 7. Toàn vẹn sau phân tích và kết luận

SHA-256 E01–E04 trong hai bảng **khớp 4/4**, giá trị đầy đủ ở mục 2. Prefetch trích xuất khớp hash lịch sử **130/130**, tách khỏi lượt PECmd gốc **95/95**; không ghi “PECmd phân tích 130 tệp”. Hash Registry trong Hình 10 chỉ xác nhận trạng thái bản trích xuất tại lúc tính; hive/CSV Registry chưa có trong repo để kiểm tra lại.

**Đã chứng minh trong phạm vi nguồn:** ba EXE có dấu vết thực thi và flag như bảng 5.1; hồ sơ informant có UserAssist hai shortcut theo ảnh Tuyết; log ghi upload và đồng bộ xóa hai tên tệp; ảnh Trâm cho thấy mục JPG 0 byte, Unallocated. **Chưa chứng minh:** người trực tiếp chạy, tác vụ xóa của Eraser/CCleaner, tính mật của dữ liệu, đích CCleaner.lnk, khôi phục đầy đủ hai tệp hoặc thứ tự liên nguồn khi chưa xác minh múi giờ.

**Phạm vi bàn giao:** thông tin hành chính thuộc bản nộp riêng; giờ tiếp nhận/thao tác, phiên bản PowerShell và minh chứng chỉ đọc chưa có đủ nguồn xác nhận. Ảnh CCleaner Hex vẫn cần làm rõ nếu muốn kết luận thêm. Các điểm này được công bố là giới hạn, không thay bằng mốc giờ hoặc kết quả suy đoán. Đã có ảnh Prefetch, Excel, upload, UserAssist, Eraser Hex và metadata JPG trong phụ lục. Giữ nguyên PDF nguồn, CSV, log và chứng cứ; bản Markdown không thay thế kiểm tra phân trang PDF nộp riêng.

<div class="page-break"></div>

# PHỤ LỤC — ẢNH MINH CHỨNG

Phụ lục không tính vào giới hạn bốn trang của phần thân theo mục 1.2. Số trang dưới đây tính từ trang đầu PDF (trang đề in 8–9 và 25–26 trùng số trang PDF). Nguồn nằm cạnh Lab12, không được đổi tên hoặc sửa nội dung:

- **Đề:** `DIGITALFORENSICS_HANDSON_ban_sua.pdf`, 37 trang; mục 1.2–1.3 trang 8–9, Lab 12 trang 25–26. Trang 26 cho phép phân tích PECmd trên Windows VM.
- **A — phần người làm Prefetch:** `Bản sao của DFIR (1).pdf`, 3 trang.
- **B — phần Tuyết:** `Bản sao của DFIR.pdf`, 17 trang.
- **C — phần Trâm:** `BÁO CÁO KẾT QUẢ THỰC HÀNH LAB 12.pdf`, 16 trang.




### Hình 1. Prefetch Google Drive Sync — A, trang 1, Hình 1

![Hình 1](../Screenshots/Report/fig-01.png)

<div class="appendix-figure"></div>

### Hình 2. Bảng CSV trong Excel — A, trang 2, Hình 2

![Hình 2](../Screenshots/Report/fig-02.png)

<div class="appendix-figure"></div>

### Hình 3. Upload hoàn tất hai tệp — A, trang 3, Hình 3

![Hình 3](../Screenshots/Report/fig-03.png)

<div class="appendix-figure"></div>

### Hình 4. Prefetch Eraser và CCleaner — B, trang 10, Hình 6

![Hình 4](../Screenshots/Report/fig-04.png)

<div class="appendix-figure"></div>

### Hình 5. Hive của informant — B, trang 3, Hình 1

![Hình 5](../Screenshots/Report/fig-05.png)

<div class="appendix-figure"></div>

### Hình 6. Registry đã trích xuất — B, trang 4, Hình 2

![Hình 6](../Screenshots/Report/fig-06.png)

<div class="appendix-figure"></div>

### Hình 7. Nạp hive — B, trang 5, Hình 3

![Hình 7](../Screenshots/Report/fig-07.png)

<div class="appendix-figure"></div>

### Hình 8. UserAssist Eraser.lnk — B, trang 7, Hình 4

![Hình 8](../Screenshots/Report/fig-08.png)

<div class="appendix-figure"></div>

### Hình 9. UserAssist CCleaner.lnk — B, trang 8, Hình 5

![Hình 9](../Screenshots/Report/fig-09.png)

<div class="appendix-figure"></div>

### Hình 10. Hash Registry — B, trang 12, Hình 7

![Hình 10](../Screenshots/Report/fig-10.png)

<div class="appendix-figure"></div>

### Hình 11. Múi giờ VM — B, trang 14, Hình 8

![Hình 11](../Screenshots/Report/fig-11.png)

<div class="appendix-figure"></div>

### Hình 12. Thư mục Google Drive — C, trang 4, Hình 1

![Hình 12](../Screenshots/Report/fig-12.png)

<div class="appendix-figure"></div>

### Hình 13. Dấu vết tên JPG — C, trang 6, Hình 2

![Hình 13](../Screenshots/Report/fig-13.png)

<div class="appendix-figure"></div>

### Hình 14. JPG 0 byte, Unallocated — C, trang 7, Hình 3

![Hình 14](../Screenshots/Report/fig-14.png)

<div class="appendix-figure"></div>

### Hình 15. Public Desktop — C, trang 9, Hình 4

![Hình 15](../Screenshots/Report/fig-15.png)

<div class="appendix-figure"></div>

### Hình 16. Đường dẫn Eraser trong Hex — C, trang 10, Hình 5

![Hình 16](../Screenshots/Report/fig-16.png)

<div class="appendix-figure"></div>

### Hình 17. PNG, cần xác nhận lại mục đang chọn — C, trang 11, Hình 6

Ảnh gốc được giữ nguyên. Chú thích nguồn nói CCleaner.lnk, nhưng danh sách vẫn tô xanh Eraser.lnk; không dùng ảnh này để khẳng định đích CCleaner.

![Hình 17](../Screenshots/Report/fig-17.png)
