# ĐỐI CHIẾU NGUỒN VÀ BÀN GIAO — LAB 12

Tài liệu Public này ghi nguồn minh chứng, cách xử lý khác biệt và giới hạn bàn giao; **không ghép vào phần thân Phiếu Lab**. Báo cáo hiện hành là [Lab12-Prefetch-report.md](Lab12-Prefetch-report.md). Lượt dàn trang trước từng được ghi nhận in thử bốn trang phần thân A4, 10,5 pt, lề 16 mm; không coi đó là kiểm tra phân trang bản Markdown sau cập nhật. Khi xuất PDF để nộp riêng, kiểm tra lại phần thân và phụ lục theo đề.

Lượt tổng hợp trước đã đọc văn bản, bảng và 17 ảnh nhúng trong ba PDF. Ảnh được lưu kèm bảng nguồn và SHA-256; lần bàn giao hiện tại đối chiếu byte ảnh với bảng nguồn, không sửa ảnh/PDF hoặc bổ sung một kết quả forensic mới. Bản nháp lịch sử giữ nguyên để tham khảo; các ô chờ điền và mô tả nguồn thiếu trong bản nháp không phản ánh báo cáo hiện hành.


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

<a id="handover-checks"></a>
## C. Kiểm tra bàn giao Public — 05/12/2026

**Phạm vi:** cập nhật README, phần hành chính/giới hạn của báo cáo và tài liệu đối chiếu, cùng quy tắc ignore cho dữ liệu chuẩn bị ở local. Không đổi cấu trúc case, script PowerShell, chứng cứ, mã hash, kết quả lịch sử hoặc nội dung artifact. Bản nháp được giữ nguyên và đánh dấu là tài liệu lịch sử trong README; các ô chờ điền ở bản nháp không phải việc đã hoàn thành.

| Kiểm tra | Kết quả / giới hạn |
| --- | --- |
| Trạng thái repository | Trang GitHub truy cập được công khai; nhánh làm việc `main`, remote `https://github.com/dec2609/Lab12.git`. Không thay đổi visibility hoặc remote. |
| Cây thư mục | Đối chiếu với `git ls-files`; tách nội dung tracked khỏi Evidence, Tools, Downloads và các lượt tái hiện chỉ chuẩn bị local. |
| Hash ảnh đĩa | Hai bảng lịch sử khớp SHA-256 **4/4**; SHA-1 trong bảng trước khớp giá trị NIST công bố. Không tải hoặc hash lại E01–E04. |
| Prefetch | Hash **130/130** khớp; **95 không rỗng, 35 rỗng**. Summary và timeline lịch sử mỗi bảng **95 dòng dữ liệu**. Các giá trị đáp án đối chiếu lại từ CSV. |
| Nguồn hình | **17/17** ảnh khớp SHA-256 trong `source-map.json`. Không sửa ảnh; không coi đây là tái kiểm tra các PDF nguồn ngoài repo. |
| Bảo toàn tệp | So SHA-256 trước/sau cập nhật cho **309 tệp** case, artifact, kết quả không phải Markdown, ảnh/bảng nguồn và script; phải giữ nguyên toàn bộ. |
| PowerShell | Parser không có lỗi cú pháp; chạy kiểm tra nhánh thiếu PECmd dừng ở thông báo thiếu executable, không tạo thư mục kết quả mới. Dùng ExecutionPolicy Bypass chỉ cho tiến trình kiểm tra vì policy máy chặn script; không sửa chính sách toàn máy. Không chạy PECmd thật hoặc phân tích lại forensic. |
| Kiểm thử trước đây | Tài liệu cũ ghi nhận giả lập nhánh lỗi/đầu ra, hash, console và đường dẫn có khoảng trắng; lần bàn giao này không chạy lại bộ giả lập hoặc dùng nó làm chứng cứ forensic. |
| LFS | `git lfs fsck` đạt; pointer SHA-256 và size khớp database local **122.830.848 byte**; chỉ `autopsy.db` dùng LFS. Không chuyển thêm tệp sang LFS. Kiểm tra local không thay kiểm tra tải object ở máy giảng viên. |
| Attributes | `-text` giữ nguyên byte case/artifact, CSV/log và ảnh; không thay `.gitattributes` đã đúng. |
| Ignore | Giữ quy tắc cụ thể cũ, bổ sung các thư mục local ở root. **11/11** đường dẫn mẫu (ảnh đổi tên, phụ thuộc PECmd, output mới…) bị ignore; không bỏ tracking dữ liệu lịch sử. |
| Hyperlink | **82** đường dẫn tương đối/anchor trong Markdown hợp lệ; link NIST/danh sách SHA-1, Autopsy, trang công cụ, PECmd và repository Public truy cập được khi rà soát. Không tải các gói dữ liệu/công cụ. |
| Ô chờ điền | Báo cáo hiện hành ghi rõ thông tin chưa có nguồn: giờ tiếp nhận/trích xuất/kiểm tra cuối, PowerShell VM, nhật ký chỉ đọc. Thông tin hành chính để bản nộp riêng; không bịa dữ liệu hoặc áp thông tin Lab2 vào bài nhóm Lab12. |

### Thông tin cá nhân và đường dẫn

README hiện hành bỏ đường dẫn workspace của người biên soạn, ghi chú sandbox, trao đổi nội bộ và hướng dẫn coi repo là riêng tư. Không thêm họ tên đầy đủ/MSSV của các thành viên vào bản Public. Đường dẫn ví dụ dùng tương đối; `C:\Lab12` chỉ còn dùng để giải thích nguồn lịch sử.

Quét mẫu trên tệp văn bản được Git theo dõi không phát hiện chuỗi token GitHub/private key theo các mẫu đã kiểm tra. Có email/tài khoản của dataset trong log/CSV, đường dẫn profile `student` trong Autopsy/PhotoRec và SID trong artifact; giữ nguyên vì đó là nội dung chứng cứ. Ảnh gốc giữ giao diện VM. Database qua LFS vẫn có nội dung công khai; LFS không phải cơ chế ẩn danh.

Đây không phải cam kết đã làm sạch toàn bộ dữ liệu nhạy cảm: chưa kiểm tra sâu mọi binary/database, OCR toàn bộ ảnh hoặc quét toàn bộ lịch sử Git. Git log có thể lưu tên/email tác giả từ commit trước; lượt bàn giao này không viết lại lịch sử. Nếu cần một bộ tài liệu đã che thông tin để phân phối riêng, phải tạo bản dẫn xuất và ghi nguồn/hash riêng, không sửa đè chứng cứ.

### Những việc chưa thể xác nhận

Chưa có nhật ký custody/chỉ đọc đầy đủ, phiên bản PowerShell VM gốc, múi giờ PECmd/UserAssist thống nhất, ảnh chọn đúng CCleaner, truy vấn MP3 đủ phạm vi hoặc payload carved/hive/LNK tương ứng để kiểm tra byte độc lập. Repo chưa chứa PDF cuối của bài nhóm. Các giới hạn này giữ nguyên trong kết luận; không mở rộng đề tài hoặc tuyên bố một kết quả chưa có bằng chứng.
