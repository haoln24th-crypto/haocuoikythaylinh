[H2] Phân tích và thiết kế hệ thống theo hướng cấu trúc

Phân tích và thiết kế hệ thống theo hướng cấu trúc (Structured Analysis and Design – SAD) là phương pháp tiếp cận truyền thống nhưng vẫn giữ nguyên giá trị nền tảng trong việc mô hình hóa các hệ thống quản lý nghiệp vụ [CITE:3]. Phương pháp này tiếp cận hệ thống theo tư duy **phân rã từ trên xuống (Top-Down)**, tách biệt rõ ràng giữa góc nhìn **chức năng – xử lý** (hệ thống làm những việc gì và dữ liệu di chuyển ra sao) với góc nhìn **dữ liệu** (hệ thống cần lưu trữ những thực thể và mối quan hệ nào). Ba công cụ cốt lõi của phương pháp hướng cấu trúc bao gồm: Sơ đồ phân cấp chức năng (BFD), Sơ đồ luồng dữ liệu (DFD) và Sơ đồ thực thể – liên kết (ERD).

[H3] Sơ đồ phân cấp chức năng (Business Function Diagram – BFD)

**Sơ đồ phân cấp chức năng** (Business Function Diagram – BFD, còn gọi là biểu đồ phân rã chức năng) là công cụ mô hình hóa nghiệp vụ ở mức tổng quan, dùng để biểu diễn cấu trúc phân cấp theo hình cây của tất cả các chức năng nghiệp vụ mà tổ chức hoặc hệ thống cần thực hiện. BFD trả lời trực tiếp câu hỏi **“Hệ thống thực hiện những chức năng gì?”** mà chưa đi sâu vào trình tự thời gian, điều kiện rẽ nhánh hay chi tiết dữ liệu trao đổi giữa các chức năng.

Về mặt ký pháp, sơ đồ BFD có cấu trúc hết sức trực quan, gồm hai thành phần chính: các **hình chữ nhật** đại diện cho từng chức năng (tên chức năng thường được đặt bằng một cụm động từ rõ nghĩa như *Quản lý đặt sân*, *Xếp lịch thi đấu*, *Thống kê doanh thu*) và các **đường thẳng nối** thể hiện quan hệ phân cấp cha – con (một chức năng tổng quát ở mức trên được phân rã thành các chức năng con chi tiết hơn ở mức dưới). Chức năng ở gốc cây (mức 0) chính là tên toàn bộ hệ thống.

Để xây dựng một sơ đồ BFD chuẩn xác và dễ kiểm chứng, nhà phân tích cần tuân thủ nghiêm ngặt bốn nguyên tắc cơ bản:
- **Nguyên tắc phân rã đầy đủ (Completeness):** Tập hợp tất cả các chức năng con trực tiếp của một chức năng cha phải bao quát trọn vẹn toàn bộ phạm vi công việc của chức năng cha đó, không bỏ sót nghiệp vụ quan trọng nào.
- **Nguyên tắc độc lập và không trùng lặp (Disjointness):** Các chức năng cùng cấp trong cùng một nhánh hoặc khác nhánh không được chồng chéo nhiệm vụ với nhau; mỗi nghiệp vụ chỉ nên thuộc về một chức năng lá xác định.
- **Nguyên tắc nhất quán về mức độ chi tiết (Consistency):** Các nút lá (chức năng ở mức thấp nhất không phân rã thêm) cần tương đồng về độ lớn nghiệp vụ, tránh tình trạng một nhánh phân rã quá sâu trong khi nhánh khác lại dừng quá sơ sài.
- **Nguyên tắc hướng nghiệp vụ (Business-Oriented):** Các nhánh chức năng phải phản ánh đúng bản chất hoạt động của tổ chức chứ không nên rập khuôn cứng nhắc theo sơ đồ phòng ban hành chính (vì cơ cấu nhân sự có thể thay đổi theo thời gian, còn nghiệp vụ cốt lõi thì ổn định hơn).

