# User Manager PE (Flutter) — Kế hoạch triển khai

**Mục tiêu:** Hoàn thiện ứng dụng Flutter User Manager đáp ứng đầy đủ đặc tả trong `spec.md`, với kiến trúc MVVM + Riverpod + SQLite, responsive Phone/Tablet, form validation, và CRUD đầy đủ.

**Cách tiếp cận:** Implement theo flow dependency — hoàn thành lớp dữ liệu trước (Model → SQLite Repository → InMemory Repository), sau đó ViewModel, cuối cùng là UI. Mỗi tầng được kiểm chứng độc lập trước khi chuyển sang tầng tiếp theo. Giữ nguyên cấu trúc thư mục hiện tại, chỉ bổ sung file `sqlite_user_repository.dart` và thêm dependency `sqflite` + `path_provider`.

**Đã tra cứu codebase (qua Bash/Read):**
- `pubspec.yaml`: dependencies gồm `flutter_riverpod: ^2.5.1`. **Chưa có sqflite**.
- `pubspec.lock`: xác nhận không có sqflite.
- `lib/` structure: models/, repositories/, screens/, viewmodels/, widgets/, main.dart.
- `models/user.dart`: class `UserModel` với 4 field (id, fullName, email, avatar), `copyWith()` chưa implement (chỉ `return this`).
- `repositories/user_repository.dart`: abstract class `UserRepository` với 4 method (getUsers, addUser, updateUser, deleteUser).
- `repositories/in_memory_user_repository.dart`: class `InMemoryUserRepository implements UserRepository`, 4 method đều là TODO body.
- `viewmodels/user_view_model.dart`: class `UserViewModel extends StateNotifier<UserState>`, class `UserState`, 4 method đều TODO, có `userRepositoryProvider` và `userViewModelProvider`.
- `screens/user_list_screen.dart`: `ConsumerStatefulWidget` với form (3 TextFormField + button), list (GridView), tất cả method hành động đều TODO.
- `screens/user_detail_screen.dart`: `StatelessWidget`, nhận `UserModel`, hiển thị avatar + ID + fullname + email. **Đã hoàn chỉnh**.
- `widgets/avatar_image.dart`: `AvatarImage` widget với CircleAvatar + fallback. **Đã hoàn chỉnh**.
- `assets/`: chỉ có `assets/default_avatar.jpg`.
- `main.dart`: ProviderScope + MaterialApp. **Đã hoàn chỉnh**.
- Flutter 3.41.9 / Dart 3.11.5.

## Ràng buộc chung (Global Constraints)

1. **Không thay đổi cấu trúc thư mục hiện tại** — chỉ thêm file mới `repositories/sqlite_user_repository.dart`.
2. **Giữ nguyên các key widget** đã đánh trong code (Key('input_fullname'), Key('input_email'), Key('input_avatar'), Key('btn_add_user'), Key('btn_cancel_edit'), Key('user_list'), Key('user_item_*'), Key('detail_avatar'), Key('detail_id'), Key('detail_fullname'), Key('detail_email')) vì testcase phụ thuộc vào chúng.
3. **Giữ nguyên tên class, tên method, chữ ký function** đã có — chỉ implement body TODO, không đổi tên.
4. **sqflite** cần được thêm vào `pubspec.yaml` dependencies. `path_provider` cũng cần cho database path.
5. **assets/default_avatar.jpg** là ảnh duy nhất — avatar string trong model lưu tên ảnh để dùng với `Image.asset`.
6. **Riverpod**: ViewModel đã dùng `StateNotifier<UserState>` + `StateNotifierProvider` — giữ nguyên pattern này.
7. **Responsive**: Dùng `LayoutBuilder` + `MediaQuery` như đã có trong `user_list_screen.dart`.
8. **Test**: Có file `test/widget_test.dart` là code mẫu mặc định (counter app) — không liên quan, giữ nguyên.

