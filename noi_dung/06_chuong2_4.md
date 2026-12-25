[H2] Thiết kế cơ sở dữ liệu

[H3] Chuyển đổi mô hình thực thể – liên kết sang mô hình dữ liệu quan hệ

Áp dụng các quy tắc chuyển đổi chuẩn từ mô hình thực thể – liên kết (ERD ở mục 2.2.3) sang mô hình dữ liệu quan hệ (Relational Data Model): (1) Mỗi tập thực thể mạnh chuyển thành một quan hệ (bảng) với khóa chính tương ứng; (2) Liên kết 1:N chuyển bằng cách đưa khóa chính của bảng phía “1” sang làm khóa ngoại ở bảng phía “N”; (3) Liên kết 1:1 giữa `PHIEU_DAT_SAN` và `HOA_DON` đưa `MaPhieu` sang `HOA_DON` kèm ràng buộc `UNIQUE`; (4) Các liên kết N:M (`HOA_DON` – `DICH_VU` và `GIAI_DAU` – `DOI_BONG`) được hiện thực hóa bằng bảng trung gian `CHI_TIET_DV`, `DANG_KY_GIAI` và `BANG_XEP_HANG`. Kết quả thu được **12 lược đồ quan hệ** như sau (khóa chính được in đậm, khóa ngoại ký hiệu `FK`):

- `NGUOI_DUNG`(**MaND**, HoTen, Email, SoDienThoai, MatKhau, VaiTro, TrangThai, NgayTao)
- `SAN_THE_THAO`(**MaSan**, TenSan, LoaiSan, GiaGioThuong, GiaGioCaoDiem, TrangThai, MoTa)
- `KHUNG_GIO`(**MaKG**, GioBatDau, GioKetThuc, LoaiKhungGio)
- `PHIEU_DAT_SAN`(**MaPhieu**, MaND [FK], MaSan [FK], MaKG [FK], NgayDa, TienSan, TienCoc, TrangThai, ThoiGianTao, GhiChu)
- `HOA_DON`(**MaHD**, MaPhieu [FK, UQ], MaNV [FK], NgayLap, TienSan, TienDichVu, DaCoc, ConLai, HinhThucTT)
- `DICH_VU`(**MaDV**, TenDV, DonViTinh, DonGia, SoLuongTon, TrangThai)
- `CHI_TIET_DV`(**MaHD [FK], MaDV [FK]**, SoLuong, DonGia, ThanhTien)
- `DOI_BONG`(**MaDoi**, MaDoiTruong [FK], TenDoi, SoCauThu, Logo, GhiChu)
- `GIAI_DAU`(**MaGiai**, TenGiai, TheThuc, NgayBatDau, NgayKetThuc, LePhi, SoDoiToiDa, TrangThai)
- `DANG_KY_GIAI`(**MaDK**, MaGiai [FK], MaDoi [FK], BangDau, NgayDangKy, DaNopLePhi, TrangThaiDuyet)
- `TRAN_DAU`(**MaTran**, MaGiai [FK], MaSan [FK], MaKG [FK], MaDoi1 [FK], MaDoi2 [FK], NgayThiDau, VongDau, TiSoDoi1, TiSoDoi2, TheVang, TheDo, TrangThai)
- `BANG_XEP_HANG`(**MaGiai [FK], MaDoi [FK]**, BangDau, SoTran, Thang, Hoa, Thua, BanThang, BanThua, HieuSo, Diem, XepHang)

[H3] Chuẩn hóa cơ sở dữ liệu

Để bảo đảm cơ sở dữ liệu không xảy ra dị thường thêm, sửa, xóa (Insert/Update/Delete Anomalies) và loại bỏ dư thừa dữ liệu, toàn bộ 12 quan hệ trên được kiểm chứng qua ba dạng chuẩn cơ bản [CITE:5]:

- **Kiểm chứng Dạng chuẩn 1 (1NF):** Mọi thuộc tính trong tất cả 12 bảng đều mang giá trị **nguyên tố (Atomic)**, không có nhóm lặp hay thuộc tính đa trị. Ví dụ, thay vì lưu danh sách dịch vụ nước uống dạng chuỗi ngăn cách bằng dấu phẩy trong bảng `HOA_DON`, hệ thống đã tách thành bảng `CHI_TIET_DV`; tương tự, danh sách các đội tham dự giải đấu được tách thành bảng `DANG_KY_GIAI` thay vì lưu mảng mã đội trong `GIAI_DAU`.
- **Kiểm chứng Dạng chuẩn 2 (2NF):** Mọi bảng có khóa chính đơn (`MaND`, `MaSan`, `MaPhieu`, `MaHD`, `MaGiai`, `MaTran`...) mặc nhiên thỏa mãn 2NF vì không có phụ thuộc hàm bộ phận. Đối với hai bảng có khóa chính phức hợp:
  - Trong `CHI_TIET_DV(MaHD, MaDV)`: các thuộc tính `SoLuong`, `DonGia` (tại thời điểm bán) và `ThanhTien` đều phụ thuộc hàm đầy đủ vào cả cặp `(MaHD, MaDV)`. Tên dịch vụ và đơn vị tính không lưu ở đây mà nằm ở bảng `DICH_VU`.
  - Trong `BANG_XEP_HANG(MaGiai, MaDoi)`: tất cả chỉ số `SoTran`, `Thang`, `Hoa`, `Thua`, `BanThang`, `BanThua`, `HieuSo`, `Diem`, `XepHang` đều phụ thuộc đầy đủ vào cặp `(MaGiai, MaDoi)`.