Trong dự án quản lý đặt sân và giải đấu thể thao, BFD giúp chủ sân và đội ngũ kỹ thuật nhìn thấy ngay toàn bộ bản đồ chức năng của hệ thống gồm các phân hệ lớn (Quản lý sân & khung giờ, Quản lý đặt sân & thanh toán, Quản lý giải đấu, Quản lý khách hàng & đội bóng, Thống kê báo cáo, Quản trị hệ thống) trước khi chuyển sang phân tích dòng chảy dữ liệu bằng DFD.

[H3] Sơ đồ luồng dữ liệu (Data Flow Diagram – DFD)

**Sơ đồ luồng dữ liệu** (Data Flow Diagram – DFD) là công cụ quan trọng nhất trong phân tích hướng cấu trúc, dùng để mô tả sự di chuyển của dữ liệu xuyên suốt hệ thống: dữ liệu đi vào từ đâu, được xử lý biến đổi qua những tiến trình nào, được lưu trữ ở kho dữ liệu nào và kết quả đầu ra được gửi tới tác nhân nào. Khác với lưu đồ thuật toán (Flowchart) tập trung vào luồng điều khiển (vòng lặp, rẽ nhánh), DFD chỉ tập trung vào **luồng dữ liệu** và **sự biến đổi dữ liệu**.

Sơ đồ DFD sử dụng bốn ký pháp tiêu chuẩn (theo hệ ký pháp Gane & Sarson hoặc Yourdon & DeMarco):

[TABLE_CAPTION] Các ký pháp chuẩn trong sơ đồ luồng dữ liệu (DFD)
| STT | Thành phần | Ký hiệu | Ý nghĩa và quy tắc đặt tên |
|---|---|---|---|
| 1 | Tác nhân ngoài (External Entity) | Hình chữ nhật | Cá nhân, tổ chức hoặc hệ thống bên ngoài trao đổi dữ liệu với hệ thống (danh từ, ví dụ: *Khách hàng*, *Nhân viên*). |
| 2 | Tiến trình xử lý (Process) | Hình tròn hoặc hình chữ nhật bo góc | Hoạt động tiếp nhận dữ liệu đầu vào, xử lý và tạo ra dữ liệu đầu ra (cụm động từ kèm mã số, ví dụ: *2.1 Lập phiếu đặt sân*). |
| 3 | Luồng dữ liệu (Data Flow) | Mũi tên có nhãn | Dòng thông tin di chuyển giữa các thành phần (danh từ mô tả gói dữ liệu, ví dụ: *Thông tin đặt sân*, *Hóa đơn thanh toán*). |
| 4 | Kho dữ liệu (Data Store) | Hình chữ nhật mở một đầu (hoặc hai vạch song song) | Nơi lưu trữ dữ liệu cố định để các tiến trình đọc/ghi (danh từ kèm ký hiệu `D1`, `D2`, ví dụ: *D3: Phiếu đặt sân*). |

Sơ đồ DFD được xây dựng theo **nhiều mức phân rã từ tổng quát đến chi tiết**:
- **DFD mức ngữ cảnh (Context Diagram):** Chỉ gồm **01 tiến trình duy nhất** đại diện cho toàn bộ hệ thống (mang mã số `0`), không có kho dữ liệu, cho thấy ranh giới hệ thống và toàn bộ các luồng dữ liệu giao tiếp giữa hệ thống với các tác nhân ngoài.
- **DFD mức 0 (Level 0 DFD):** Phân rã tiến trình duy nhất ở mức ngữ cảnh thành các tiến trình lớn tương ứng với các chức năng cấp 1 trên sơ đồ BFD (đánh số `1.0`, `2.0`, `3.0`...), đồng thời bổ sung đầy đủ các kho dữ liệu (`D1`, `D2`...) và luồng dữ liệu trao đổi giữa chúng.
- **DFD mức 1 (Level 1 DFD):** Tiếp tục phân rã từng tiến trình lớn ở mức 0 thành các tiến trình con chi tiết hơn (ví dụ tiến trình `2.0 Quản lý đặt sân` được tách thành `2.1 Tra cứu sân trống`, `2.2 Lập phiếu đặt sân`, `2.3 Xử lý đổi/hủy lịch`, `2.4 Check-in & thanh toán`).