---

### Task 1: Thêm dependency sqflite và path_provider

**Đối tượng liên quan (đã xác nhận qua Read file):**
- Chỉnh sửa: `pubspec.yaml` (dòng 10-13)

**Ảnh hưởng liên quan:**
- Không có — chỉ thêm dependency, không ảnh hưởng code hiện tại.
- Sau khi thêm, chạy `flutter pub get` để cập nhật pubspec.lock.

**Giao diện/Kết nối với các task khác:**
- Cung cấp đầu ra cho: Task 4 (SQLiteUserRepository cần sqflite)

- [ ] **Bước 1: Thêm sqflite và path_provider vào pubspec.yaml**
  Vị trí: sau dòng `flutter_riverpod: ^2.5.1`
  Thêm:
  ```yaml
  sqflite: ^2.4.2
  path_provider: ^2.1.5
  path: ^1.9.0
  ```

- [ ] **Bước 2: Chạy `flutter pub get`**
  ```bash
  cd <project_root> && flutter pub get
  ```

- [ ] **Bước 3: Xác nhận hoàn tất**
  Kiểm tra: `pubspec.lock` có chứa mục sqflite, path_provider, path.

---

### Task 2: Sửa UserModel.copyWith()

**Đối tượng liên quan (đã xác nhận qua Read):**
- Chỉnh sửa: `lib/models/user.dart` — class `UserModel`, method `copyWith()` (dòng 14-22)

**Ảnh hưởng liên quan (từ trace_path):**
- Được gọi bởi: chưa được gọi ở đâu (hiện tại chưa implement), nhưng sẽ được ViewModel gọi khi update user.
- Gọi tới: không gọi gì khác.

**Giao diện/Kết nối với các task khác:**
- Cung cấp đầu ra cho: Task 5 (UserViewModel.updateUser cần copyWith)

- [ ] **Bước 1: Implement copyWith()**
  ```dart
  UserModel copyWith({
    int? id,
    String? fullName,
    String? email,
    String? avatar,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
    );
  }
  ```

- [ ] **Bước 2: Xác nhận hoàn tất**
  Cách kiểm tra: `copyWith(id: 5)` trả về UserModel mới với id=5, các field khác giữ nguyên.
  Biên dịch không lỗi: `dart analyze lib/models/user.dart` không báo lỗi.

---

### Task 3: Implement InMemoryUserRepository

**Đối tượng liên quan (đã xác nhận qua Read):**
- Chỉnh sửa: `lib/repositories/in_memory_user_repository.dart` — class `InMemoryUserRepository`, 4 method (dòng 9-28)

**Ảnh hưởng liên quan:**
- Được gọi bởi: `viewmodels/user_view_model.dart` — `userRepositoryProvider` tạo instance `InMemoryUserRepository`.
- Gọi tới: không gọi gì khác ngoài thao tác trên `_users`.

**Giao diện/Kết nối với các task khác:**
- Cung cấp đầu ra cho: Task 5 (UserViewModel gọi repository này)

- [ ] **Bước 1: Cập nhật _users thành list có dữ liệu mẫu**
  ```dart
  final List<UserModel> _users = <UserModel>[
    UserModel(id: 1, fullName: 'Nguyễn Văn An', email: 'an.nguyen@gmail.com', avatar: 'assets/default_avatar.jpg'),
    UserModel(id: 2, fullName: 'Trần Thị Bình', email: 'binh@gmail.com', avatar: 'assets/default_avatar.jpg'),
    UserModel(id: 3, fullName: 'Lê Minh Cường', email: 'cuong.le@gmail.com', avatar: 'assets/default_avatar.jpg'),
  ];
  ```

- [ ] **Bước 2: Implement getUsers()**
  ```dart
  Future<List<UserModel>> getUsers() async {
    return List<UserModel>.from(_users);
  }
  ```

