[H2] Mô tả bài toán

[H3] Giới thiệu hệ thống quản lý đặt sân và giải đấu thể thao

Trong bối cảnh đời sống tinh thần và nhu cầu rèn luyện sức khỏe cộng đồng ngày càng nâng cao, mô hình **Tổ hợp sân thể thao đa năng và tổ chức giải đấu phong trào** (điển hình là cụm sân bóng đá mini cỏ nhân tạo 5 người, 7 người kết hợp sân cầu lông và pickleball) đang phát triển mạnh mẽ tại các khu đô thị, khu công nghiệp và khu vực lân cận trường đại học. Để làm cơ sở thực tiễn cho bài toán phân tích và thiết kế, đề tài xây dựng mô hình nghiệp vụ dựa trên một cơ sở tiêu biểu là **Cụm sân thể thao Long An Sport Arena** (quy mô gồm 06 sân bóng đá mini 5 người, 02 sân bóng đá 7 người có thể ghép từ sân 5, 04 sân cầu lông/pickleball, khu vực căn-tin dịch vụ nước giải khát, kho dụng cụ cho thuê và bãi giữ xe).

Hoạt động kinh doanh cốt lõi của cụm sân bao gồm hai mảng nghiệp vụ gắn bó chặt chẽ với nhau:
- **Mảng dịch vụ cho thuê sân theo khung giờ (Đặt sân lẻ và đặt sân cố định theo tháng):** Phục vụ các nhóm sinh viên, đội bóng công ty, câu lạc bộ thể thao có nhu cầu đặt sân tập luyện, giao hữu hằng ngày theo các khung giờ từ `05:30` đến `22:30`, kèm theo dịch vụ bán nước uống, cho thuê bóng, áo tập, vợt và thuê trọng tài điều khiển trận đấu.
- **Mảng tổ chức và điều hành giải đấu thể thao phong trào:** Định kỳ hằng tháng hoặc hằng quý, cụm sân đứng ra tổ chức (hoặc phối hợp với doanh nghiệp, trường học tổ chức) các giải đấu cúp phong trào quy mô từ 8 đến 32 đội theo thể thức vòng tròn tính điểm, chia bảng đấu kết hợp vòng loại trực tiếp (Knock-out). Hoạt động giải đấu không chỉ tạo nguồn thu lệ phí và dịch vụ mà còn góp phần quảng bá thương hiệu và duy trì lượng khách hàng trung thành cho cụm sân.

**Hệ thống quản lý đặt sân và giải đấu thể thao** được đề xuất nhằm số hóa toàn diện hai mảng nghiệp vụ trên trong một nền tảng tập trung thống nhất, kết nối chặt chẽ giữa khách hàng/đội trưởng (đặt sân và đăng ký giải trực tuyến), nhân viên trực sân (tiếp nhận, check-in, thu tiền, bán dịch vụ) và quản trị viên/ban tổ chức giải (quản trị sân, bảng giá, xếp lịch giải, cập nhật tỷ số, theo dõi doanh thu).

[H3] Khảo sát hiện trạng hệ thống

Qua quá trình khảo sát thực tế tại các cụm sân thể thao phong trào quy mô tương đương, hiện trạng vận hành truyền thống đang diễn ra theo phương thức thủ công kết hợp bán thủ công với nhiều điểm rời rạc:

- **Quản lý lịch đặt sân bằng sổ giấy, bảng trắng và tin nhắn rời rạc:** Khách hàng muốn đặt sân phải gọi điện trực tiếp cho quản lý sân hoặc nhắn tin qua Zalo/Facebook. Nhân viên ghi lại thông tin (tên khách, số điện thoại, sân số mấy, giờ đá, đã cọc hay chưa) vào cuốn sổ đặt sân hoặc file Excel cục bộ trên một máy tính duy nhất tại quầy.
- **Không có cơ chế kiểm tra trùng lịch tự động:** Vào các khung giờ cao điểm (17:30 – 21:00) hoặc dịp cuối tuần, khi có nhiều nhân viên luân phiên trực ca hoặc chủ sân nhận đặt sân qua điện thoại khi không có mặt tại quầy, hiện tượng hai đội bóng cùng được ghi trùng một sân vào cùng khung giờ rất dễ xảy ra.
- **Quản lý tiền cọc, đổi lịch, hủy lịch và dịch vụ đi kèm thiếu chặt chẽ:** Các khoản tiền đặt cọc chuyển khoản thường chỉ lưu ảnh chụp màn hình trong tin nhắn, gây khó khăn khi đối chiếu lúc khách đến sân thanh toán phần còn lại. Việc ghi nhận nước uống, thuê bóng, thuê trọng tài phát sinh trong lúc đá chủ yếu viết tay lên giấy nháp, dễ quên tính tiền hoặc cộng nhầm hóa đơn.
- **Điều hành giải đấu hoàn toàn thủ công:** Khi có giải đấu, ban tổ chức thu danh sách cầu thủ qua file Word/Excel hoặc ảnh chụp giấy, bốc thăm chia bảng bằng tay, tự ghép lịch thi đấu vào bảng lịch sân (rất dễ xung đột với lịch khách đã đặt cố định từ trước), rồi tự nhập tỷ số vào Excel để tính điểm, hiệu số bàn thắng bại và gửi ảnh chụp bảng xếp hạng vào nhóm chat cho các đội xem.
- **Báo cáo doanh thu chậm và thiếu tính trực quan:** Cuối ngày hoặc cuối tháng, chủ sân phải tự cộng từng tờ phiếu thu viết tay để tính tổng doanh thu tiền sân, tiền dịch vụ, lệ phí giải đấu và tỷ lệ lấp đầy của từng sân, tốn nhiều thời gian mà vẫn dễ phát sinh sai lệch.

[H3] Mô tả các quy trình nghiệp vụ

Từ kết quả khảo sát hiện trạng, hệ thống cần chuẩn hóa và tự động hóa **05 quy trình nghiệp vụ cốt lõi** sau đây:

- **Quy trình 1 – Quản lý đặt sân (trực tuyến và tại quầy):** Khách hàng chọn ngày, loại sân và khung giờ mong muốn để tra cứu danh sách sân còn trống theo thời gian thực. Sau khi chọn sân phù hợp, hệ thống tự động tính đơn giá (phân biệt giờ thường, giờ cao điểm, ngày cuối tuần/lễ) và số tiền đặt cọc tối thiểu. Khách hàng xác nhận thông tin, thực hiện đặt cọc; hệ thống lập **Phiếu đặt sân**, khóa khung giờ tương ứng để chống trùng lịch và gửi mã đặt sân cho khách. Trường hợp khách đặt trực tiếp tại quầy hoặc qua điện thoại, nhân viên trực sân thực hiện lập phiếu hộ trên hệ thống với cùng cơ chế kiểm tra trùng lịch.
- **Quy trình 2 – Đổi lịch và hủy lịch đặt sân:** Khi khách hàng có nhu cầu thay đổi khung giờ/sân hoặc hủy lịch đã đặt, hệ thống kiểm tra thời gian còn lại so với giờ bắt đầu đá. Nếu yêu cầu thực hiện trước mốc quy định (ví dụ trước 12 giờ), hệ thống cho phép chuyển sang khung giờ trống mới (tự động bù trừ chênh lệch giá nếu có) hoặc hủy phiếu và ghi nhận hoàn cọc theo chính sách. Nếu hủy sát giờ hoặc khách không đến sân quá thời gian giữ chỗ, hệ thống cập nhật trạng thái hủy/mất cọc và tự động giải phóng sân trống để phục vụ khách khác.
- **Quy trình 3 – Nhận sân (Check-in), sử dụng dịch vụ đi kèm và thanh toán:** Khi khách hàng đến sân, nhân viên tra cứu mã phiếu đặt sân để xác nhận nhận sân (Check-in). Trong quá trình thi đấu, nếu khách gọi thêm nước uống, thuê bóng, áo tập hoặc trọng tài, nhân viên ghi nhận trực tiếp các dịch vụ này vào phiếu đặt sân đang hoạt động. Khi kết thúc trận đấu, hệ thống tự động tổng hợp **Hóa đơn thanh toán** gồm: tiền thuê sân + tổng tiền dịch vụ đi kèm – tiền đã đặt cọc = số tiền thực thu còn lại, ghi nhận hình thức thanh toán (tiền mặt hoặc chuyển khoản) và in/xuất hóa đơn.
- **Quy trình 4 – Tổ chức và điều hành giải đấu thể thao:** Ban tổ chức tạo mới giải đấu (tên giải, môn thể thao, thể thức vòng tròn hoặc chia bảng + loại trực tiếp, số đội tối đa, lệ phí, ngày khai mạc – bế mạc, quy định điểm thắng/hòa/thua). Các đội bóng/khách hàng gửi hồ sơ đăng ký tham gia kèm danh sách thành viên và nộp lệ phí. Sau khi duyệt đủ số đội hợp lệ, ban tổ chức tiến hành chia bảng và xếp lịch thi đấu; **mỗi trận đấu được gắn trực tiếp với một sân và khung giờ cụ thể trên lịch sân** để tự động khóa lịch, tuyệt đối không trùng với lịch đặt sân vãng lai và không xếp một đội đá hai trận trùng giờ. Sau mỗi trận, nhân viên/ban tổ chức cập nhật tỷ số, số bàn thắng, thẻ phạt; hệ thống lập tức tính toán lại điểm số, hiệu số và cập nhật **Bảng xếp hạng (BXH)** theo thời gian thực.
- **Quy trình 5 – Thống kê, báo cáo và quản trị hệ thống:** Cuối ngày, cuối tuần hoặc cuối tháng, quản trị viên tra cứu các báo cáo tổng hợp gồm: doanh thu tiền sân, doanh thu dịch vụ đi kèm, doanh thu lệ phí giải đấu, số lượng phiếu đặt/hủy, tỷ lệ lấp đầy sân theo từng khung giờ và báo cáo tổng kết giải đấu. Đồng thời, quản trị viên quản lý danh mục sân, bảng giá, tài khoản nhân viên và phân quyền truy cập theo vai trò.

