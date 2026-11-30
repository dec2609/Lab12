# GHI CHÚ RÀ SOÁT — LAB 12

Tệp này phục vụ người rà báo cáo, **không ghép vào phần thân Phiếu Lab khi nộp**. Bản để xuất PDF là [Lab12-Prefetch-report.md](Lab12-Prefetch-report.md); phần thân đã in thử thành bốn trang A4 với cỡ chữ 10,5 pt và lề 16 mm. Các ngắt trang và CSS in nằm trong Markdown; phần mềm xuất khác có thể dàn lại trang, cần kiểm tra bản PDF cuối.

Đã đọc văn bản, bảng và toàn bộ 17 ảnh nhúng trong ba PDF. Ảnh trích xuất được giữ nguyên byte so với ảnh nhúng, có bảng nguồn và SHA-256 riêng; không sửa ba PDF hoặc chứng cứ. Tệp này lưu chi tiết khác biệt, vị trí nguồn và các việc còn lại, giúp phần thân báo cáo giữ đúng giới hạn.


# PHỤ LỤC — NGUỒN, ĐỐI CHIẾU VÀ ẢNH MINH CHỨNG

Phụ lục không tính vào giới hạn bốn trang của phần thân theo mục 1.2. Số trang dưới đây tính từ trang đầu PDF (trang đề in 8–9 và 25–26 trùng số trang PDF). Nguồn nằm cạnh Lab12, không được đổi tên hoặc sửa nội dung:

- **Đề:** `DIGITALFORENSICS_HANDSON_ban_sua.pdf`, 37 trang; mục 1.2–1.3 trang 8–9, Lab 12 trang 25–26. Trang 26 cho phép phân tích PECmd trên Windows VM.
- **A — phần người làm Prefetch:** `Bản sao của DFIR (1).pdf`, 3 trang.
- **B — phần Tuyết:** `Bản sao của DFIR.pdf`, 17 trang.
- **C — phần Trâm:** `BÁO CÁO KẾT QUẢ THỰC HÀNH LAB 12.pdf`, 16 trang.

## A. Nguồn của từng hình đã thống nhất

Ảnh được trích nguyên dữ liệu ảnh nhúng từ PDF, không vẽ lại hoặc sửa nội dung; xem [source-map.json](../Screenshots/Report/source-map.json) để đối chiếu. Các hình đã nhúng ở phần C của phụ lục nên không cần chụp lại những minh chứng đã đủ rõ.

| Hình chung | Nguồn PDF: trang, hình gốc | Nội dung |
| --- | --- | --- |
| 1 | A: trang 1, Hình 1 | Autopsy chọn Google Drive Sync `.pf`, đường dẫn Prefetch |
| 2 | A: trang 2, Hình 2 | Excel: ba chương trình và RunCount/LastRun tới phút |
| 3 | A: trang 3, Hình 3 | Log upload hai tệp, đối chiếu dòng 1417 |
| 4 | B: trang 10, Hình 6 | Lọc CSV: tên EXE, FullPath và RunCount; cột LastRun không hiển thị đầy đủ |
| 5 | B: trang 3, Hình 1 | NTUSER.DAT đúng hồ sơ informant |
| 6 | B: trang 4, Hình 2 | Hive và hai transaction log đã trích xuất |
| 7 | B: trang 5, Hình 3 | Registry Explorer nạp hive, phiên bản 2026.10.2 |
| 8 | B: trang 7, Hình 4 | Eraser.lnk: Run Counter 1, Last Executed 15:12:28 |
| 9 | B: trang 8, Hình 5 | CCleaner.lnk: Run Counter 1, Last Executed 15:15:50 |
| 10 | B: trang 12, Hình 7 | SHA-256 hive và transaction log |
| 11 | B: trang 14, Hình 8 | Cấu hình múi giờ VM; thời gian của bản sao hive |
| 12 | C: trang 4, Hình 1 | Vị trí thư mục Google Drive của informant |
| 13 | C: trang 6, Hình 2 | Mục tên happy_holiday.jpg trong thư mục |
| 14 | C: trang 7, Hình 3 | JPG 0 byte, Unallocated; Internal ID 19142 |
| 15 | C: trang 9, Hình 4 | Eraser.lnk/CCleaner.lnk trong Public Desktop |
| 16 | C: trang 10, Hình 5 | Hex Eraser chứa đường dẫn chương trình cài đặt |
| 17 | C: trang 11, Hình 6 | PNG tại offset 0; chú thích CCleaner nhưng dòng Eraser vẫn được tô xanh — cần làm rõ |