- [ ] **Bước 3: Implement addUser()**
  ```dart
  Future<void> addUser(UserModel user) async {
    _users.add(user);
  }
  ```

- [ ] **Bước 4: Implement updateUser()**
  ```dart
  Future<void> updateUser(UserModel user) async {
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _users[index] = user;
    }
  }
  ```

- [ ] **Bước 5: Implement deleteUser()**
  ```dart
  Future<void> deleteUser(int id) async {
    _users.removeWhere((u) => u.id == id);
  }
  ```

- [ ] **Bước 6: Xác nhận hoàn tất**
  Cách kiểm tra: `dart analyze lib/repositories/in_memory_user_repository.dart` không báo lỗi.
  Code biên dịch được.

---

### Task 4: Tạo SQLiteUserRepository

**Đối tượng liên quan:**
- Tạo mới: `lib/repositories/sqlite_user_repository.dart`
- Tham chiếu: `lib/repositories/user_repository.dart` (interface cần implement)
- Tham chiếu: `lib/viewmodels/user_view_model.dart` (sẽ update provider để dùng SQLite)

**Ảnh hưởng liên quan:**
- Sau khi tạo, cần cập nhật `userRepositoryProvider` trong `user_view_model.dart` để trả về `SQLiteUserRepository` thay vì `InMemoryUserRepository` (hoặc cho phép chọn).
- Gọi tới: `sqflite` package (đã thêm ở Task 1).

**Giao diện/Kết nối với các task khác:**
- Nhận đầu vào từ: Task 1 (sqflite dependency)
- Cung cấp đầu ra cho: Task 5 (UserViewModel dùng repository này)

- [ ] **Bước 1: Tạo file `lib/repositories/sqlite_user_repository.dart`**
  Nội dung:
  - Class `SQLiteUserRepository implements UserRepository`
  - Field:
    - `static Database? _database`
    - `Future<Database> get database async { ... }` — lazy singleton pattern
  - Method `_initDatabase()`:
    - Lấy `getDatabasesPath()` từ sqflite
    - `join(path, 'user_manager.db')`
    - `openDatabase` với `onCreate` tạo table:
      ```sql
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fullName TEXT NOT NULL,
        email TEXT NOT NULL,
        avatar TEXT NOT NULL
      )
      ```
    - `version: 1`
  - Implement 4 method CRUD:
    - `getUsers()`: `db.query('users', orderBy: 'id ASC')` → map từng row thành `UserModel` (chú ý: trường id có thể trả về kiểu int từ SQLite)
    - `addUser(UserModel user)`: `db.insert('users', user.toMap())` — cần thêm method `toMap()` vào UserModel (sửa ở Task 2 hoặc thêm ở đây)
    - `updateUser(UserModel user)`: `db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id])`
    - `deleteUser(int id)`: `db.delete('users', where: 'id = ?', whereArgs: [id])`

- [ ] **Bước 2: Thêm method toMap() vào UserModel (nếu chưa có) — chỉnh sửa `lib/models/user.dart`**
  ```dart
  Map<String, dynamic> toMap() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'avatar': avatar,
  };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    id: map['id'] as int,
    fullName: map['fullName'] as String,
    email: map['email'] as String,
    avatar: map['avatar'] as String,
  );
  ```

- [ ] **Bước 3: Xác nhận hoàn tất**
  Cách kiểm tra: `dart analyze lib/repositories/sqlite_user_repository.dart` không báo lỗi.
  `dart analyze lib/models/user.dart` không báo lỗi.

---

### Task 5: Implement UserViewModel

**Đối tượng liên quan (đã xác nhận qua Read):**
- Chỉnh sửa: `lib/viewmodels/user_view_model.dart`
  - Class `UserState` (dòng 7-16), method `copyWith()` (dòng 16-22)
  - Class `UserViewModel` (dòng 25-56)
  - Provider `userRepositoryProvider` (dòng 58-60)
  - Provider `userViewModelProvider` (dòng 62-65)

