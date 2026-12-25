[H2] Thiết kế giao diện màn hình

Hệ thống giao diện người dùng được thiết kế theo nguyên tắc **nhất quán, trực quan, dễ thao tác** (Responsive Web Design) với thanh điều hướng bên trái (Sidebar) hiển thị động theo đúng vai trò người dùng (Khách hàng, Nhân viên, Quản trị viên), tông màu chủ đạo xanh dương – xanh lá thể thao và mã hóa màu trạng thái rõ ràng. Dưới đây là thiết kế chi tiết cho **11 màn hình chức năng chính** của hệ thống.

[H3] Giao diện đăng nhập / đăng ký

Màn hình đăng nhập và đăng ký là cổng xác thực chung cho tất cả người dùng khi truy cập hệ thống, được đặt ở trung tâm màn hình với logo Cụm sân thể thao Long An Sport Arena ở phía trên:
- **Tab Đăng nhập:** Gồm ô nhập `Email / Số điện thoại`, ô nhập `Mật khẩu` (có biểu tượng ẩn/hiện mật khẩu), tùy chọn `Ghi nhớ đăng nhập`, liên kết `Quên mật khẩu` và nút `Đăng nhập`. Khi người dùng nhập sai quá 5 lần liên tiếp, hệ thống tạm khóa 5 phút và hiển thị cảnh báo an toàn. Sau khi xác thực thành công, hệ thống tự động điều hướng theo vai trò (`Khách hàng` vào Trang chủ đặt sân; `Nhân viên` vào Lịch trực sân; `Quản trị viên` vào Dashboard thống kê).
- **Tab Đăng ký (dành cho Khách hàng/Đội trưởng):** Gồm các trường bắt buộc `Họ và tên`, `Số điện thoại`, `Email`, `Mật khẩu`, `Xác nhận mật khẩu`. Hệ thống kiểm tra định dạng email/SĐT hợp lệ và chống trùng lặp ngay trước khi lưu.

[IMG:so_do/16_ui_dangnhap.png|15.6] Thiết kế giao diện màn hình Đăng nhập và Đăng ký tài khoản

[H3] Giao diện trang chủ

Trang chủ đóng vai trò điểm xuất phát trực quan cho cả khách vãng lai lẫn người dùng đã đăng nhập, chia làm 04 khu vực rõ ràng:
- **Thanh điều hướng (Header & Sidebar):** Hiển thị logo, menu chức năng theo quyền hạn, chuông thông báo (nhắc giờ đá, thông báo duyệt đội giải đấu) và tên tài khoản.
- **Khu vực tra cứu nhanh (Hero Booking Bar):** Cho phép chọn nhanh `Ngày đá`, `Loại sân` (5 người, 7 người, Cầu lông/Pickleball) và bấm `Xem sân trống ngay`.
- **Khu vực giải đấu nổi bật:** Trình bày dạng thẻ (Card) các giải đấu đang mở đăng ký hoặc đang diễn ra kèm nút `Đăng ký đội ngay` và `Xem bảng xếp hạng`.
- **Khu vực bảng giá và tiện ích cụm sân:** Công khai minh bạch đơn giá giờ thường, giờ cao điểm, chính sách đặt cọc – đổi/hủy sân và thông tin liên hệ hotline.

[IMG:so_do/17_ui_trangchu.png|15.6] Thiết kế giao diện màn hình Trang chủ, tra cứu nhanh và bảng giá niêm yết

[H3] Giao diện quản lý sân thể thao và khung giờ

Màn hình dành riêng cho **Quản trị viên**, tổ chức theo dạng hai tab chức năng:
- **Tab Danh mục sân:** Hiển thị bảng danh sách toàn bộ sân thể thao gồm `Mã sân`, `Tên sân`, `Loại sân`, `Giá giờ thường`, `Giá giờ cao điểm`, `Trạng thái` (gắn nhãn màu: *Hoạt động* – xanh lá, *Bảo trì* – vàng cam, *Ngưng hoạt động* – đỏ) cùng các nút `Thêm sân mới`, `Sửa`, `Cập nhật trạng thái bảo trì`.
- **Tab Cấu hình khung giờ:** Quản lý danh sách các ca tiêu chuẩn (ví dụ 90 phút/ca từ `05:30` đến `22:30`), đánh dấu khung giờ thuộc nhóm `Thường` hay `Cao điểm` để hệ thống tự động áp đơn giá khi khách đặt sân.

[IMG:so_do/18_ui_quanly_san.png|15.6] Thiết kế giao diện màn hình Quản lý danh mục sân thể thao và cấu hình khung giờ

