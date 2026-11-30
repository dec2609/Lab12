# Phiếu Lab 12 — Prefetch (bản nháp)

**Trạng thái:** nháp ngày 30/11/2026, chưa phải bản nộp cuối. Các ô `[CẦN BỔ SUNG]` chưa có chứng cứ hoặc thông tin để điền. Bố cục bảy phần được khôi phục từ hướng dẫn Phiếu Lab trong lịch sử chat nội bộ; chưa tìm thấy bản Phiếu/PDF gốc để xác nhận từng câu hỏi và định dạng. Khi có mẫu gốc, đối chiếu lại trước khi xuất PDF (hướng dẫn trong chat nêu tối đa 4 trang, ảnh phụ lục không tính).

## 1. Thông tin chung

| Trường | Nội dung |
| --- | --- |
| Bài | Lab 12 — phân tích dấu vết thực thi bằng Prefetch |
| Nhóm, lớp, thành viên/MSSV | [CẦN BỔ SUNG] |
| Phân công | Người làm chính: Prefetch và log upload; bạn 2: UserAssist; bạn 3: Hex LNK và carving — [CẦN BỔ SUNG tên và xác nhận sản phẩm] |
| Case | NIST CFReDS Data Leakage Case, ảnh Personal Computer (PC), EnCase E01–E04 |
| Câu hỏi | Chương trình nào có dấu vết thực thi, RunCount và LastRun là gì? Nguồn bổ sung củng cố được điều gì và còn giới hạn nào? |
| Git root bàn giao | Thư mục Lab12 có README; `vmware-project` và chat TXT nằm ngoài repo |

## 2. Tiếp nhận và bảo toàn chứng cứ

Nguồn và cách tải: xem [README](../README.md), mục 2. Bộ ảnh Windows 7 gồm đủ `cfreds_2015_data_leakage_pc.E01`–`.E04` đặt cùng nhau trong `Evidence/`. Ảnh đĩa không nằm trong repo, cần tự tải để tái trích xuất.

Đã đọc [hash trước](image-hashes-before.csv) và [hash sau](image-hashes-after.csv), ghép theo tên từng phần và kiểm tra thuật toán SHA-256 ở bảng sau. Kết quả **4/4 cặp khớp**:

| Phần | SHA-256 trước = sau |
| --- | --- |
| E01 | `E6365E44F1004252171ACB73E6779BE05277CBD57D09D7FEBED22D2463A956A9` |
| E02 | `3BC1C1CAB227031E0A209972511D1E030F7CB60B76A89DB0DB7B412F56B660DF` |
| E03 | `F45A0CD89B1F1A6A805771014F2DCEF42497BA421C7EDF1597EE50B5CA6C0B3C` |
| E04 | `33CD294E44BE91C5147296675FDBB40C270471480C4A1998D3A59FEA3D944099` |

Đây là đối chiếu hai bảng lịch sử, chưa phải tính hash lại bộ ảnh trên máy thật vì `Evidence/` đang trống. SHA-1 trong bảng trước khớp bảng NIST theo lượt audit; SHA-256 là hash từng tệp phân đoạn do lab lưu, không phải hash nội dung toàn ổ đĩa do NIST công bố.

Hash [130 tệp Prefetch](Prefetch/prefetch-sha256.csv) cũng khớp **130/130** với bản trích xuất hiện có: 95 tệp không rỗng và 35 tệp 0 byte. Không đồng nhất phép kiểm hash này với số lượng PECmd phân tích.

## 3. Công cụ, môi trường và thời gian

| Công cụ/môi trường | Xác minh |
| --- | --- |
| Windows 11 VM | Môi trường thao tác trong chat gốc; hệ điều hành trong ảnh chứng cứ là Windows 7 |
| Autopsy 4.23.1 | [Tệp case](../Cases/Lab12-Data-Leakage/Lab12-Data-Leakage.aut) và log |
| PECmd 2026.10.3 | [Console gốc](Prefetch/pecmd-console.txt) |
| PowerShell của VM | [CẦN BỔ SUNG phiên bản nếu có nhật ký] |
| Script tái hiện | [run-pecmd.ps1](../scripts/run-pecmd.ps1): đã kiểm tra cú pháp và giả lập; **chưa chạy lại bằng PECmd thật** do không có executable |