**Ảnh hưởng liên quan:**
- Được gọi bởi: `screens/user_list_screen.dart` — `ref.watch(userViewModelProvider)` và `ref.read(userViewModelProvider.notifier)`
- Gọi tới: `UserRepository` (abstract) — cụ thể là `InMemoryUserRepository` hoặc `SQLiteUserRepository`

**Giao diện/Kết nối với các task khác:**
- Nhận đầu vào từ: Task 2 (UserModel.copyWith), Task 3 (InMemoryUserRepository implement), Task 4 (SQLiteUserRepository)
- Cung cấp đầu ra cho: Task 6 (UserListScreen gọi ViewModel)

- [ ] **Bước 1: Implement UserState.copyWith()**
  ```dart
  UserState copyWith({
    List<UserModel>? items,
    bool? isLoading,
  }) {
    return UserState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }
  ```

- [ ] **Bước 2: Implement UserViewModel.loadUsers()**
  ```dart
  Future<void> loadUsers() async {
    final users = await repository.getUsers();
    state = UserState(items: users, isLoading: false);
  }
  ```

- [ ] **Bước 3: Implement UserViewModel.addUser()**
  ```dart
  Future<void> addUser({
    required String fullName,
    required String email,
    required String avatar,
  }) async {
    final currentItems = state.items;
    final newId = currentItems.isEmpty ? 1 : currentItems.map((u) => u.id).reduce((a, b) => a > b ? a : b) + 1;
    final newUser = UserModel(id: newId, fullName: fullName, email: email, avatar: avatar);
    await repository.addUser(newUser);
    final updatedUsers = await repository.getUsers();
    state = UserState(items: updatedUsers, isLoading: false);
  }
  ```

- [ ] **Bước 4: Implement UserViewModel.updateUser()**
  ```dart
  Future<void> updateUser(UserModel user) async {
    await repository.updateUser(user);
    final updatedUsers = await repository.getUsers();
    state = UserState(items: updatedUsers, isLoading: false);
  }
  ```

- [ ] **Bước 5: Implement UserViewModel.deleteUser()**
  ```dart
  Future<void> deleteUser(int id) async {
    await repository.deleteUser(id);
    final updatedUsers = await repository.getUsers();
    state = UserState(items: updatedUsers, isLoading: false);
  }
  ```

- [ ] **Bước 6: Cập nhật userRepositoryProvider để dùng SQLiteUserRepository (thay vì InMemory)**
  ```dart
  import '../repositories/sqlite_user_repository.dart';

  final userRepositoryProvider = Provider<UserRepository>((ref) {
    return SQLiteUserRepository();
  });
  ```

- [ ] **Bước 7: Xác nhận hoàn tất**
  Cách kiểm tra: `dart analyze lib/viewmodels/user_view_model.dart` không báo lỗi.
  Kiểm tra: các method add/update/delete cập nhật state đúng cách.

---

### Task 6: Implement UserListScreen — Validation

**Đối tượng liên quan (đã xác nhận qua Read):**
- Chỉnh sửa: `lib/screens/user_list_screen.dart`
  - `_validateFullName()` (dòng 204-209)
  - `_validateEmail()` (dòng 211-216)
  - `_validateAvatar()` (dòng 218-222)

**Ảnh hưởng liên quan:**
- Được gọi bởi: Form widget (Flutter tự động gọi khi `formKey.currentState!.validate()`)
- Gọi tới: không gọi gì ngoài kiểm tra giá trị đầu vào.

**Giao diện/Kết nối với các task khác:**
- Cung cấp đầu ra cho: Task 7 (_handleSubmit sử dụng validate)

- [ ] **Bước 1: Implement _validateFullName()**
  ```dart
  String? _validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Họ và tên không được để trống';
    }
    if (value.trim().length < 2) {
      return 'Họ và tên tối thiểu 2 ký tự';
    }
    return null;
  }
  ```