[H3] Các biểu mẫu sử dụng trong quản lý

Trong thực tế quản lý cụm sân và giải đấu, dữ liệu đầu vào và đầu ra được thể hiện thông qua các chứng từ, biểu mẫu chuẩn hóa. Dưới đây là 04 biểu mẫu quan trọng nhất được dùng làm cơ sở xác định các thuộc tính thực thể ở bước phân tích dữ liệu:

[TABLE_CAPTION] Biểu mẫu 01 – Phiếu đặt sân thể thao
| Trường thông tin | Giá trị minh họa | Ghi chú nghiệp vụ |
|---|---|---|
| Mã phiếu đặt sân | `PDS-20260415-0012` | Sinh tự động, duy nhất |
| Khách hàng / SĐT | Nguyễn Minh Tuấn – `0912.345.678` | Liên kết hồ sơ khách hàng |
| Tên sân / Loại sân | Sân số 02 – Bóng đá mini 5 người | Thuộc danh mục sân |
| Ngày đá / Khung giờ | `15/04/2026` \| `18:00 – 19:30` | Khung giờ cao điểm |
| Giá thuê sân / Tiền cọc | `350.000 VNĐ` / `100.000 VNĐ` | Đã đặt cọc chuyển khoản |
| Trạng thái phiếu | `Đã xác nhận cọc` | Chờ xác nhận / Đã cọc / Đang đá / Hoàn tất / Đã hủy |

[TABLE_CAPTION] Biểu mẫu 02 – Hóa đơn thanh toán sân và dịch vụ đi kèm
| STT | Nội dung dịch vụ | ĐVT | Số lượng | Đơn giá (VNĐ) | Thành tiền (VNĐ) |
|---|---|---|---|---|---|
| 1 | Thuê Sân số 02 (18:00–19:30, Cao điểm) | Ca (90p) | 1 | 350.000 | 350.000 |
| 2 | Nước suối đóng chai 500ml | Chai | 10 | 10.000 | 100.000 |
| 3 | Nước tăng lực thể thao | Chai | 6 | 15.000 | 90.000 |
| 4 | Thuê áo tập (bộ 5 áo) | Bộ | 1 | 30.000 | 30.000 |
| **Tổng cộng** | **Tổng tiền: 570.000 VNĐ** | **Đã cọc:** | **100.000** | **Còn phải thu:** | **470.000 VNĐ** |

[TABLE_CAPTION] Biểu mẫu 03 – Hồ sơ đăng ký đội bóng tham gia giải đấu
| Trường thông tin | Giá trị minh họa | Ghi chú nghiệp vụ |
|---|---|---|
| Tên giải đấu | Cúp Bóng Đá Sinh Viên Long An 2026 | Liên kết mã giải đấu |
| Tên đội bóng / Mã đội | FC Công Nghệ 24TH (`DB-008`) | Tên duy nhất trong giải |
| Đội trưởng / SĐT | Lê Nhật Hào – `0987.654.321` | Người đại diện nhận thông báo |
| Số lượng cầu thủ | 10 cầu thủ (kèm số áo, CCCD/MSSV) | Tối thiểu 7, tối đa 14 cầu thủ |
| Lệ phí giải / Trạng thái | `1.500.000 VNĐ` – `Đã duyệt` | Chờ duyệt / Đã duyệt / Từ chối |