- **Kiểm chứng Dạng chuẩn 3 (3NF):** Không tồn tại phụ thuộc hàm bắc cầu giữa các thuộc tính không khóa. Ví dụ: trong `PHIEU_DAT_SAN`, thông tin tên khách hàng, số điện thoại không lưu lặp lại mà tham chiếu qua `MaND`; tên sân và loại sân tham chiếu qua `MaSan`; giờ bắt đầu và kết thúc tham chiếu qua `MaKG`. Riêng một số thuộc tính lưu vết tài chính tại thời điểm giao dịch như `DonGia` trong `CHI_TIET_DV` hay `TienSan` trong `PHIEU_DAT_SAN` được giữ lại có chủ đích (phi chuẩn hóa kiểm soát) nhằm bảo toàn chính xác giá trị hóa đơn lịch sử khi bảng giá sân/dịch vụ thay đổi trong tương lai.

Như vậy, toàn bộ thiết kế cơ sở dữ liệu của hệ thống đã **đạt chuẩn 3NF**.

[H3] Sơ đồ cơ sở dữ liệu

Sơ đồ cơ sở dữ liệu vật lý thể hiện đầy đủ 12 bảng dữ liệu, kiểu dữ liệu SQL, khóa chính (`PK`), khóa ngoại (`FK`) và các liên kết tham chiếu như hình dưới đây:

[IMG:so_do/11_so_do_csdl.png|15.8] Sơ đồ cơ sở dữ liệu quan hệ của Hệ thống quản lý đặt sân và giải đấu thể thao

[H3] Đặc tả cấu trúc các bảng dữ liệu

Chi tiết cấu trúc từng bảng dữ liệu (tên cột, kiểu dữ liệu, ràng buộc và ý nghĩa nghiệp vụ) được đặc tả đầy đủ trong các bảng sau:

[TABLE_CAPTION] Đặc tả bảng NGUOI_DUNG và SAN_THE_THAO và KHUNG_GIO
| Bảng | Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|---|
| `NGUOI_DUNG` | MaND | INT IDENTITY | PK | Mã định danh duy nhất người dùng |
| `NGUOI_DUNG` | HoTen | NVARCHAR(100) | NOT NULL | Họ và tên đầy đủ |
| `NGUOI_DUNG` | Email | VARCHAR(100) | NOT NULL, UNIQUE | Địa chỉ email đăng nhập |
| `NGUOI_DUNG` | SoDienThoai | VARCHAR(15) | NOT NULL, UNIQUE | Số điện thoại liên hệ |
| `NGUOI_DUNG` | MatKhau | VARCHAR(255) | NOT NULL | Chuỗi mật khẩu đã mã hóa băm |
| `NGUOI_DUNG` | VaiTro | VARCHAR(20) | CHECK (Admin/NhanVien/KhachHang) | Vai trò phân quyền RBAC |
| `NGUOI_DUNG` | TrangThai | BIT | DEFAULT 1 | 1: Đang hoạt động, 0: Đã khóa |
| `SAN_THE_THAO` | MaSan | INT IDENTITY | PK | Mã sân thể thao |
| `SAN_THE_THAO` | TenSan | NVARCHAR(50) | NOT NULL, UNIQUE | Tên hiển thị (ví dụ: Sân 5A, Sân 7B) |
| `SAN_THE_THAO` | LoaiSan | NVARCHAR(30) | NOT NULL | Bóng đá 5, Bóng đá 7, Cầu lông, Pickleball |
| `SAN_THE_THAO` | GiaGioThuong | DECIMAL(12,0) | CHECK (> 0) | Đơn giá thuê ca giờ thường (VNĐ) |
| `SAN_THE_THAO` | GiaGioCaoDiem | DECIMAL(12,0) | CHECK (> 0) | Đơn giá thuê ca giờ cao điểm (VNĐ) |
| `SAN_THE_THAO` | TrangThai | NVARCHAR(20) | DEFAULT N'HoatDong' | HoatDong / BaoTri / NgungHoatDong |
| `KHUNG_GIO` | MaKG | INT IDENTITY | PK | Mã khung giờ chuẩn |
| `KHUNG_GIO` | GioBatDau | TIME | NOT NULL | Giờ bắt đầu ca (ví dụ 18:00) |
| `KHUNG_GIO` | GioKetThuc | TIME | NOT NULL | Giờ kết thúc ca (> GioBatDau) |
| `KHUNG_GIO` | LoaiKhungGio | NVARCHAR(20) | CHECK (Thuong/CaoDiem) | Phân loại áp dụng đơn giá |

