[H2] Phân tích và thiết kế hệ thống theo hướng đối tượng

[H3] Biểu đồ ca sử dụng (Use Case Diagram)

[H4] Xác định các tác nhân

Dựa trên phân tích vai trò nghiệp vụ tại cụm sân thể thao, hệ thống xác định **03 tác nhân chính (Actors)** tương tác trực tiếp với phần mềm:

[TABLE_CAPTION] Danh sách và mô tả vai trò các tác nhân của hệ thống
| STT | Tác nhân | Mô tả vai trò và quyền hạn chính |
|---|---|---|
| 1 | **Khách hàng / Đội trưởng** | Người chơi thể thao hoặc người đại diện đội bóng. Có quyền đăng ký/đăng nhập, tra cứu sân trống, đặt sân trực tuyến, gửi yêu cầu đổi/hủy lịch, tạo đội bóng đăng ký giải đấu và theo dõi lịch thi đấu, bảng xếp hạng. |
| 2 | **Nhân viên trực sân** | Nhân sự làm việc trực tiếp tại quầy cụm sân. Có quyền hỗ trợ đặt sân tại quầy, xác nhận tiền đặt cọc, Check-in nhận sân, ghi nhận dịch vụ đi kèm, lập và in hóa đơn thanh toán, hỗ trợ cập nhật tỷ số trận đấu. |
| 3 | **Quản trị viên / Ban tổ chức** | Chủ sân hoặc người phụ trách điều hành giải đấu. Kế thừa quyền giám sát hoạt động và nắm toàn quyền quản trị danh mục sân, khung giờ, bảng giá, tạo giải đấu, duyệt hồ sơ đội bóng, chia bảng – xếp lịch thi đấu, xem báo cáo doanh thu và phân quyền tài khoản. |

[H4] Xác định các ca sử dụng

Toàn bộ chức năng của hệ thống được gom nhóm thành **14 ca sử dụng cốt lõi (`UC01` đến `UC14`)** phân bổ rõ ràng cho từng tác nhân:
- Nhóm tương tác của **Khách hàng / Đội trưởng**: `UC01` Đăng ký / Đăng nhập, `UC02` Tra cứu sân trống & bảng giá, `UC03` Đặt sân & đặt cọc, `UC04` Đổi lịch / Hủy lịch đặt sân, `UC05` Đăng ký đội bóng tham gia giải, `UC06` Xem lịch thi đấu & bảng xếp hạng giải.
- Nhóm tác nghiệp của **Nhân viên trực sân**: `UC07` Xác nhận cọc & Check-in nhận sân, `UC08` Ghi nhận dịch vụ đi kèm & Thanh toán hóa đơn, `UC09` Cập nhật tỷ số & thẻ phạt trận đấu (đồng thời hỗ trợ `UC03`, `UC04` tại quầy).
- Nhóm quản trị của **Quản trị viên / Ban tổ chức**: `UC10` Quản lý sân, khung giờ & bảng giá, `UC11` Tạo giải đấu & duyệt đội bóng, `UC12` Chia bảng & xếp lịch thi đấu, `UC13` Thống kê doanh thu & báo cáo, `UC14` Quản lý tài khoản & phân quyền.

[H4] Biểu đồ Use Case tổng quát

Biểu đồ Use Case tổng quát dưới đây thể hiện bức tranh toàn cảnh về mối quan hệ giữa 03 tác nhân và 14 ca sử dụng trong ranh giới của Hệ thống quản lý đặt sân và giải đấu thể thao:

[IMG:so_do/06_usecase_tong_quat.png|15.8] Biểu đồ Use Case tổng quát của Hệ thống quản lý đặt sân và giải đấu thể thao

[H4] Biểu đồ Use Case chi tiết

Phân rã sâu hơn phân hệ giao dịch quan trọng nhất là **Đặt sân, Đổi/Hủy lịch và Thanh toán**, làm rõ các mối quan hệ bao hàm (`<<include>>`) và mở rộng (`<<extend>>`) như sau:

[IMG:so_do/07_usecase_chi_tiet_datsan.png|15.6] Biểu đồ Use Case chi tiết phân hệ Đặt sân và Thanh toán

[H4] Đặc tả các ca sử dụng

Dưới đây là bảng đặc tả chi tiết cho **03 ca sử dụng trọng tâm nhất** của hệ thống (`UC03`, `UC08`, `UC12`):

