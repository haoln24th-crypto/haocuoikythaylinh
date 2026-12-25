[H2] Phân tích và thiết kế hệ thống theo hướng cấu trúc

[H3] Sơ đồ phân cấp chức năng

Dựa trên danh mục yêu cầu chức năng đã xác lập ở mục 2.1.6 và quy tắc phân rã từ trên xuống (Top-Down), toàn bộ nghiệp vụ của **Hệ thống quản lý đặt sân và giải đấu thể thao** được phân rã thành **06 nhóm chức năng chính (cấp 1)** và **24 chức năng chi tiết (cấp 2)**. Mỗi chức năng lá đảm nhận một nhiệm vụ nghiệp vụ rõ ràng, không chồng chéo và bao phủ toàn bộ vòng đời vận hành của cụm sân thể thao cũng như tổ chức giải đấu phong trào.

[IMG:so_do/01_bfd.png|15.8] Sơ đồ phân cấp chức năng (BFD) của Hệ thống quản lý đặt sân và giải đấu thể thao

Ý nghĩa chi tiết của sáu nhánh chức năng chính trên sơ đồ BFD:
- **Nhánh 1 – Quản lý tài khoản và phân quyền:** Đảm nhận xác thực đăng nhập/đăng ký, quản lý thông tin cá nhân của khách hàng/đội trưởng, quản lý danh sách nhân viên trực sân và phân quyền truy cập theo vai trò (RBAC) nhằm bảo đảm an toàn dữ liệu.
- **Nhánh 2 – Quản lý sân và bảng giá:** Quản lý phân loại sân thể thao (sân 5 người, sân 7 người, cầu lông, pickleball), cập nhật tình trạng hoạt động/bảo trì từng sân, thiết lập khung giờ tiêu chuẩn và cấu hình bảng giá linh hoạt giữa giờ thường, giờ cao điểm và ngày cuối tuần/lễ.
- **Nhánh 3 – Quản lý đặt sân và đổi/hủy lịch:** Là phân hệ giao dịch cốt lõi hằng ngày, hỗ trợ tra cứu lịch sân trống theo thời gian thực, lập phiếu đặt sân có cơ chế kiểm tra trùng lịch, ghi nhận tiền đặt cọc và xử lý nghiệp vụ đổi lịch hoặc hủy lịch theo quy tắc hoàn cọc.
- **Nhánh 4 – Nhận sân, dịch vụ đi kèm và thanh toán:** Phục vụ nhân viên trực tại quầy thực hiện Check-in khi khách đến sân, ghi nhận các dịch vụ phát sinh (nước giải khát, thuê bóng, áo tập, trọng tài), tự động trừ tiền cọc và xuất hóa đơn thanh toán cuối trận.
- **Nhánh 5 – Quản lý giải đấu thể thao:** Bao quát trọn vẹn chu trình tổ chức giải đấu từ khởi tạo điều lệ giải, tiếp nhận và duyệt hồ sơ đăng ký đội bóng, chia bảng đấu, xếp lịch thi đấu gắn liền với lịch sân để tránh xung đột, đến cập nhật tỷ số – thẻ phạt và tự động tính bảng xếp hạng.
- **Nhánh 6 – Thống kê và báo cáo:** Cung cấp các chỉ số quản trị quan trọng cho chủ đầu tư gồm báo cáo doanh thu tiền sân, doanh thu dịch vụ và lệ phí giải, tỷ lệ lấp đầy sân theo khung giờ và báo cáo tổng kết giải đấu.

[H3] Sơ đồ luồng dữ liệu

[H4] Sơ đồ luồng dữ liệu mức ngữ cảnh

Sơ đồ luồng dữ liệu mức ngữ cảnh (Context Diagram) xác định ranh giới của toàn bộ **Hệ thống quản lý đặt sân và giải đấu thể thao** (biểu diễn bằng tiến trình duy nhất mã số `0`) và mô tả đầy đủ các luồng thông tin trao đổi giữa hệ thống với **03 tác nhân ngoài**: **Khách hàng / Đội trưởng**, **Nhân viên trực sân**, và **Quản trị viên / Ban tổ chức giải**.