Giữ nguyên `LastRun` và `RunTime` từ CSV, chưa gán UTC hoặc giờ Việt Nam. Log Google Drive có offset `-0400`; không so trực tiếp với giờ PECmd trước khi xác minh múi giờ. `SourceCreated/SourceModified` của bản trích xuất năm 2026 không phải thời điểm thực thi trong vụ việc năm 2015.

## 4. Nhật ký điều tra và tái hiện

| Bước | Bằng chứng/trạng thái |
| --- | --- |
| Tải đủ E01–E04, tính SHA-1 và SHA-256 | Chat gốc có bốn dòng `NISTMatch=True`; hai bảng hash được lưu trong Results |
| Mở ảnh PC bằng Autopsy | Case hiện có; vị trí cần xem là `vol3/Windows/Prefetch` |
| Trích xuất cả thư mục Prefetch | Đích lịch sử `C:\Lab12\Extracted`, các tệp nằm dưới `Extracted/Prefetch/` |
| Tính hash các `.pf` | 130 bản ghi trong CSV hash; audit lại khớp 130/130 |
| Phân tích NIST | Log và đầu ra người dùng trong chat ghi `Processed 95 out of 95 files in 17.5803 seconds`; summary và timeline hiện đều có 95 dòng |
| Rà soát mở rộng | Có `sync_log.log`, CSV carving và tám XML PhotoRec; chưa có PDF UserAssist, ảnh Hex LNK hoặc tệp carved thực để kiểm chứng |

Lệnh PECmd gốc được xác nhận bằng `Command line` trong log:

```powershell
$pecmd = 'C:\Lab12\Tools\PECmd\PECmd.exe'
$pfRoot = 'C:\Lab12\Extracted'
$result = 'C:\Lab12\Results\Prefetch'
& $pecmd -d $pfRoot --csv $result --csvf 'prefetch-summary.csv' |
    Tee-Object -FilePath (Join-Path $result 'pecmd-console.txt')
```

Đây là đường dẫn lịch sử, không chạy khối trên trên máy mới. Để tái hiện, từ Git root dùng `powershell.exe -NoProfile -File .\scripts\run-pecmd.ps1` theo README. Script suy ra thư mục Lab12, ghi kết quả mới vào `Results/Prefetch/runs/<mã-lần-chạy>/` để giữ nguyên CSV gốc. Pilot 7-Zip dùng `PECmd -f` trên mẫu Windows 11 là thử nghiệm khác, không gộp vào 95 bản ghi NIST.

## 5. Bảng kết quả và minh chứng

Nguồn: [summary](Prefetch/prefetch-summary.csv) và [timeline](Prefetch/prefetch-summary_Timeline.csv). Các hàng sau có `ParsingError=False`:

| ExecutableName | RunCount | LastRun nguyên CSV | Tệp `.pf` trong `Extracted/Prefetch/` |
| --- | ---: | --- | --- |
| CCLEANER64.EXE | 2 | 2015-03-25 15:15:50 | `CCLEANER64.EXE-779BD542.pf` |
| ERASER.EXE | 2 | 2015-03-25 15:13:30 | `ERASER.EXE-CE61944A.pf` |
| GOOGLEDRIVESYNC.EXE | 2 | 2015-03-25 15:21:31 | `GOOGLEDRIVESYNC.EXE-841A0D94.pf` |
| WINWORD.EXE | 3 | 2015-03-25 15:24:48 | `WINWORD.EXE-CECBA770.pf` |

Những hàng này hỗ trợ nhận định có dấu vết thực thi các chương trình nêu trên. Chúng chưa chứng minh người trực tiếp thao tác, tài liệu đã đọc, chức năng xóa đã dùng hoặc việc rò rỉ dữ liệu.

**Google Drive:** [sync_log.log](sync_log.log), dòng **1417**, ghi lúc **2015-03-23 16:32:45,415 -0400**: `Worker successfully completed`, `Direction.UPLOAD`, `Action.CREATE` cho `happy_holiday.jpg` (440517 byte) và `do_u_wanna_build_a_snow_man.mp3` (6844294 byte). Đây là dấu vết trong log client về hoàn thành thao tác tạo theo hướng upload, không tự chứng minh hai tệp là bí mật của công ty hoặc người nào thao tác. Dòng **1633** là `Direction.UPLOAD`, `Action.DELETE` của `happy_holiday.jpg`; không trình bày dòng này như upload nội dung mới. Chưa đối chiếu phía máy chủ hoặc nội dung hai tệp. Không ghép thời gian log với LastRun PECmd khi chưa xác minh múi giờ.