[TABLE_CAPTION] Đặc tả bảng PHIEU_DAT_SAN, HOA_DON, DICH_VU và CHI_TIET_DV
| Bảng | Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|---|
| `PHIEU_DAT_SAN` | MaPhieu | INT IDENTITY | PK | Mã phiếu đặt sân |
| `PHIEU_DAT_SAN` | MaND / MaSan / MaKG | INT | NOT NULL, FK | Tham chiếu người đặt, sân và khung giờ |
| `PHIEU_DAT_SAN` | NgayDa | DATE | NOT NULL | Ngày sử dụng sân |
| `PHIEU_DAT_SAN` | TienSan / TienCoc | DECIMAL(12,0) | CHECK (>= 0) | Tiền sân chốt lúc đặt & tiền đã đặt cọc |
| `PHIEU_DAT_SAN` | TrangThai | NVARCHAR(30) | NOT NULL | ChoCoc / DaCoc / DangDa / HoanTat / DaHuy |
| `HOA_DON` | MaHD | INT IDENTITY | PK | Mã hóa đơn thanh toán |
| `HOA_DON` | MaPhieu / MaNV | INT | FK (MaPhieu UNIQUE) | Liên kết 1:1 phiếu đặt và nhân viên thu |
| `HOA_DON` | NgayLap | DATETIME | DEFAULT GETDATE() | Thời điểm xuất hóa đơn |
| `HOA_DON` | TienSan / TienDV / DaCoc / ConLai | DECIMAL(12,0) | CHECK (>= 0) | Chi tiết quyết toán tài chính |
| `HOA_DON` | HinhThucTT | NVARCHAR(30) | NOT NULL | TienMat / ChuyenKhoan / QR |
| `DICH_VU` | MaDV | INT IDENTITY | PK | Mã dịch vụ / sản phẩm |
| `DICH_VU` | TenDV / DonViTinh | NVARCHAR | NOT NULL | Tên dịch vụ & đơn vị (Chai, Bộ, Trận) |
| `DICH_VU` | DonGia / SoLuongTon | DECIMAL / INT | CHECK (>= 0) | Giá bán hiện hành và tồn kho |
| `CHI_TIET_DV` | MaHD, MaDV | INT | PK, FK | Khóa chính phức hợp |
| `CHI_TIET_DV` | SoLuong / DonGia / ThanhTien | INT / DECIMAL | CHECK (> 0) | Số lượng bán, giá bán và thành tiền |

[TABLE_CAPTION] Đặc tả bảng GIAI_DAU, DOI_BONG, DANG_KY_GIAI, TRAN_DAU và BANG_XEP_HANG
| Bảng | Tên cột | Kiểu dữ liệu | Ràng buộc | Mô tả |
|---|---|---|---|---|
| `GIAI_DAU` | MaGiai | INT IDENTITY | PK | Mã giải đấu |
| `GIAI_DAU` | TenGiai / TheThuc | NVARCHAR | NOT NULL | Tên giải & thể thức (Vòng tròn / Chia bảng) |
| `GIAI_DAU` | NgayBatDau / NgayKetThuc | DATE | CHECK (KT >= BD) | Thời gian tổ chức giải |
| `GIAI_DAU` | LePhi / SoDoiToiDa | DECIMAL / INT | CHECK (> 0) | Lệ phí tham dự & số đội tối đa |
| `DOI_BONG` | MaDoi | INT IDENTITY | PK | Mã đội bóng |
| `DOI_BONG` | MaDoiTruong | INT | FK -> NGUOI_DUNG | Người đại diện đội bóng |
| `DOI_BONG` | TenDoi / SoCauThu | NVARCHAR / INT | NOT NULL | Tên đội và số lượng thành viên |
| `DANG_KY_GIAI` | MaDK | INT IDENTITY | PK | Mã hồ sơ đăng ký giải |
| `DANG_KY_GIAI` | MaGiai, MaDoi | INT | FK, UNIQUE(MaGiai, MaDoi) | Mỗi đội chỉ đăng ký 1 lần/giải |
| `DANG_KY_GIAI` | BangDau / DaNopLePhi / TrangThaiDuyet | VARCHAR / BIT / NVARCHAR | NOT NULL | Bảng đấu (A/B/C/D), lệ phí, trạng thái duyệt |
| `TRAN_DAU` | MaTran | INT IDENTITY | PK | Mã trận đấu |
| `TRAN_DAU` | MaGiai / MaSan / MaKG / MaDoi1 / MaDoi2 | INT | NOT NULL, FK | Liên kết giải, sân, giờ và 2 đội (Doi1 <> Doi2) |
| `TRAN_DAU` | NgayThiDau / VongDau | DATE / NVARCHAR | NOT NULL | Ngày đá và tên vòng đấu |
| `TRAN_DAU` | TiSoDoi1 / TiSoDoi2 / TrangThai | INT / NVARCHAR | CHECK (>= 0) | Tỷ số và trạng thái trận đấu |
| `BANG_XEP_HANG` | MaGiai, MaDoi | INT | PK, FK | Khóa chính phức hợp theo giải và đội |
| `BANG_XEP_HANG` | SoTran, Thang, Hoa, Thua, BT, BB, HieuSo, Diem, XepHang | INT | DEFAULT 0 | Các chỉ số tự động tính sau mỗi trận |