[TABLE_CAPTION] Biểu mẫu 04 – Biên bản kết quả trận đấu và Bảng xếp hạng
| Vòng / Bảng | Trận đấu | Sân & Giờ thi đấu | Tỷ số | Thẻ vàng / Đỏ | Trạng thái |
|---|---|---|---|---|---|
| Vòng 1 – Bảng A | FC Công Nghệ 24TH vs FC Kinh Tế K24 | Sân 01 – 18:00 (20/04) | 3 – 1 | 1V / 0Đ – 2V / 0Đ | Đã kết thúc |
| Vòng 1 – Bảng A | FC Xây Dựng vs FC Quản Trị | Sân 02 – 18:00 (20/04) | 2 – 2 | 0V / 0Đ – 1V / 0Đ | Đã kết thúc |

[H3] Đánh giá hiện trạng và đề xuất giải pháp

Tổng hợp từ khảo sát thực tế cho thấy phương thức quản lý hiện tại tồn tại bốn nhóm hạn chế nghiêm trọng: (1) **Độ chính xác thấp**, dễ trùng lịch sân và sai sót khi tính tiền dịch vụ hoặc cộng điểm giải đấu; (2) **Tốc độ phục vụ chậm**, khách hàng phải chờ xác nhận qua điện thoại/tin nhắn và không tra cứu được lịch sân trống chủ động; (3) **Thiếu liên kết dữ liệu** giữa mảng đặt sân thường ngày với mảng xếp lịch giải đấu, dẫn đến xung đột tài nguyên sân bãi; (4) **Khó kiểm soát tài chính**, khó đối soát tiền cọc và chậm trễ trong việc tổng hợp báo cáo doanh thu cho chủ đầu tư.

Từ những phân tích đó, giải pháp được đề xuất là xây dựng **Hệ thống thông tin quản lý đặt sân và giải đấu thể thao tập trung** trên nền tảng ứng dụng Web (tương thích tốt trên cả máy tính tại quầy và trình duyệt điện thoại di động) kết hợp hệ quản trị cơ sở dữ liệu quan hệ. Giải pháp mới mang lại các giá trị đột phá:
- **Tự động khóa khung giờ chống trùng lịch tuyệt đối** giữa khách đặt online, nhân viên đặt tại quầy và lịch thi đấu của các giải đấu.
- **Tính giá tự động và minh bạch tài chính** theo bảng giá cấu hình sẵn (giờ thường/cao điểm/cuối tuần), tự động trừ tiền cọc và cộng dịch vụ khi xuất hóa đơn.
- **Tự động hóa điều hành giải đấu** từ khâu đăng ký đội, xếp lịch gắn với lịch sân đến việc cập nhật tỷ số và tự động tính bảng xếp hạng theo tiêu chí điểm số, hiệu số bàn thắng bại, tổng bàn thắng.
- **Cung cấp báo cáo quản trị tức thời** giúp chủ sân nắm bắt ngay doanh thu, công suất khai thác từng sân và xu hướng sử dụng dịch vụ để tối ưu chiến lược kinh doanh.

[H3] Xác định yêu cầu chức năng

Dựa trên các quy trình nghiệp vụ đã chuẩn hóa, toàn bộ yêu cầu chức năng của hệ thống được phân nhóm theo ba vai trò người dùng chính như bảng tổng hợp sau:

[TABLE_CAPTION] Danh mục yêu cầu chức năng của Hệ thống quản lý đặt sân và giải đấu thể thao
| Nhóm chức năng | Mã YC | Tên yêu cầu chức năng | Mô tả tóm tắt | Đối tượng sử dụng |
|---|---|---|---|---|
| 1. Tài khoản & Phân quyền | FR-01 | Đăng ký, đăng nhập, đổi mật khẩu | Xác thực người dùng và quản lý thông tin cá nhân | Tất cả người dùng |
| 1. Tài khoản & Phân quyền | FR-02 | Quản lý tài khoản và phân quyền | Tạo/khóa tài khoản nhân viên, gán vai trò (Admin, Nhân viên, Khách hàng) | Quản trị viên |
| 2. Sân & Bảng giá | FR-03 | Quản lý danh mục sân và loại sân | Thêm, sửa, cập nhật trạng thái sân (Hoạt động / Bảo trì / Ngưng) | Quản trị viên |
| 2. Sân & Bảng giá | FR-04 | Cấu hình khung giờ và bảng giá | Thiết lập khung giờ, giá giờ thường, cao điểm, cuối tuần/lễ | Quản trị viên |
| 3. Đặt sân & Thanh toán | FR-05 | Tra cứu sân trống theo thời gian thực | Lọc sân trống theo ngày, loại sân, khung giờ và xem đơn giá | Khách hàng, Nhân viên |
| 3. Đặt sân & Thanh toán | FR-06 | Lập phiếu đặt sân và đặt cọc | Tạo phiếu đặt sân, kiểm tra chống trùng lịch, ghi nhận cọc | Khách hàng, Nhân viên |
| 3. Đặt sân & Thanh toán | FR-07 | Đổi lịch và hủy lịch đặt sân | Đổi sang khung giờ trống khác hoặc hủy phiếu theo chính sách cọc | Khách hàng, Nhân viên |
| 3. Đặt sân & Thanh toán | FR-08 | Nhận sân, ghi dịch vụ & thanh toán | Check-in nhận sân, thêm nước/dụng cụ/trọng tài, xuất hóa đơn | Nhân viên |
| 4. Giải đấu thể thao | FR-09 | Tạo và quản lý thông tin giải đấu | Khởi tạo giải đấu, thể thức, thời gian, lệ phí, số đội tối đa | Quản trị viên (BTC) |
| 4. Giải đấu thể thao | FR-10 | Đăng ký đội bóng & duyệt hồ sơ | Đội trưởng tạo đội, nộp danh sách cầu thủ; BTC duyệt hồ sơ & lệ phí | Khách hàng, Quản trị viên |
| 4. Giải đấu thể thao | FR-11 | Chia bảng và xếp lịch thi đấu | Phân bảng đấu, xếp cặp đấu gắn sân & khung giờ (tự động khóa sân) | Quản trị viên (BTC) |
| 4. Giải đấu thể thao | FR-12 | Cập nhật tỷ số & tính BXH tự động | Nhập kết quả trận đấu, thẻ phạt; hệ thống tự cập nhật bảng xếp hạng | Nhân viên, Quản trị viên |
| 5. Thống kê báo cáo | FR-13 | Thống kê doanh thu & hiệu suất sân | Báo cáo doanh thu sân/dịch vụ/giải đấu theo ngày/tháng, tỷ lệ lấp đầy | Quản trị viên |

[H3] Xác định yêu cầu phi chức năng

Bên cạnh các yêu cầu chức năng, để hệ thống vận hành ổn định, an toàn và thân thiện trong môi trường thực tế, các yêu cầu phi chức năng bắt buộc được xác lập như sau:

[TABLE_CAPTION] Các yêu cầu phi chức năng của hệ thống
| STT | Nhóm tiêu chí | Mã YC | Yêu cầu cụ thể |
|---|---|---|---|
| 1 | Hiệu năng (Performance) | NFR-01 | Thời gian phản hồi tra cứu lịch sân trống và tải bảng xếp hạng không quá **2 giây**; hỗ trợ tối thiểu **200 người dùng truy cập đồng thời** vào khung giờ cao điểm mà không bị nghẽn. |
| 2 | Độ tin cậy & Toàn vẹn | NFR-02 | Bảo đảm cơ chế giao dịch nguyên tử (Transaction) khi đặt sân nhằm **ngăn chặn tuyệt đối xung đột đặt trùng** khi hai khách bấm đặt cùng một sân vào cùng thời điểm. |
| 3 | Bảo mật (Security) | NFR-03 | Mật khẩu người dùng phải được mã hóa băm an toàn (bcrypt/Argon2); truyền tải dữ liệu qua HTTPS; phân quyền truy cập chặt chẽ theo vai trò (RBAC) và ghi nhật ký (Audit Log) các thao tác thanh toán, hủy sân, sửa tỷ số. |
| 4 | Tính khả dụng (Usability) | NFR-04 | Giao diện tiếng Việt trực quan, hỗ trợ hiển thị lịch sân dạng lưới (Grid/Timeline) theo màu sắc rõ ràng (Trống – Đã đặt – Giải đấu – Bảo trì), tương thích tốt trên cả máy tính và điện thoại di động (Responsive). |
| 5 | Sao lưu & Sẵn sàng | NFR-05 | Hệ thống đạt độ sẵn sàng tối thiểu **99%** trong khung giờ mở cửa (05:00–23:00); tự động sao lưu cơ sở dữ liệu hằng ngày để bảo đảm khôi phục nhanh khi xảy ra sự cố. |
| 6 | Khả năng bảo trì & Mở rộng | NFR-06 | Kiến trúc phân lớp rõ ràng, cơ sở dữ liệu chuẩn hóa 3NF cho phép dễ dàng bổ sung thêm loại sân thể thao mới (cầu lông, pickleball, tennis), chi nhánh mới hoặc tích hợp cổng thanh toán QR tự động sau này. |