Một nguyên tắc sống còn khi vẽ DFD là **quy tắc cân bằng (Balancing Rule)**: tất cả các luồng dữ liệu đi vào và đi ra của một tiến trình ở mức cha phải được bảo toàn chính xác về mặt ngữ nghĩa ở sơ đồ phân rã mức con. Ngoài ra, mọi luồng dữ liệu phải gắn với ít nhất một tiến trình (không được nối trực tiếp tác nhân với tác nhân, tác nhân với kho dữ liệu, hay kho dữ liệu với kho dữ liệu); mọi tiến trình phải có cả đầu vào lẫn đầu ra (tránh “lỗ đen” chỉ có đầu vào hoặc “phép màu” chỉ có đầu ra).

[H3] Sơ đồ thực thể – liên kết (Entity Relationship Diagram – ERD)

**Sơ đồ thực thể – liên kết** (Entity Relationship Diagram – ERD) do Peter Chen đề xuất năm 1976 là công cụ mô hình hóa dữ liệu ở mức khái niệm, giúp biểu diễn trực quan các đối tượng dữ liệu cần quản lý trong thế giới thực, các đặc trưng của chúng và các mối quan hệ giữa chúng một cách độc lập với hệ quản trị cơ sở dữ liệu cụ thể. ERD chính là cầu nối trực tiếp dẫn đến việc thiết kế cơ sở dữ liệu quan hệ chuẩn hóa ở giai đoạn sau.