[H3] Giao diện quản lý khách hàng / đội bóng

Màn hình phục vụ đồng thời Nhân viên (tra cứu lịch sử khách quen) và Quản trị viên/Đội trưởng (quản lý hồ sơ đội bóng):
- **Danh sách khách hàng:** Hỗ trợ tìm kiếm nhanh theo họ tên hoặc số điện thoại; xem tổng số lượt đặt sân, số lần hủy lịch sát giờ và điểm khách hàng thân thiết.
- **Hồ sơ đội bóng:** Cho phép đội trưởng tạo mới hoặc chỉnh sửa thông tin đội (`Tên đội`, `Logo`, `Số lượng cầu thủ`, danh sách họ tên – số áo – năm sinh/MSSV của từng cầu thủ) để tái sử dụng nhanh mỗi khi đăng ký tham gia các giải đấu mới.

[IMG:so_do/19_ui_khachhang_doi.png|15.6] Thiết kế giao diện màn hình Quản lý khách hàng và hồ sơ đội bóng

[H3] Giao diện đặt sân (tra cứu sân trống và lập phiếu đặt)

Đây là giao diện giao dịch trọng tâm nhất của hệ thống, hiển thị lịch sân dưới dạng **lưới trực quan theo thời gian thực (Grid Timeline)** kết hợp khung lập phiếu đặt sân bên phải giúp khách hàng và nhân viên thao tác hoàn tất trong chưa đầy 30 giây.

[IMG:so_do/12_ui_datsan.png|15.6] Thiết kế giao diện màn hình Tra cứu sân trống và Lập phiếu đặt sân

Bố cục màn hình gồm ba vùng: thanh lọc trên cùng (`Ngày đá`, `Loại sân`, `Khung giờ`); lưới lịch sân trung tâm mã hóa 04 màu sắc trực quan (**Xanh lá:** Trống; **Xanh dương:** Đã đặt cọc; **Tím:** Khóa cho lịch giải đấu; **Xám:** Bảo trì); và bảng **Phiếu đặt sân mới** bên phải tự động hiển thị giá thuê sân, tiền cọc tối thiểu 30%, thời gian giữ chỗ 15 phút và nút xác nhận tạo mã QR đặt cọc.

[H3] Giao diện nhận sân, thanh toán và dịch vụ đi kèm

Màn hình tác nghiệp chính của **Nhân viên trực sân** tại quầy lễ tân, chia làm hai cột song song để vừa theo dõi các ca sân đang diễn ra vừa thực hiện quyết toán nhanh mà không cần chuyển trang nhiều lần:

[IMG:so_do/13_ui_thanhtoan.png|15.6] Thiết kế giao diện màn hình Nhận sân (Check-in), Dịch vụ đi kèm và Thanh toán hóa đơn

Cột bên trái liệt kê danh sách các phiếu đặt sân trong ngày phân loại theo trạng thái (`Đang đá` – xanh lá, `Đã cọc – Chờ nhận` – vàng) kèm nút `Check-in nhận sân` và `Mở hóa đơn`. Cột bên phải hiển thị chi tiết hóa đơn của ca sân đang chọn, cho phép bấm `+ Thêm nước / dụng cụ / trọng tài`, tự động tính tổng tiền sân + dịch vụ trừ đi tiền đã đặt cọc ra số tiền **Còn phải thanh toán**, chọn phương thức (Chuyển khoản QR / Tiền mặt) và bấm `Xác nhận thanh toán` hoặc `In hóa đơn (PDF)`.

[H3] Giao diện đổi / hủy lịch đặt sân

Màn hình cho phép Khách hàng (trong mục *Lịch đặt của tôi*) hoặc Nhân viên trực sân xử lý các yêu cầu thay đổi lịch:
- Hiển thị danh sách phiếu đặt sắp tới kèm đồng hồ đếm thời gian còn lại đến giờ đá.
- Khi bấm **Đổi lịch**: mở hộp thoại chọn ngày/sân/khung giờ trống mới; hệ thống kiểm tra trùng lịch, tự động tính chênh lệch giá (nếu đổi từ giờ thường sang giờ cao điểm) và cập nhật phiếu sau khi xác nhận.
- Khi bấm **Hủy lịch**: hệ thống tự động đối chiếu quy tắc `BR-03` (trước 12h hoàn 100% cọc, 4h–12h hoàn 50% cọc, dưới 4h không hoàn cọc), hiển thị rõ số tiền cọc được hoàn trước khi người dùng xác nhận và lập tức mở lại khung giờ trống trên lịch chung.