[IMG:so_do/02_dfd_ngu_canh.png|15.5] Sơ đồ luồng dữ liệu mức ngữ cảnh (Context Diagram)

Các luồng dữ liệu chính tại mức ngữ cảnh bao gồm:
- **Giữa Khách hàng / Đội trưởng và Hệ thống:** Khách hàng gửi các yêu cầu đăng ký/đăng nhập, tra cứu sân trống, yêu cầu đặt/đổi/hủy lịch đặt sân, thông tin đặt cọc và hồ sơ đăng ký đội bóng tham gia giải đấu. Hệ thống phản hồi kết quả sân trống, mã phiếu đặt sân, thông báo xác nhận, lịch thi đấu và bảng xếp hạng giải đấu.
- **Giữa Nhân viên trực sân và Hệ thống:** Nhân viên tiếp nhận danh sách phiếu đặt sân trong ngày từ hệ thống; thực hiện gửi xác nhận đã thu tiền cọc, xác nhận Check-in nhận sân, danh sách dịch vụ phát sinh, yêu cầu thanh toán và cập nhật kết quả tỷ số trận đấu; hệ thống xuất hóa đơn thanh toán để giao cho khách.
- **Giữa Quản trị viên / Ban tổ chức giải và Hệ thống:** Quản trị viên cung cấp dữ liệu cấu hình danh mục sân, khung giờ, bảng giá, tài khoản nhân viên, thông tin khởi tạo giải đấu, kết quả duyệt đội và lịch thi đấu. Hệ thống cung cấp ngược lại các báo cáo doanh thu, báo cáo hiệu suất khai thác sân và báo cáo tổng kết giải đấu.

[H4] Sơ đồ luồng dữ liệu mức 0

Phân rã tiến trình duy nhất ở mức ngữ cảnh thành **06 tiến trình lớn (`1.0` đến `6.0`)** tương ứng với 06 nhánh chức năng cấp 1 của sơ đồ BFD, đồng thời bổ sung **06 kho dữ liệu trung tâm (`D1` đến `D6`)** để thể hiện rõ nơi lưu trữ và chia sẻ thông tin giữa các phân hệ.

[IMG:so_do/03_dfd_muc0.png|15.8] Sơ đồ luồng dữ liệu mức 0 (DFD Level 0)

Điểm nổi bật về mặt kiến trúc dữ liệu trên sơ đồ DFD mức 0 là sự liên thông chặt chẽ giữa kho dữ liệu **`D2: Sân & Khung giờ`**, **`D3: Phiếu đặt sân`** và **`D6: Lịch & Kết quả trận đấu`**. Cả tiến trình `3.0 Quản lý đặt sân` lẫn tiến trình `5.0 Quản lý giải đấu` đều đọc và kiểm tra chéo trên cùng tập sân – khung giờ, nhờ đó bảo đảm tuyệt đối quy tắc nghiệp vụ `BR-01` và `BR-07` về chống trùng lịch giữa khách đặt lẻ với lịch thi đấu giải. Tương tự, tiến trình `6.0 Thống kê & báo cáo` tổng hợp trực tiếp dữ liệu từ `D4: Hóa đơn & Dịch vụ`, `D5: Giải đấu & Đội bóng` và `D6: Lịch & Kết quả trận đấu` để cung cấp số liệu tức thời cho Quản trị viên.

[H4] Sơ đồ luồng dữ liệu mức 1

Để làm rõ luồng xử lý bên trong phân hệ quan trọng và phức tạp nhất của hệ thống, tiến trình **`3.0 Quản lý đặt sân & đổi/hủy lịch`** được phân rã sâu hơn thành sơ đồ DFD mức 1 gồm **04 tiến trình con (`3.1` đến `3.4`)**.

[IMG:so_do/04_dfd_muc1_datsan.png|15.8] Sơ đồ luồng dữ liệu mức 1 – Phân rã tiến trình 3.0 Quản lý đặt sân

