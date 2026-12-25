[SUB] 1. Kết quả đạt được

Sau quá trình nghiên cứu nghiêm túc cơ sở lý thuyết kết hợp khảo sát thực tế quy trình vận hành tại các cụm sân thể thao phong trào, đề tài **“Phân tích và thiết kế hệ thống quản lý đặt sân và giải đấu thể thao”** đã hoàn thành trọn vẹn toàn bộ các mục tiêu đặt ra ban đầu:

- **Về mặt cơ sở lý thuyết:** Hệ thống hóa đầy đủ và rõ ràng các khái niệm cốt lõi về hệ thống thông tin, năm thành phần cấu thành, vai trò và quy trình phân tích thiết kế theo vòng đời phát triển hệ thống (SDLC); trình bày sâu sắc ký pháp và nguyên tắc xây dựng của cả hai phương pháp kinh điển là phân tích thiết kế hướng cấu trúc (BFD, DFD, ERD) và hướng đối tượng với UML (Use Case, Activity, Sequence, Class Diagram).
- **Về mặt phân tích nghiệp vụ thực tế:** Chuẩn hóa thành công 05 quy trình nghiệp vụ trọng tâm (đặt sân & đặt cọc, đổi/hủy lịch theo mốc thời gian, check-in nhận sân & thanh toán dịch vụ đi kèm, tổ chức & điều hành giải đấu thể thao, thống kê báo cáo), thiết lập 04 biểu mẫu chứng từ thực tế, 13 nhóm yêu cầu chức năng (`FR-01` đến `FR-13`), 06 nhóm yêu cầu phi chức năng (`NFR-01` đến `NFR-06`) và 08 quy tắc nghiệp vụ chặt chẽ (`BR-01` đến `BR-08`) đặc biệt giải quyết triệt để bài toán chống trùng lịch giữa khách đặt lẻ và lịch thi đấu giải.
- **Về mặt mô hình hóa hệ thống (15 sơ đồ và giao diện trực quan):** Xây dựng đồng bộ và nhất quán bộ sơ đồ hướng cấu trúc (BFD, DFD mức ngữ cảnh, DFD mức 0, DFD mức 1, ERD 12 thực thể), bộ biểu đồ UML hướng đối tượng (Use Case tổng quát, Use Case chi tiết kèm bảng đặc tả cho các ca sử dụng trọng tâm, Activity Diagram 3 làn Swimlane, Sequence Diagram có khung rẽ nhánh `alt`, Class Diagram đầy đủ thuộc tính và phương thức).
- **Về mặt thiết kế cơ sở dữ liệu và giao diện:** Chuyển đổi chính xác mô hình ERD sang 12 bảng dữ liệu quan hệ đạt **dạng chuẩn 3NF**, đặc tả chi tiết kiểu dữ liệu, khóa chính, khóa ngoại, Filtered Unique Index và các Trigger ràng buộc toàn vẹn; đồng thời hoàn thiện thiết kế chi tiết cho 11 giao diện màn hình chức năng kèm 04 mẫu giao diện trực quan (Grid đặt sân theo thời gian thực, thanh toán hóa đơn, điều hành giải đấu – BXH tự động, Dashboard doanh thu).

[SUB] 2. Hạn chế của đề tài

Bên cạnh những kết quả tích cực đạt được, do khuôn khổ thời gian của học phần và phạm vi tập trung vào giai đoạn phân tích – thiết kế, báo cáo vẫn còn tồn tại một số hạn chế nhất định cần tiếp tục hoàn thiện:

- **Chưa triển khai cài đặt mã nguồn hoàn chỉnh:** Sản phẩm hiện tại dừng ở bộ hồ sơ phân tích, thiết kế cơ sở dữ liệu và giao diện minh họa (wireframe/mockup), chưa hiện thực hóa thành sản phẩm Web/Mobile chạy thực tế trên môi trường production để đo đạc hiệu năng tải thực sự.
- **Quy mô thể thức giải đấu còn ở mức cơ bản:** Thiết kế hiện tại hỗ trợ tốt các giải đấu thể thức vòng tròn tính điểm và chia bảng kết hợp loại trực tiếp cho các môn đối kháng tập thể (bóng đá mini), chưa mô hình hóa sâu các thể thức đặc thù như đánh nhánh thua (Double Elimination) hay tính điểm theo set của cầu lông/pickleball chuyên nghiệp.
- **Chưa đi sâu vào tích hợp dịch vụ bên thứ ba:** Các nghiệp vụ thanh toán chuyển khoản QR (VietQR/SePay) và gửi thông báo tự động qua Zalo OA/SMS mới dừng ở mức đề xuất luồng nghiệp vụ, chưa đặc tả chi tiết giao thức Webhook đối soát giao dịch tự động.

[SUB] 3. Hướng phát triển

Từ nền tảng phân tích và thiết kế vững chắc đã xây dựng trong báo cáo này, hệ thống hoàn toàn có thể được tiếp tục triển khai và mở rộng trong các học phần đồ án chuyên ngành hoặc dự án thực tế theo các hướng sau:

- **Triển khai hoàn chỉnh ứng dụng Web và Mobile App:** Dựa trên biểu đồ lớp và lược đồ 12 bảng CSDL chuẩn 3NF để xây dựng hệ thống Backend (ASP.NET Core / Node.js / Java Spring Boot kết hợp SQL Server hoặc PostgreSQL) và Frontend Responsive (React / Vue / Flutter), đưa vào thử nghiệm thực tế tại các cụm sân thể thao địa phương.
- **Tích hợp thanh toán VietQR tự động và thông báo đa kênh:** Kết nối API đối soát giao dịch ngân hàng (Webhook) để tự động xác nhận tiền cọc ngay trong vài giây mà không cần nhân viên kiểm tra thủ công; tích hợp gửi nhắc lịch đá trước 1 giờ và thông báo lịch thi đấu giải qua Zalo OA / Email.
- **Mở rộng quản lý chuỗi nhiều cơ sở và tính năng cộng đồng:** Bổ sung thực thể `CO_SO_SAN` để quản lý chuỗi nhiều cụm sân tập trung; phát triển thêm tính năng **tìm đối thủ giao hữu (Ghép kèo)**, **đánh giá chất lượng sân** và **tích điểm thành viên thân thiết** nhằm gia tăng tương tác và giữ chân người chơi lâu dài.
- **Ứng dụng phân tích dữ liệu và gợi ý giá linh hoạt:** Khai thác dữ liệu lịch sử đặt sân để dự báo nhu cầu theo mùa, tự động đề xuất chương trình khuyến mãi vào các khung giờ thấp điểm buổi trưa giúp tối ưu hóa tỷ lệ lấp đầy sân cho chủ đầu tư.