[IMG:so_do/20_ui_doihuy_lich.png|15.6] Thiết kế giao diện màn hình Đổi lịch và Hủy lịch đặt sân theo quy tắc hoàn cọc

[H3] Giao diện quản lý giải đấu và đăng ký tham gia

Màn hình dành cho **Quản trị viên / Ban tổ chức** khởi tạo giải và duyệt hồ sơ đội bóng:
- **Form khởi tạo giải đấu:** Nhập `Tên giải`, `Môn thể thao`, `Thể thức` (Vòng tròn / Chia bảng + Loại trực tiếp), `Ngày bắt đầu – kết thúc`, `Số đội tối đa`, `Lệ phí tham dự` và tải lên điều lệ giải.
- **Bảng duyệt hồ sơ đăng ký:** Liệt kê các đội đã nộp đơn kèm số cầu thủ, trạng thái nộp lệ phí và các nút `Xem danh sách cầu thủ`, `Duyệt tham gia`, `Từ chối` (có nhập lý do).

[IMG:so_do/21_ui_quanly_giaidau.png|15.6] Thiết kế giao diện màn hình Quản lý giải đấu và duyệt hồ sơ đội bóng đăng ký

[H3] Giao diện xếp lịch thi đấu, cập nhật tỷ số và bảng xếp hạng

Màn hình tích hợp hai cột song song giúp Ban tổ chức điều hành trực tiếp giải đấu và giúp các đội bóng theo dõi kết quả ngay theo thời gian thực:

[IMG:so_do/14_ui_giaidau.png|15.6] Thiết kế giao diện màn hình Xếp lịch thi đấu, Cập nhật tỷ số và Bảng xếp hạng tự động

Cột bên trái quản lý danh sách các trận đấu theo từng vòng và bảng đấu (hiển thị rõ ngày giờ, sân thi đấu đã khóa, cặp đội và tỷ số), có nút `+ Xếp trận đấu mới` (tự động kiểm tra chống trùng sân và chống trùng giờ đội bóng) và nút `Nhập tỷ số` để cập nhật bàn thắng – thẻ phạt. Cột bên phải hiển thị **Bảng xếp hạng tự động** cập nhật tức thời ngay khi lưu tỷ số, tô màu xanh nổi bật hai đội dẫn đầu giành quyền đi tiếp.

[H3] Giao diện thống kê, báo cáo

Màn hình Dashboard quản trị dành riêng cho **Quản trị viên / Chủ sân**, cung cấp cái nhìn toàn diện về hiệu quả kinh doanh theo ngày, tuần, tháng hoặc khoảng thời gian tùy chọn:

[IMG:so_do/15_ui_thongke.png|15.6] Thiết kế giao diện màn hình Thống kê doanh thu và Hiệu suất khai thác sân

Phía trên gồm 04 thẻ chỉ số tổng quan (**KPI Cards**: Tổng doanh thu tháng, Doanh thu tiền sân, Doanh thu dịch vụ & lệ phí giải, Tỷ lệ lấp đầy giờ vàng). Phía dưới là biểu đồ cột trực quan so sánh doanh thu 6 tháng gần nhất kèm nút `Xuất Excel / PDF` phục vụ đối soát kế toán và lưu trữ báo cáo định kỳ.

[H3] Giao diện quản lý tài khoản và phân quyền

Màn hình quản trị bảo mật dành riêng cho **Quản trị viên**, hiển thị danh sách tài khoản toàn hệ thống với bộ lọc theo vai trò (`Admin`, `Nhân viên`, `Khách hàng`) và trạng thái (`Đang hoạt động`, `Đã khóa`):
- Hỗ trợ tạo mới tài khoản nhân viên trực sân, đặt lại mật khẩu, gán hoặc thay đổi vai trò phân quyền (RBAC) và khóa tạm thời các tài khoản vi phạm (ví dụ khách đặt sân ảo, hủy không lý do nhiều lần).
- Tích hợp bảng **Nhật ký thao tác (Audit Log)** ghi lại thời điểm và người thực hiện các tác vụ nhạy cảm như xác nhận tiền cọc, hủy phiếu, xuất hóa đơn và chỉnh sửa tỷ số trận đấu nhằm bảo đảm minh bạch tuyệt đối trong vận hành.

[IMG:so_do/22_ui_taikhoan_phanquyen.png|15.6] Thiết kế giao diện màn hình Quản lý tài khoản, phân quyền RBAC và nhật ký hệ thống