Luồng dữ liệu chi tiết qua bốn tiến trình con diễn ra như sau:
- **Tiến trình 3.1 (Tra cứu lịch sân trống):** Nhận yêu cầu lọc (ngày đá, loại sân, khung giờ) từ Khách hàng, đọc danh sách sân từ `D2: Sân & Khung giờ` và đối chiếu trạng thái bận để trả về danh sách các sân còn trống kèm đơn giá tương ứng.
- **Tiến trình 3.2 (Kiểm tra trùng lịch & tính giá sân):** Khi Khách hàng chọn sân và khung giờ, tiến trình kiểm tra chéo đồng thời trên cả `D3: Phiếu đặt sân` và `D6: Lịch thi đấu giải` để bảo đảm sân hoàn toàn trống; sau đó áp dụng bảng giá giờ thường/cao điểm từ `D2` để tính tổng tiền sân và số tiền cọc tối thiểu (30%).
- **Tiến trình 3.3 (Lập phiếu đặt sân & xác nhận tiền cọc):** Ghi nhận bản ghi phiếu đặt sân mới vào `D3` ở trạng thái chờ xác nhận, chuyển thông tin sang Nhân viên trực sân đối chiếu tiền cọc và cập nhật trạng thái `Đã xác nhận cọc` nhằm khóa cứng khung giờ.
- **Tiến trình 3.4 (Xử lý đổi lịch & hủy lịch đặt):** Tiếp nhận yêu cầu đổi hoặc hủy từ Khách hàng, đọc thông tin phiếu hiện tại từ `D3`, kiểm tra mốc thời gian trước giờ đá (12 giờ / 4 giờ theo quy tắc `BR-03`), cập nhật trạng thái phiếu và giải phóng khung giờ cũ để khách khác có thể đặt.

[H3] Sơ đồ thực thể – liên kết

[H4] Xác định các thực thể và thuộc tính

Từ kết quả phân tích 04 biểu mẫu thực tế (mục 2.1.4), các quy tắc nghiệp vụ (mục 2.1.8) và 06 kho dữ liệu trên sơ đồ DFD, hệ thống xác định **12 tập thực thể cốt lõi** cùng các thuộc tính đặc trưng (thuộc tính khóa chính được in đậm):

[TABLE_CAPTION] Danh sách các tập thực thể và thuộc tính trong mô hình ERD
| STT | Tên thực thể | Mô tả vai trò | Các thuộc tính chính |
|---|---|---|---|
| 1 | `NGUOI_DUNG` | Lưu thông tin Khách hàng, Nhân viên, Quản trị viên | **MaND**, HoTen, Email, SoDienThoai, MatKhau, VaiTro, TrangThai |
| 2 | `SAN_THE_THAO` | Quản lý từng sân vật lý trong cụm sân | **MaSan**, TenSan, LoaiSan, GiaGioThuong, GiaGioCaoDiem, TrangThai |
| 3 | `KHUNG_GIO` | Danh mục các ca/khung giờ hoạt động chuẩn | **MaKG**, GioBatDau, GioKetThuc, LoaiKhungGio |
| 4 | `PHIEU_DAT_SAN` | Lưu thông tin đặt sân, cọc và trạng thái lịch | **MaPhieu**, NgayDa, TienSan, TienCoc, TrangThai, GhiChu |
| 5 | `HOA_DON` | Chứng từ quyết toán tiền sân và dịch vụ | **MaHD**, NgayLap, TienSan, TienDichVu, DaCoc, ConLai, HinhThucTT |
| 6 | `DICH_VU` | Danh mục nước uống, thuê bóng, áo tập, trọng tài | **MaDV**, TenDV, DonViTinh, DonGia, SoLuongTon |
| 7 | `CHI_TIET_DV` | Thực thể yếu lưu chi tiết dịch vụ của hóa đơn | **MaHD, MaDV**, SoLuong, DonGia, ThanhTien |
| 8 | `GIAI_DAU` | Thông tin tổ chức một giải đấu thể thao | **MaGiai**, TenGiai, TheThuc, NgayBatDau, NgayKetThuc, LePhi, SoDoiToiDa, TrangThai |
| 9 | `DOI_BONG` | Thông tin đội bóng và đội trưởng đại diện | **MaDoi**, TenDoi, SoCauThu, Logo, GhiChu |
| 10 | `DANG_KY_GIAI` | Thực thể kết hợp giải quyết quan hệ N:M Giải – Đội | **MaDK**, BangDau, NgayDangKy, DaNopLePhi, TrangThaiDuyet |
| 11 | `TRAN_DAU` | Lịch thi đấu và kết quả từng trận trong giải | **MaTran**, NgayThiDau, VongDau, TiSoDoi1, TiSoDoi2, TheVang, TheDo, TrangThai |
| 12 | `BANG_XEP_HANG` | Tổng hợp điểm số, hiệu số và thứ hạng theo giải | **MaGiai, MaDoi**, BangDau, SoTran, Thang, Hoa, Thua, BanThang, BanThua, HieuSo, Diem, XepHang |