**UserAssist/LNK:** [CẦN BỔ SUNG] PDF của bạn 2, ảnh Hex LNK của bạn 3, đường dẫn artifact trong ảnh, tài khoản liên quan, trường được giải mã, công cụ/phiên bản và bảng đối chiếu. Chưa có đủ tệp để nêu kết luận từ hai nguồn này. Việc phân công không phải bằng chứng đã hoàn thành.

**Carving:** [carved-vol3.csv](carved-vol3.csv) có **90 mục, tất cả phần mở rộng jpg**; có tám `report.xml` trong [đầu ra PhotoRec](../Cases/Lab12-Data-Leakage/ModuleOutput/PhotoRec%20Carver/). Phạm vi audit là danh sách và XML kỹ thuật; không có payload carved để mở nội dung hoặc so hash. **Chưa xác nhận khôi phục được hai tệp mục tiêu.** [CẦN BỔ SUNG] tên hai tệp mục tiêu, ảnh thao tác của bạn 3, tệp khôi phục thật và phương pháp nhận dạng/đối chiếu. Không suy ra danh tính tệp chỉ từ tên do carver sinh.

Ảnh và tài liệu còn thiếu — tên đích đề xuất từ Git root, chưa tạo tệp hoặc liên kết giả:

| Người cung cấp | Tệp cần đặt |
| --- | --- |
| Người làm chính: Autopsy chọn `.pf` và thấy đường dẫn | `Screenshots/01-prefetch-in-autopsy.png` |
| Người làm chính: Excel hiện `RunCount`/`LastRun` | `Screenshots/02-prefetch-excel.png` |
| Người làm chính: log upload với dòng/tên tệp liên quan | `Screenshots/03-google-drive-upload.png` |
| Bạn 2: PDF UserAssist | `Results/UserAssist-report.pdf` |
| Bạn 3: ảnh Hex LNK | `Screenshots/04-lnk-hex.png` |
| Bạn 3: ảnh carving | `Screenshots/05-carving.png` |
| Bạn 3: payload carved nếu có | `Extracted/Carving/` kèm hash và nguồn trích xuất |

## 6. Câu hỏi giải thích và giới hạn

1. **Prefetch cho biết gì?** Tên executable, đường dẫn và bộ đếm/mốc thực thi được artifact lưu. Ví dụ CCleaner có RunCount 2 và LastRun như bảng. Cần thêm nguồn độc lập để xác định người dùng hoặc hành động cụ thể.
2. **RunCount có giới hạn gì?** Đây là giá trị trong artifact tại thời điểm thu, không tự chứng minh đầy đủ lịch sử thực thi. Pilot 7-Zip được bàn trong chat là thí nghiệm riêng; chưa có bộ tệp pilot trong repo này để kiểm chứng lại các số đếm đó. Không dùng 130 hash để diễn giải RunCount hoặc số tệp được PECmd xử lý.
3. **Nguồn nào củng cố nhận định?** Log Google Drive bổ sung hoạt động đồng bộ cụ thể theo dòng đã trích. UserAssist/LNK còn chờ chứng cứ. Carving hiện chỉ có danh sách/nhật ký, chưa đủ để chứng minh khôi phục hoặc nhận dạng hai tệp. Trình bày phần mở rộng tách khỏi kết quả Prefetch chính.

## 7. Kiểm tra lại và việc cần hoàn tất

- Hash trước/sau ảnh đĩa: **4/4 khớp giữa hai CSV**; cần tải lại ảnh và tính hash nếu muốn kiểm tra trực tiếp trên bộ ảnh đang sử dụng.
- Hash artifact Prefetch: **130/130 khớp**; giữ nguyên cả 35 tệp rỗng. Phân tích gốc **95/95** có bằng chứng từ log/chat; chưa chạy lại script mới bằng PECmd thật.
- Chứng cứ và kết quả gốc giữ nguyên; output tái hiện phải ghi vào thư mục mới. Database Autopsy giữ bằng LFS theo `.gitattributes` tại Git root.
- [CẦN BỔ SUNG] thông tin nhóm, mẫu Phiếu Lab gốc, năm ảnh và PDF ở bảng trên, kết quả kiểm chứng chéo có nguồn, tên tệp carving mục tiêu và xác minh múi giờ.
- Sau khi bổ sung, thay các ô chờ bằng dữ kiện có nguồn, cập nhật liên kết README và xuất bản nhóm hoàn chỉnh. Không dùng bản nháp này để tuyên bố đã đủ bộ minh chứng.
