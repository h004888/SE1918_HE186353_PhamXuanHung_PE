1. YÊU CẦU CHUNG & KỸ THUẬT
   Mô hình kiến trúc: Áp dụng chuẩn mô hình MVVM.
   Quản lý trạng thái: Bắt buộc sử dụng Riverpod.
   Lưu trữ dữ liệu: Sử dụng SQLite.
   Hiển thị (Responsive):
   Hỗ trợ tốt trên cả Phone (hiển thị 1 cột dọc, 2 cột ngang).
   Tablet (hiển thị 2 cột dạng grid/list).
   Kỹ thuật khác:
   Dùng Flutter (Dart).
   Form + GlobalKey để validate.
   Image.network hoặc Image.asset cho hình ảnh.
   Code sạch (Clean Code), dễ đọc, biết tách và tái sử dụng widget.
2. CẤU TRÚC DỮ LIỆU & QUY TẮC KIỂM TRA (VALIDATE)

Tạo lớp User chứa các thuộc tính sau. Yêu cầu hiển thị thông báo lỗi rõ ràng dưới từng trường nhập liệu khi dữ liệu không hợp lệ.

Id (int): Khóa chính, tự động tăng.
FullName (String):
Không được để trống.
Tối thiểu 2 ký tự.
Email (String):
Bắt buộc nhập.
Phải đúng định dạng email (VD: abc@gmail.com).
Avatar (String):
Bắt buộc có.
Chọn từ ảnh trong template project cung cấp.
3. CHỨC NĂNG & GIAO DIỆN

Ứng dụng bao gồm 2 màn hình chính với các chức năng tương ứng.

A. Màn hình Danh sách (HomeScreen)
Phần nhập liệu (Phía trên)

Gồm các ô nhập:

Họ tên
Email
Avatar

và nút Add.

Khi thêm thành công, danh sách bên dưới phải được cập nhật ngay lập tức.

Phần hiển thị (Phía dưới)

Danh sách người dùng.

Giao diện Item

Gồm:

Avatar nhỏ
Họ tên
Email
2 nút hành động:
Edit (icon bút)
Delete (icon thùng rác)
Tương tác

Chạm vào phần nội dung của Item để chuyển sang màn hình Chi tiết.

Chức năng tương tác

Sửa (Edit):

Nhấn nút Edit trên Item thì hiển thị thông tin người dùng lên các widget phía trên.
Đổi nút Add User thành Update User.
Chỉnh sửa thông tin.
Nhấn Update User để lưu lại.
Danh sách phải tự động cập nhật.

Xóa (Delete):

Nhấn nút Delete.
Hiển thị hộp thoại xác nhận trước khi tiến hành xóa khỏi cơ sở dữ liệu và giao diện.

Xem chi tiết:

Khi người dùng nhấn vào Item thì chuyển giao diện sang User Detail.
Không yêu cầu chi tiết giao diện.