Mô hình ERD bao gồm ba thành phần cốt lõi:
- **Thực thể (Entity) và Tập thực thể (Entity Set):** Là đối tượng, sự vật, con người hoặc sự kiện nghiệp vụ có thực và cần lưu trữ thông tin trong hệ thống (ví dụ: *SAN_THE_THAO*, *KHACH_HANG*, *PHIEU_DAT_SAN*, *GIAI_DAU*, *DOI_BONG*, *TRAN_DAU*). Thực thể được biểu diễn bằng hình chữ nhật với tên là danh từ viết hoa. Thực thể yếu (Weak Entity) là thực thể không thể tồn tại độc lập nếu thiếu thực thể chủ (ví dụ: *CHI_TIET_DICH_VU* phụ thuộc vào *HOA_DON*).
- **Thuộc tính (Attribute):** Là các tính chất mô tả thông tin chi tiết của thực thể hoặc mối liên kết (ví dụ thực thể *SAN_THE_THAO* có các thuộc tính *MaSan*, *TenSan*, *LoaiSan*, *GiaGioThuong*, *GiaGioCaoDiem*, *TrangThai*). Trong đó, **thuộc tính khóa (Key Attribute)** – được gạch chân – dùng để nhận diện duy nhất mỗi thể hiện của thực thể; ngoài ra còn có thuộc tính đơn, thuộc tính phức hợp, thuộc tính đa trị và thuộc tính suy diễn (ví dụ *TongTien* có thể suy diễn từ tiền sân cộng tiền dịch vụ).
- **Mối liên kết (Relationship) và Bản số (Cardinality):** Biểu diễn sự ràng buộc nghiệp vụ giữa hai hay nhiều thực thể (biểu diễn bằng hình thoi hoặc đường nối chân chim – Crow's Foot). Bản số xác định số lượng thể hiện tối thiểu và tối đa của thực thể này có thể liên kết với một thể hiện của thực thể kia, chia thành ba loại phổ biến:
  - **Một – Một (1:1):** Một thể hiện của A liên kết với tối đa một thể hiện của B và ngược lại (ví dụ: một *PHIEU_DAT_SAN* khi hoàn tất có tối đa một *HOA_DON* thanh toán chính).
  - **Một – Nhiều (1:N):** Một thể hiện của A có thể liên kết với nhiều thể hiện của B, nhưng mỗi B chỉ thuộc về một A (ví dụ: một *KHACH_HANG* có thể lập nhiều *PHIEU_DAT_SAN*, nhưng mỗi phiếu đặt chỉ thuộc về một khách hàng).
  - **Nhiều – Nhiều (N:M):** Nhiều thể hiện của A có thể liên kết với nhiều thể hiện của B (ví dụ: một *GIAI_DAU* có nhiều *DOI_BONG* tham gia và một *DOI_BONG* có thể tham dự nhiều *GIAI_DAU* khác nhau). Khi chuyển sang cơ sở dữ liệu quan hệ, mọi liên kết N:M sẽ được tách thành một bảng trung gian (như *DANG_KY_GIAI*).

[H2] Phân tích và thiết kế hệ thống theo hướng đối tượng

Phân tích và thiết kế hệ thống theo hướng đối tượng (Object-Oriented Analysis and Design – OOAD) tiếp cận thế giới thực dưới góc nhìn các **đối tượng (Object)** – mỗi đối tượng kết hợp chặt chẽ cả **dữ liệu (thuộc tính)** lẫn **hành vi xử lý (phương thức)** trong cùng một thực thể thống nhất [CITE:2]. Nhờ tính đóng gói, kế thừa, đa hình và trừu tượng hóa, OOAD giúp thu hẹp tối đa khoảng cách ngữ nghĩa giữa giai đoạn phân tích thiết kế với giai đoạn lập trình bằng các ngôn ngữ hiện đại (Java, C#, TypeScript, Python). Chuẩn mô hình hóa phổ biến nhất cho OOAD hiện nay là **UML (Unified Modeling Language)** với bốn biểu đồ trọng tâm sau.

[H3] Biểu đồ ca sử dụng (Use Case Diagram)

**Biểu đồ ca sử dụng** (Use Case Diagram) là biểu đồ UML mô tả các yêu cầu chức năng của hệ thống dưới góc nhìn của người dùng bên ngoài (tác nhân) [CITE:7]. Thay vì đi vào chi tiết kỹ thuật bên trong, biểu đồ Use Case cho thấy rõ **ai sử dụng hệ thống** và **họ có thể làm những gì với hệ thống**, từ đó xác lập phạm vi dự án và làm tài liệu giao tiếp hiệu quả với khách hàng.

Các thành phần cơ bản của biểu đồ Use Case bao gồm:
- **Tác nhân (Actor):** Biểu diễn bằng hình người que (stick figure), đại diện cho một vai trò người dùng hoặc hệ thống bên ngoài tương tác trực tiếp với hệ thống (ví dụ: *Khách hàng/Đội trưởng*, *Nhân viên trực sân*, *Quản trị viên/Ban tổ chức*).
- **Ca sử dụng (Use Case):** Biểu diễn bằng hình elip chứa cụm động từ mô tả một chuỗi hành động mang lại giá trị cụ thể cho tác nhân (ví dụ: *Đặt sân trực tuyến*, *Thanh toán hóa đơn*, *Xếp lịch thi đấu*).
- **Ranh giới hệ thống (System Boundary):** Khung hình chữ nhật bao quanh tất cả các ca sử dụng nhằm phân định rõ đâu là chức năng thuộc hệ thống, đâu là tác nhân bên ngoài.
- **Các mối quan hệ trong Use Case:**
  - **Kết hợp (Association):** Đường thẳng nối giữa tác nhân và ca sử dụng mà tác nhân đó thực hiện.
  - **Bao hàm (`<<include>>`):** Mũi tên nét đứt từ ca sử dụng cơ sở sang ca sử dụng bị bao hàm, thể hiện một bước con **bắt buộc** phải thực hiện (ví dụ: *Đặt sân* `<<include>>` *Kiểm tra sân trống*).
  - **Mở rộng (`<<extend>>`):** Mũi tên nét đứt từ ca sử dụng mở rộng trỏ về ca sử dụng cơ sở, thể hiện hành vi **tùy chọn** chỉ xảy ra khi thỏa điều kiện nhất định (ví dụ: *Áp dụng dịch vụ đi kèm* `<<extend>>` *Thanh toán hóa đơn*).
  - **Tổng quát hóa (Generalization):** Mũi tên tam giác rỗng thể hiện quan hệ kế thừa giữa các tác nhân (ví dụ: *Quản trị viên* kế thừa các quyền cơ bản của *Nhân viên*).

Đi kèm với biểu đồ trực quan, mỗi ca sử dụng quan trọng đều cần có **Bảng đặc tả ca sử dụng (Use Case Specification)** mô tả rõ: tên ca sử dụng, tác nhân chính, tiền điều kiện, hậu điều kiện, luồng sự kiện chính (Main Flow) và các luồng ngoại lệ/thay thế (Alternative/Exception Flows).

[H3] Biểu đồ hoạt động (Activity Diagram)

**Biểu đồ hoạt động** (Activity Diagram) là biểu đồ hành vi trong UML dùng để mô hình hóa **luồng công việc (Workflow)** và **trình tự các bước xử lý nghiệp vụ** từ điểm bắt đầu cho đến khi kết thúc một quy trình hoặc một ca sử dụng phức tạp. Biểu đồ hoạt động đặc biệt hữu ích khi cần làm rõ các điều kiện rẽ nhánh, các vòng lặp và những hoạt động có thể diễn ra song song giữa nhiều bộ phận khác nhau.

Các ký hiệu tiêu chuẩn trong biểu đồ hoạt động gồm: **nút bắt đầu** (hình tròn đen đặc), **nút kết thúc** (hình tròn đen có viền tròn ngoài), **hành động/hoạt động** (hình chữ nhật bo góc), **nút quyết định/rẽ nhánh – Decision** và **nút hợp nhất – Merge** (hình thoi kèm điều kiện bảo vệ `[condition]`), **thanh phân tách song song – Fork** và **thanh đồng bộ hóa – Join** (đoạn thẳng đen đậm), cùng với **làn bơi (Swimlane/Partition)** dùng để phân chia trách nhiệm thực hiện từng bước giữa các tác nhân (ví dụ chia thành 3 làn: *Khách hàng*, *Hệ thống*, *Nhân viên trực sân*).

Trong hệ thống quản lý đặt sân và giải đấu thể thao, biểu đồ hoạt động giúp minh họa cực kỳ rõ ràng các quy trình nhiều bước như: quy trình đặt sân và đặt cọc (kiểm tra sân trống → giữ chỗ tạm → thanh toán cọc → xác nhận phiếu đặt), quy trình đổi/hủy lịch theo mốc thời gian trước giờ đá, hay quy trình tổ chức giải đấu từ duyệt đội đến tự động cập nhật bảng xếp hạng.

[H3] Biểu đồ tuần tự (Sequence Diagram)

**Biểu đồ tuần tự** (Sequence Diagram) là một dạng biểu đồ tương tác trong UML, tập trung mô tả **sự trao đổi thông điệp giữa các đối tượng theo trình tự thời gian** (từ trên xuống dưới) để hoàn thành một kịch bản cụ thể trong ca sử dụng. Nếu biểu đồ hoạt động nhấn mạnh vào “việc gì làm trước, việc gì làm sau”, thì biểu đồ tuần tự nhấn mạnh vào “**đối tượng nào gọi phương thức của đối tượng nào và nhận lại kết quả gì**”.

Cấu trúc của một biểu đồ tuần tự gồm các thành phần chính:
- **Tác nhân và các đối tượng tham gia (Lifelines):** Đặt ở hàng trên cùng theo mô hình kiến trúc MVC/ECB gồm *Boundary* (lớp giao diện), *Control* (lớp điều khiển nghiệp vụ) và *Entity* (lớp dữ liệu/thực thể), với đường nét đứt thẳng đứng biểu diễn **đường đời (Lifeline)** của đối tượng theo trục thời gian.
- **Thanh kích hoạt (Activation Bar):** Hình chữ nhật hẹp nằm trên đường đời, cho biết khoảng thời gian đối tượng đang thực sự xử lý một tác vụ.
- **Thông điệp (Messages):** Mũi tên ngang biểu diễn lời gọi hàm đồng bộ (mũi tên nét liền đầu đặc), lời gọi bất đồng bộ (mũi tên nét liền đầu mở), thông điệp trả về (mũi tên nét đứt) và thông điệp tự gọi (Self-message).
- **Khung tương tác kết hợp (Combined Fragments):** Các khung chữ nhật như `alt` (rẽ nhánh điều kiện if/else), `opt` (tùy chọn), `loop` (vòng lặp) giúp mô tả chính xác cả luồng thành công lẫn các trường hợp lỗi (ví dụ khung `alt` kiểm tra `[Sân còn trống]` và `[Sân đã bị đặt]`).

Biểu đồ tuần tự giúp lập trình viên xác định chính xác các phương thức cần cài đặt trên từng lớp ở biểu đồ lớp (Class Diagram) và kiểm chứng xem kiến trúc lớp có đáp ứng trơn tru toàn bộ luồng nghiệp vụ hay không.

[H3] Biểu đồ lớp (Class Diagram)

**Biểu đồ lớp** (Class Diagram) là biểu đồ cấu trúc tĩnh quan trọng nhất trong UML, đóng vai trò như “bản thiết kế kiến trúc” trực tiếp cho mã nguồn lập trình hướng đối tượng và mô hình thực thể dữ liệu. Biểu đồ lớp mô tả các **lớp đối tượng** trong hệ thống, cấu trúc bên trong của từng lớp và các **mối quan hệ tĩnh** giữa chúng.

Mỗi lớp được biểu diễn bằng một hình chữ nhật chia làm **03 ngăn**: ngăn trên cùng ghi **Tên lớp** (danh từ viết hoa chữ cái đầu, ví dụ `PhieuDatSan`, `GiaiDau`, `TranDau`); ngăn giữa liệt kê các **Thuộc tính (Attributes)** kèm kiểu dữ liệu và phạm vi truy cập (`-` private, `#` protected, `+` public); ngăn dưới cùng liệt kê các **Phương thức (Operations/Methods)** thể hiện hành vi mà lớp đảm nhận (ví dụ `+tinhTienSan()`, `+kiemTraTrungLich()`, `+capNhatKetQua()`).

Giữa các lớp trong UML tồn tại năm mối quan hệ cốt lõi:

[TABLE_CAPTION] Các mối quan hệ cơ bản trong biểu đồ lớp (Class Diagram)
| STT | Mối quan hệ | Ký hiệu | Ý nghĩa và ví dụ trong đề tài |
|---|---|---|---|
| 1 | Kết hợp (Association) | Đường thẳng liền kèm bản số | Liên kết ngang hàng giữa hai lớp (ví dụ: `KhachHang` `1` — `0..*` `PhieuDatSan`). |
| 2 | Tập hợp (Aggregation) | Hình thoi rỗng ở lớp tổng thể | Quan hệ “chứa – là một phần của” dạng lỏng, phần tử con vẫn tồn tại độc lập (ví dụ: `DoiBong` chứa nhiều `ThanhVien`). |
| 3 | Hợp thành (Composition) | Hình thoi đặc ở lớp tổng thể | Quan hệ chứa chặt chẽ về vòng đời, lớp cha bị xóa thì lớp con bị xóa theo (ví dụ: `HoaDon` gồm các `ChiTietDichVu`). |
| 4 | Kế thừa (Generalization) | Mũi tên tam giác rỗng | Lớp con kế thừa thuộc tính và phương thức của lớp cha (ví dụ: `NhanVien` và `KhachHang` kế thừa từ `NguoiDung`). |
| 5 | Phụ thuộc (Dependency) | Mũi tên nét đứt | Một lớp tạm thời sử dụng lớp khác làm tham số hoặc giá trị trả về trong phương thức (ví dụ: `ThongKeController` phụ thuộc `HoaDon`). |

Sự kết hợp hài hòa giữa phương pháp **hướng cấu trúc** (mục 1.2) và phương pháp **hướng đối tượng** (mục 1.3) tạo nên góc nhìn toàn diện cả về luồng dữ liệu, cấu trúc cơ sở dữ liệu lẫn kiến trúc phần mềm, sẽ được vận dụng xuyên suốt trong Chương 2 để phân tích và thiết kế trọn vẹn Hệ thống quản lý đặt sân và giải đấu thể thao.