- [ ] **Bước 2: Implement _validateEmail()**
  ```dart
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email không được để trống';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Email không đúng định dạng';
    }
    return null;
  }
  ```

- [ ] **Bước 3: Implement _validateAvatar()**
  ```dart
  String? _validateAvatar(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng chọn ảnh đại diện';
    }
    return null;
  }
  ```

- [ ] **Bước 4: Xác nhận hoàn tất**
  Cách kiểm tra: `dart analyze lib/screens/user_list_screen.dart` không báo lỗi.
  Kiểm tra: form hiển thị lỗi đúng message khi nhập không hợp lệ.

---

### Task 7: Implement UserListScreen — _handleSubmit và _startEdit

**Đối tượng liên quan (đã xác nhận qua Read):**
- Chỉnh sửa: `lib/screens/user_list_screen.dart`
  - `_handleSubmit()` (dòng 225-234)
  - `_startEdit()` (dòng 237-239)
  - `_cancelEdit()` (dòng 241-244)

**Ảnh hưởng liên quan:**
- Được gọi bởi: ElevatedButton `onPressed` và IconButton edit `onPressed`
- Gọi tới: `ref.read(userViewModelProvider.notifier).addUser()` / `.updateUser()`

**Giao diện/Kết nối với các task khác:**
- Nhận đầu vào từ: Task 5 (UserViewModel), Task 6 (validation)
- Cung cấp đầu ra cho: Task 8 (_confirmDelete là button khác nhưng cùng pattern)

- [ ] **Bước 1: Implement _startEdit()**
  ```dart
  void _startEdit(UserModel user) {
    _editingUser = user;
    _fullNameController.text = user.fullName;
    _emailController.text = user.email;
    _avatarController.text = user.avatar;
  }
  ```

- [ ] **Bước 2: Implement _cancelEdit()**
  ```dart
  void _cancelEdit() {
    _editingUser = null;
    _fullNameController.clear();
    _emailController.clear();
    _avatarController.clear();
    _formKey.currentState?.reset();
  }
  ```

- [ ] **Bước 3: Implement _handleSubmit()**
  ```dart
  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      if (_editingUser != null) {
        _fullNameController.clear();
        _avatarController.clear();
        setState(() {});  // clear prefill text khi edit mà validate fail
      }
      return;
    }

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final avatar = _avatarController.text.trim();

    if (_editingUser == null) {
      await ref.read(userViewModelProvider.notifier).addUser(
        fullName: fullName,
        email: email,
        avatar: avatar,
      );
    } else {
      final updatedUser = _editingUser!.copyWith(
        fullName: fullName,
        email: email,
        avatar: avatar,
      );
      await ref.read(userViewModelProvider.notifier).updateUser(updatedUser);
    }

    _editingUser = null;
    _fullNameController.clear();
    _emailController.clear();
    _avatarController.clear();
    _formKey.currentState?.reset();
  }
  ```

- [ ] **Bước 4: Xác nhận hoàn tất**
  Cách kiểm tra: `dart analyze lib/screens/user_list_screen.dart` không báo lỗi.
  Kiểm tra: form reset đúng sau khi submit thành công, nút đổi text khi edit.

---

### Task 8: Implement UserListScreen — _confirmDelete dialog

**Đối tượng liên quan (đã xác nhận qua Read):**
- Chỉnh sửa: `lib/screens/user_list_screen.dart`
  - `_confirmDelete()` (dòng 246-251)

**Ảnh hưởng liên quan:**
- Được gọi bởi: IconButton delete `onPressed`
- Gọi tới: `ref.read(userViewModelProvider.notifier).deleteUser(user.id)` sau khi xác nhận.