[TABLE_CAPTION] Đặc tả ca sử dụng UC03 – Đặt sân và đặt cọc
| Thành phần | Nội dung đặc tả chi tiết |
|---|---|
| **Mã / Tên Use Case** | `UC03` – Đặt sân thể thao và đặt cọc |
| **Tác nhân chính** | Khách hàng / Đội trưởng (hoặc Nhân viên trực sân đặt hộ tại quầy) |
| **Tiền điều kiện** | Người dùng đã đăng nhập thành công vào hệ thống; danh mục sân và khung giờ đang hoạt động. |
| **Hậu điều kiện** | Tạo thành công 01 bản ghi `PHIEU_DAT_SAN`, khóa khung giờ tương ứng trên lịch sân và cấp mã phiếu đặt cho khách hàng. |
| **Luồng sự kiện chính** | 1. Khách hàng chọn ngày đá, loại sân và khung giờ mong muốn. 2. Hệ thống truy vấn lịch trống trên cả bảng phiếu đặt sân và lịch thi đấu giải. 3. Khách hàng chọn sân còn trống và bấm “Đặt sân”. 4. Hệ thống tính đơn giá theo khung giờ thường/cao điểm, tính tiền cọc tối thiểu (30%) và tạo phiếu ở trạng thái `Chờ xác nhận cọc` (giữ chỗ 15 phút). 5. Khách hàng chuyển khoản tiền cọc; nhân viên xác nhận giao dịch. 6. Hệ thống chuyển trạng thái phiếu thành `Đã xác nhận cọc` và gửi thông báo thành công. |
| **Luồng ngoại lệ** | - **E1 (Trùng lịch):** Tại bước 2 hoặc 4, nếu sân vừa bị người khác đặt hoặc trùng lịch giải, hệ thống từ chối và gợi ý khung giờ trống lân cận. - **E2 (Quá hạn cọc):** Nếu quá 15 phút không có xác nhận cọc, hệ thống tự động hủy phiếu tạm và mở lại sân trống. |

[TABLE_CAPTION] Đặc tả ca sử dụng UC08 – Ghi nhận dịch vụ đi kèm và Thanh toán hóa đơn
| Thành phần | Nội dung đặc tả chi tiết |
|---|---|
| **Mã / Tên Use Case** | `UC08` – Ghi nhận dịch vụ đi kèm và Thanh toán hóa đơn |
| **Tác nhân chính** | Nhân viên trực sân |
| **Tiền điều kiện** | Nhân viên đã đăng nhập; phiếu đặt sân đang ở trạng thái `Đang sử dụng` (đã Check-in). |
| **Hậu điều kiện** | Tạo thành công 01 `HOA_DON` và các dòng `CHI_TIET_DV`, cập nhật tồn kho dịch vụ và chuyển phiếu đặt sân sang `Hoàn tất`. |
| **Luồng sự kiện chính** | 1. Nhân viên mở phiếu đặt sân đang hoạt động của khách. 2. Nhân viên chọn các dịch vụ phát sinh (nước uống, thuê bóng, áo tập, trọng tài) và nhập số lượng; hệ thống kiểm tra tồn kho và cộng dồn thành tiền. 3. Khi kết thúc ca đá, nhân viên bấm “Thanh toán”. 4. Hệ thống tự động tính `ConLai = TienSan + TienDichVu - TienCoc`. 5. Nhân viên chọn hình thức thanh toán (Tiền mặt / Chuyển khoản) và xác nhận thu đủ. 6. Hệ thống lưu hóa đơn, trừ tồn kho và xuất bản in hóa đơn. |
| **Luồng ngoại lệ** | - **E1 (Hết tồn kho):** Nếu số lượng dịch vụ chọn vượt tồn kho hiện có, hệ thống cảnh báo và yêu cầu điều chỉnh số lượng. |

[TABLE_CAPTION] Đặc tả ca sử dụng UC12 – Chia bảng, xếp lịch thi đấu và cập nhật bảng xếp hạng
| Thành phần | Nội dung đặc tả chi tiết |
|---|---|
| **Mã / Tên Use Case** | `UC12` – Chia bảng, xếp lịch thi đấu và cập nhật BXH tự động |
| **Tác nhân chính** | Quản trị viên / Ban tổ chức giải |
| **Tiền điều kiện** | Giải đấu đã khởi tạo và có đủ số đội bóng ở trạng thái `Đã duyệt`. |
| **Hậu điều kiện** | Danh sách các trận đấu (`TRAN_DAU`) được lưu kèm sân – khung giờ đã khóa; bảng xếp hạng (`BANG_XEP_HANG`) tự động cập nhật sau mỗi kết quả. |
| **Luồng sự kiện chính** | 1. Ban tổ chức chọn giải đấu và thực hiện phân chia các đội đã duyệt vào các bảng (A, B, C, D). 2. Chọn cặp đấu, ngày thi đấu, sân và khung giờ. 3. Hệ thống kiểm tra đồng thời hai điều kiện: sân phải trống (không trùng phiếu đặt lẻ) và hai đội không bị trùng lịch thi đấu cùng khung giờ. 4. Lưu lịch thi đấu và tự động khóa sân trên lịch chung. 5. Sau mỗi trận, cập nhật tỷ số và thẻ phạt; hệ thống tự động tính lại Điểm (3/1/0), Hiệu số bàn thắng bại và sắp xếp lại thứ hạng trên `BANG_XEP_HANG`. |
| **Luồng ngoại lệ** | - **E1 (Xung đột sân hoặc đội):** Hệ thống từ chối lưu trận đấu, hiển thị chi tiết lý do xung đột để Ban tổ chức chọn khung giờ khác. |