[H4] Xác định các mối liên kết giữa các thực thể

Các mối liên kết nghiệp vụ giữa 12 tập thực thể trên được xác định chặt chẽ theo đúng bản số (Cardinality):
- `NGUOI_DUNG` — **(1:N)** — `PHIEU_DAT_SAN`: Một khách hàng có thể tạo nhiều phiếu đặt sân, mỗi phiếu đặt thuộc về một khách hàng cụ thể.
- `SAN_THE_THAO` — **(1:N)** — `PHIEU_DAT_SAN` và `KHUNG_GIO` — **(1:N)** — `PHIEU_DAT_SAN`: Mỗi phiếu đặt sân gắn với một sân và một khung giờ xác định (kèm ràng buộc duy nhất bộ ba `(MaSan, NgayDa, MaKG)` đối với các phiếu đang hiệu lực).
- `PHIEU_DAT_SAN` — **(1:1)** — `HOA_DON`: Mỗi phiếu đặt sân khi hoàn tất phát sinh tối đa một hóa đơn thanh toán chính thức.
- `HOA_DON` — **(1:N)** — `CHI_TIET_DV` — **(N:1)** — `DICH_VU`: Một hóa đơn có thể gồm nhiều dịch vụ đi kèm; một loại dịch vụ có thể xuất hiện trên nhiều hóa đơn khác nhau.
- `NGUOI_DUNG` — **(1:N)** — `DOI_BONG`: Một người dùng (đội trưởng) có thể quản lý một hoặc nhiều đội bóng.
- `GIAI_DAU` — **(1:N)** — `DANG_KY_GIAI` — **(N:1)** — `DOI_BONG`: Giải quyết liên kết nhiều–nhiều giữa giải đấu và đội bóng, lưu kèm bảng đấu và trạng thái duyệt hồ sơ, lệ phí.
- `GIAI_DAU` — **(1:N)** — `TRAN_DAU`: Một giải đấu bao gồm nhiều trận đấu; mỗi trận đấu thuộc duy nhất một giải đấu, kết nối trực tiếp tới `SAN_THE_THAO` (**1:N**), `KHUNG_GIO` (**1:N**) và hai đội thi đấu từ `DOI_BONG`.
- `GIAI_DAU` — **(1:N)** — `BANG_XEP_HANG` — **(N:1)** — `DOI_BONG`: Lưu trữ bảng tổng sắp điểm số và thứ hạng của từng đội bóng trong từng giải đấu cụ thể.

[H4] Xây dựng sơ đồ thực thể – liên kết

Tổng hợp toàn bộ 12 tập thực thể, các thuộc tính khóa và các mối liên kết có bản số nêu trên, ta xây dựng được sơ đồ thực thể – liên kết (ERD) hoàn chỉnh cho hệ thống như hình dưới đây:

[IMG:so_do/05_erd.png|15.8] Sơ đồ thực thể – liên kết (ERD) của Hệ thống quản lý đặt sân và giải đấu thể thao