- [ ] **Bước 1: Implement _confirmDelete()**
  ```dart
  Future<void> _confirmDelete(UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('delete_confirm_dialog'),
        title: const Text('Xác nhận xoá'),
        content: Text('Bạn có chắc muốn xoá "${user.fullName}"?'),
        actions: <Widget>[
          TextButton(
            key: const Key('btn_cancel_delete'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Huỷ'),
          ),
          TextButton(
            key: const Key('btn_confirm_delete'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Xoá'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(userViewModelProvider.notifier).deleteUser(user.id);
    }
  }
  ```

- [ ] **Bước 2: Xác nhận hoàn tất**
  Cách kiểm tra: `dart analyze lib/screens/user_list_screen.dart` không báo lỗi.
  Kiểm tra: dialog hiển thị đúng key, Huỷ không xoá, Xoá thì xoá user.

---

### Task 9: Kiểm tra Responsive Layout (nếu chưa đúng)

**Đối tượng liên quan (đã xác nhận qua Read):**
- Xem xét: `lib/screens/user_list_screen.dart` — `build()` method dùng `LayoutBuilder`
  - `_buildUserList()` dùng `GridView` với `crossAxisCount: isLandscape ? 2 : 1`

**Ảnh hưởng liên quan:**
- Không có — chỉ cần xác nhận responsive đã hoạt động đúng spec.

**Giao diện/Kết nối với các task khác:**
- Nhận đầu vào từ: không phụ thuộc task nào.

- [ ] **Bước 1: Kiểm tra code hiện tại**
  Hiện tại: `build()` luôn dùng `Column` với `_buildForm()` ở trên và `Expanded(_buildUserList())` ở dưới.
  GridView có `crossAxisCount: isLandscape ? 2 : 1`.
  Điều này đáp ứng: Phone dọc (1 cột list), Phone ngang (2 cột list).
  
  CHÚ Ý: Spec yêu cầu "Phone landscape hiển thị 2 cột" và "Tablet hiển thị 2 cột".
  Layout hiện tại chưa có logic riêng cho Tablet (ví dụ form bên trái, list bên phải khi landscape).
  
  **Cần cập nhật:** Khi landscape (`isLandscape == true`), đổi layout thành `Row`:
  - Trái: form
  - Phải: user list với 2 cột

- [ ] **Bước 2: Cập nhật build() để responsive đúng spec**
  ```dart
  if (isLandscape) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 360,
            child: _buildForm(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildUserList(users: state.items, isLandscape: true),
          ),
        ],
      ),
    );
  }
  // Portrait: column giống cũ
  return Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      children: <Widget>[
        _buildForm(),
        const SizedBox(height: 12),
        Expanded(
          child: _buildUserList(users: state.items, isLandscape: false),
        ),
      ],
    ),
  );
  ```

- [ ] **Bước 3: Xác nhận hoàn tất**
  Cách kiểm tra: `dart analyze lib/screens/user_list_screen.dart` không báo lỗi.
  Chạy thử trên nhiều kích thước màn hình để xác nhận responsive.

---

### Task 10: Kiểm tra tổng thể và chạy thử

- [ ] **Bước 1: Chạy `dart analyze` toàn bộ project**
  ```bash
  cd <project_root> && dart analyze
  ```
  Kết quả mong đợi: **0 errors, 0 warnings** (có thể có info-level suggestions).

- [ ] **Bước 2: Chạy thử ứng dụng**
  ```bash
  flutter run
  ```
  Kiểm tra:
  - Form validate đúng (để trống, email sai format, avatar rỗng)
  - Thêm user thành công → danh sách cập nhật
  - Edit user → form fill → button đổi text → update → list update
  - Xoá user → dialog confirm → xoá thành công
  - Tap item → mở detail → thông tin đúng
  - Responsive: xoay màn hình, thay đổi kích thước

- [ ] **Bước 3: Xác nhận hoàn tất**
  Kết quả mong đợi: Ứng dụng chạy ổn định, đầy đủ CRUD, validation, responsive.