[H3] Biểu đồ hoạt động (Activity Diagram)

Biểu đồ hoạt động dưới đây sử dụng mô hình **3 làn bơi (Swimlane)** phân tách rõ trách nhiệm giữa **Khách hàng / Đội trưởng**, **Hệ thống** và **Nhân viên trực sân** trong toàn bộ quy trình đặt sân và xác nhận tiền cọc, bao gồm cả các nhánh rẽ kiểm tra sân trống và tự động hủy phiếu khi quá hạn 15 phút:

[IMG:so_do/08_activity_datsan.png|15.6] Biểu đồ hoạt động (Activity Diagram) quy trình Đặt sân và xác nhận tiền cọc

[H3] Biểu đồ tuần tự (Sequence Diagram)

Biểu đồ tuần tự mô tả chi tiết trình tự trao đổi thông điệp theo trục thời gian giữa 05 đối tượng (`Khách hàng`, `DatSanUI`, `DatSanController`, `SanTheThao`, `PhieuDatSan`) để thực thi ca sử dụng **Đặt sân thể thao (`UC03`)**. Khung điều kiện `alt` thể hiện rõ hai kịch bản: khi sân còn trống (lưu phiếu và trả mã đặt sân) và khi sân đã bị đặt hoặc trùng lịch giải đấu (báo lỗi và gợi ý khung giờ trống khác).

[IMG:so_do/09_sequence_datsan.png|15.8] Biểu đồ tuần tự (Sequence Diagram) cho ca sử dụng Đặt sân thể thao

[H3] Biểu đồ lớp (Class Diagram)

[H4] Xác định các lớp

Từ các thực thể miền nghiệp vụ và các thông điệp đã phân tích trên biểu đồ tuần tự, hệ thống xác định **12 lớp thực thể chính** tương ứng với hai phân hệ lõi (Đặt sân – Thanh toán và Giải đấu – Xếp hạng): `NguoiDung`, `SanTheThao`, `KhungGio`, `PhieuDatSan`, `HoaDon`, `DichVu`, `ChiTietDichVu`, `DoiBong`, `GiaiDau`, `DangKyGiai`, `TranDau`, `BangXepHang`.

[H4] Xác định thuộc tính và phương thức của các lớp

Mỗi lớp được thiết kế đóng gói đầy đủ các thuộc tính riêng tư (`-`) và các phương thức công khai (`+`) phục vụ trực tiếp cho các nghiệp vụ đã đặc tả:
- Lớp `NguoiDung` quản lý thông tin xác thực và vai trò (`+dangNhap()`, `+capNhatHoSo()`).
- Lớp `SanTheThao` và `KhungGio` quản lý thông số sân, giá giờ thường/cao điểm (`+layGiaTheoGio()`, `+laGioCaoDiem()`, `+capNhatTrangThai()`).
- Lớp `PhieuDatSan` đảm nhận kiểm tra chống trùng lịch, tính cọc, đổi lịch và hủy lịch (`+kiemTraTrungLich()`, `+tinhTienCoc()`, `+doiLich()`, `+huyLich()`).
- Lớp `HoaDon`, `ChiTietDichVu` và `DichVu` xử lý quyết toán tiền sân, dịch vụ đi kèm và tồn kho (`+themDichVu()`, `+tinhTongThanhToan()`, `+capNhatTonKho()`).
- Lớp `GiaiDau`, `DoiBong`, `DangKyGiai`, `TranDau` và `BangXepHang` điều phối toàn bộ vòng đời giải đấu (`+dangKyGiai()`, `+duyetHoSo()`, `+chiaBang()`, `+xepLichThiDau()`, `+capNhatTySo()`, `+tinhLaiBXH()`).

[H4] Xác định mối quan hệ giữa các lớp

- **Quan hệ kết hợp (Association):** `NguoiDung` (1) — (0..*) `PhieuDatSan`; `SanTheThao` (1) — (0..*) `PhieuDatSan`; `KhungGio` (1) — (0..*) `PhieuDatSan`; `PhieuDatSan` (1) — (0..1) `HoaDon`; `NguoiDung` (1) — (0..*) `DoiBong`; `DoiBong` (1) — (0..*) `DangKyGiai`; `GiaiDau` (1) — (0..*) `DangKyGiai`; `SanTheThao` và `KhungGio` (1) — (0..*) `TranDau`.
- **Quan hệ hợp thành (Composition):** `HoaDon` hợp thành từ các `ChiTietDichVu` (xóa hóa đơn thì xóa chi tiết dịch vụ); `GiaiDau` hợp thành từ tập các `TranDau` và `BangXepHang` (vòng đời phụ thuộc chặt chẽ vào giải đấu).

[H4] Xây dựng biểu đồ lớp

Biểu đồ lớp hoàn chỉnh của Hệ thống quản lý đặt sân và giải đấu thể thao được thể hiện trong hình dưới đây:

[IMG:so_do/10_class_diagram.png|15.8] Biểu đồ lớp (Class Diagram) của Hệ thống quản lý đặt sân và giải đấu thể thao