[H3] Các ràng buộc toàn vẹn dữ liệu

Để thực thi triệt để các quy tắc nghiệp vụ `BR-01` đến `BR-08` ngay từ tầng cơ sở dữ liệu, hệ thống áp dụng bốn nhóm ràng buộc toàn vẹn sau [CITE:6]:

- **Ràng buộc toàn vẹn thực thể (Entity Integrity):** Mọi bảng đều có khóa chính (`PRIMARY KEY`) không nhận giá trị `NULL` và không trùng lặp; các trường định danh nghiệp vụ như `Email`, `SoDienThoai`, `TenSan`, cặp `(MaGiai, MaDoi)` trong `DANG_KY_GIAI` đều gắn chỉ mục `UNIQUE`.
- **Ràng buộc toàn vẹn tham chiếu (Referential Integrity):** Toàn bộ khóa ngoại (`FOREIGN KEY`) được thiết lập chặt chẽ. Không cho phép xóa `SAN_THE_THAO`, `NGUOI_DUNG`, `GIAI_DAU` hay `DOI_BONG` nếu đã phát sinh dữ liệu lịch sử (`ON DELETE NO ACTION` – chỉ dùng xóa mềm qua cột `TrangThai`). Riêng `CHI_TIET_DV` áp dụng `ON DELETE CASCADE` theo `HOA_DON`.
- **Ràng buộc miền giá trị (Domain & Check Constraints):** `GioKetThuc > GioBatDau`; `NgayKetThuc >= NgayBatDau`; `GiaGioCaoDiem >= GiaGioThuong > 0`; `TienCoc >= 0` và `TienCoc <= TienSan`; `MaDoi1 <> MaDoi2` trong `TRAN_DAU`; `SoLuong > 0` trong `CHI_TIET_DV`; `SoTran = Thang + Hoa + Thua` và `HieuSo = BanThang - BanThua` trong `BANG_XEP_HANG`.
- **Ràng buộc liên bảng / Trigger nghiệp vụ chống trùng lịch và tự động hóa:**
  - **Filtered Unique Index trên `PHIEU_DAT_SAN`:** Tạo chỉ mục duy nhất có điều kiện trên `(MaSan, NgayDa, MaKG) WHERE TrangThai NOT IN (N'DaHuy')` nhằm ngăn chặn tuyệt đối trùng lịch đặt sân ngay cả khi có nhiều yêu cầu đồng thời.
  - **Trigger kiểm tra xung đột chéo giữa `PHIEU_DAT_SAN` và `TRAN_DAU`:** Trước khi `INSERT/UPDATE` vào `PHIEU_DAT_SAN` hoặc `TRAN_DAU`, trigger kiểm tra đảm bảo bộ `(MaSan, Ngay, MaKG)` chưa tồn tại ở bảng còn lại và mỗi đội bóng không thi đấu hai trận cùng `(NgayThiDau, MaKG)`.
  - **Trigger tự động cập nhật `BANG_XEP_HANG`:** Khi `TRAN_DAU.TrangThai` chuyển sang `DaKetThuc`, trigger tự động cộng dồn `SoTran`, `Thang/Hoa/Thua`, `BanThang`, `BanThua`, `HieuSo`, `Diem = Thang*3 + Hoa` và tính lại `XepHang` theo đúng thứ tự ưu tiên của `BR-08`.