[H3] Xác định các quy tắc nghiệp vụ

Các quy tắc nghiệp vụ (Business Rules) là những ràng buộc mang tính bắt buộc phản ánh chính sách vận hành của cụm sân và điều lệ giải đấu. Mọi thiết kế cơ sở dữ liệu và logic xử lý ở các phần sau đều phải tuân thủ nghiêm ngặt tập quy tắc sau:

- **BR-01 (Quy tắc chống trùng lịch tuyệt đối):** Tại cùng một ngày và cùng một khung giờ, một sân thể thao chỉ được phép gắn với **tối đa một** lịch hoạt động hợp lệ (hoặc một phiếu đặt sân đang hiệu lực, hoặc một trận đấu của giải đấu, hoặc lịch bảo trì sân). Mọi yêu cầu tạo mới vi phạm điều kiện này phải bị hệ thống từ chối ngay lập tức.
- **BR-02 (Quy tắc đặt cọc và giữ chỗ):** Phiếu đặt sân trực tuyến phải được đặt cọc tối thiểu **30% giá trị tiền sân** trong vòng **15 phút** kể từ lúc khởi tạo. Nếu quá 15 phút chưa xác nhận cọc, hệ thống tự động hủy phiếu giữ chỗ tạm và mở lại sân trống.
- **BR-03 (Quy tắc đổi lịch và hủy lịch):** Khách hàng được phép **đổi lịch miễn phí 01 lần** hoặc **hủy lịch và hoàn 100% tiền cọc** nếu thực hiện trước giờ bắt đầu đá ít nhất **12 giờ**. Nếu hủy trong khoảng từ **4 đến dưới 12 giờ** trước giờ đá, hoàn **50% tiền cọc**. Nếu hủy dưới **4 giờ** hoặc không đến nhận sân quá **20 phút** sau giờ đặt, tiền cọc không được hoàn lại.
- **BR-04 (Quy tắc tính giá linh hoạt):** Giá thuê sân phụ thuộc vào loại sân và khung giờ: khung giờ thấp điểm (`05:30–16:00` ngày thường) áp dụng đơn giá cơ bản; khung giờ cao điểm (`16:00–22:30` ngày thường và cả ngày thứ Bảy, Chủ nhật, ngày lễ) áp dụng hệ số hoặc đơn giá cao điểm cấu hình sẵn.
- **BR-05 (Quy tắc thanh toán hóa đơn):** Số tiền khách phải thanh toán cuối cùng được tính theo công thức: `TongThanhToan = TienSan + TongTienDichVu - TienDaCoc`, và không được nhỏ hơn `0`. Mỗi phiếu đặt sân ở trạng thái hoàn tất chỉ phát sinh duy nhất một hóa đơn quyết toán chính thức.
- **BR-06 (Quy tắc đăng ký và duyệt đội tham gia giải đấu):** Mỗi đội bóng chỉ được đăng ký **01 lần** trong cùng một giải đấu; tổng số đội được duyệt không được vượt quá số lượng tối đa của giải đấu; danh sách cầu thủ của đội phải đáp ứng số lượng tối thiểu theo điều lệ trước ngày đóng đăng ký.
- **BR-07 (Quy tắc xếp lịch thi đấu không xung đột):** Một trận đấu trong giải chỉ được xếp vào sân và khung giờ đang hoàn toàn trống (sau khi xếp xong hệ thống tự động khóa sân tương ứng). Đồng thời, **một đội bóng không được xếp thi đấu hai trận trùng khung giờ** trong cùng một ngày.
- **BR-08 (Quy tắc tính điểm và xếp hạng vòng bảng):** Sau khi kết quả trận đấu được xác nhận, hệ thống tự động cộng điểm: **Thắng = 3 điểm**, **Hòa = 1 điểm**, **Thua = 0 điểm**. Thứ hạng trên bảng xếp hạng được sắp xếp theo thứ tự ưu tiên: (1) Tổng điểm giảm dần; (2) Hiệu số bàn thắng bại (`BanThang - BanThua`) giảm dần; (3) Tổng số bàn thắng ghi được giảm dần; (4) Số thẻ phạt tăng dần (ưu tiên Fair-play).