## B. Các điểm khác nhau và cách xử lý khi tổng hợp

| Điểm cần đối chiếu | Kiểm tra và quyết định |
| --- | --- |
| PECmd 2026.11.0 trong B, trang 2 so với log 2026.10.3 | Dùng **2026.10.3** cho lượt tạo CSV đang có; phiên bản B là khai báo của phần đó, chưa có log chứng minh lượt chạy mới. Không sửa log/CSV gốc. |
| Autopsy 4.23.1 và 4.3.0 | Hình A/B ghi 4.23.1, Hình C ghi 4.3.0; giữ phiên bản theo phần thực nghiệm, không gộp thành một phiên bản. |
| Excel hiển thị phút; B có bảng giây nhưng ảnh lọc không hiện LastRun | Bốn giá trị Eraser/CCleaner/Google Drive và bản installer đã kiểm tra bằng CSV gốc; giữ giây từ CSV. |
| UserAssist 1 so với Prefetch 2 | Hai loại số đếm khác nhau; giữ riêng. Last Executed không thay flag LastRun. |
| B viết GUID thiếu ký tự trong đoạn văn | Đọc thanh đường dẫn Hình 8–9: `{F4E57C4B-2036-45F0-A9AB-443BCFE33D9F}`; dùng giá trị trong ảnh. |
| Eraser và Eraser 6.2.0.2962 | Khác tên, đường dẫn, RunCount và LastRun. Chỉ `ERASER.EXE` ở Program Files đối chiếu đích Eraser.lnk; không cộng hai bản ghi. |
| Log JPG 440517 byte so với metadata 0 byte | Log phản ánh hoạt động upload trước đó; C trang 6–7 cho trạng thái mục còn lại. Không nói đã khôi phục nội dung hay không hề tìm thấy tên JPG. |
| MP3 trong log nhưng C chưa tìm thấy | Chỉ kết luận âm tính trong phạm vi tìm kiếm C mô tả; C không có ảnh truy vấn tên MP3/không kết quả để audit lại phạm vi. Nếu muốn chứng minh tìm kiếm toàn bộ ảnh, cần ảnh điều kiện và kết quả tìm kiếm đó. |
| C chú thích Hex CCleaner nhưng vẫn tô xanh Eraser | Giữ nhận xét quan sát được về PNG; không xác nhận thuộc tính đích của CCleaner. Cần chọn lại CCleaner, chụp tên/đường dẫn + Hex offset 0 hoặc trích xuất và hash đúng mục. |
| Tìm theo tên và carving | C ghi tìm theo tên, metadata, Hex; không báo khôi phục carving. CSV carving chỉ cho danh sách 90 jpg, không đối chiếu được payload. Không suy ra đã khôi phục JPG/MP3. |
| Trước/sau ảnh đĩa, hash trích xuất | SHA-1/NIST, SHA-256 bốn phần, hash `.pf` và hash hive là bốn phạm vi riêng. Không dùng hash hive một lần để chứng minh toàn bộ ảnh đĩa nguyên vẹn. |

**Tệp hỗ trợ hiện chưa có trong repo:** `Extracted/UserAssist/NTUSER.DAT`, `ntuser.dat.LOG1`, `ntuser.dat.LOG2`; `Results/UserAssist/registry-sha256.csv`, `prefetch-cross-reference.csv`; tệp LNK trích xuất và payload carved. Có ảnh/bảng trong PDF để tổng hợp nhưng chưa tái kiểm tra byte độc lập được các artifact này. Không tự tạo CSV Registry từ ảnh rồi gọi là bản xuất gốc.

**Ảnh còn hữu ích để bổ sung:** (i) ảnh chọn đúng CCleaner và Hex; (ii) truy vấn tìm MP3 cho thấy điều kiện/phạm vi và kết quả; (iii) hash ảnh trước/sau và thao tác chỉ đọc nếu muốn đủ chuỗi tiếp nhận theo rubric. Nếu không thực hiện thêm phần mở rộng, giữ kết luận có giới hạn như phần thân; không cần tạo ảnh carving để chứng minh một kết quả chưa có.
