import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import '../services/user_service.dart';
import '../models/user.dart';
import 'login_screen.dart';

class UserListScreen extends StatefulWidget {
  @override
  _UserListScreenState createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final UserService _userService = UserService();
  late Future<List<User>> _users;
  List<User> _allUsers = [];
  List<User> _filteredUsers = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshUsers();
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refreshUsers() {
    setState(() {
      _users = _userService.getUsers();
    });
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = _allUsers;
      } else {
        _filteredUsers = _allUsers.where((user) {
          return user.username.toLowerCase().contains(query) ||
                 user.email.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _deleteUser(String id) async {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text('Xác Nhận Xóa'),
        content: Text('Bạn có chắc muốn xóa người dùng này?'),
        actions: [
          CupertinoDialogAction(
            child: Text('Hủy'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: Text('Xóa'),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _userService.deleteUser(id);
                _refreshUsers();
                _showCupertinoAlert('Thành Công', 'Xóa người dùng thành công.');
              } catch (e) {
                _showCupertinoAlert('Lỗi', 'Không thể xóa người dùng: $e');
              }
            },
          ),
        ],
      ),
    );
  }

  void _showCupertinoAlert(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _logout() {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text('Đăng Xuất'),
        content: Text('Bạn có chắc muốn đăng xuất?'),
        actions: [
          CupertinoDialogAction(
            child: Text('Hủy'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: Text('Đăng Xuất'),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (context) => LoginScreen()),
                (Route<dynamic> route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  void _showUserDialog({User? user}) {
    final _usernameController = TextEditingController(text: user?.username);
    final _emailController = TextEditingController(text: user?.email);
    final _passwordController = TextEditingController();
    XFile? _selectedImage;
    String? _imageFileName;

    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Center(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFE8D5F2),
                      Color(0xFFD4B5E8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF6A4C93).withOpacity(0.3),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Color(0xFF9B7EBD),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  user == null ? CupertinoIcons.person_add : CupertinoIcons.pencil,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                user == null ? 'Thêm Người Dùng' : 'Cập Nhật Người Dùng',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6A4C93),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 24),

                          // Username Field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Color(0xFF9B7EBD).withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: CupertinoTextField(
                              controller: _usernameController,
                              placeholder: 'Tên đăng nhập',
                              prefix: Padding(
                                padding: const EdgeInsets.only(left: 16.0),
                                child: Icon(
                                  CupertinoIcons.person,
                                  color: Color(0xFF6A4C93),
                                  size: 20,
                                ),
                              ),
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.transparent),
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF6A4C93),
                              ),
                              placeholderStyle: TextStyle(
                                color: Color(0xFF6A4C93).withOpacity(0.5),
                              ),
                            ),
                          ),
                          SizedBox(height: 16),

                          // Email Field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Color(0xFF9B7EBD).withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: CupertinoTextField(
                              controller: _emailController,
                              placeholder: 'Email',
                              prefix: Padding(
                                padding: const EdgeInsets.only(left: 16.0),
                                child: Icon(
                                  CupertinoIcons.mail,
                                  color: Color(0xFF6A4C93),
                                  size: 20,
                                ),
                              ),
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.transparent),
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF6A4C93),
                              ),
                              placeholderStyle: TextStyle(
                                color: Color(0xFF6A4C93).withOpacity(0.5),
                              ),
                            ),
                          ),
                          SizedBox(height: 16),

                          // Password Field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Color(0xFF9B7EBD).withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: CupertinoTextField(
                              controller: _passwordController,
                              placeholder: 'Mật khẩu',
                              obscureText: true,
                              prefix: Padding(
                                padding: const EdgeInsets.only(left: 16.0),
                                child: Icon(
                                  CupertinoIcons.lock,
                                  color: Color(0xFF6A4C93),
                                  size: 20,
                                ),
                              ),
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.transparent),
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF6A4C93),
                              ),
                              placeholderStyle: TextStyle(
                                color: Color(0xFF6A4C93).withOpacity(0.5),
                              ),
                            ),
                          ),
                          SizedBox(height: 20),

                          // Image Selection Button
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF9B7EBD), Color(0xFF8B6BB0)],
                              ),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFF9B7EBD).withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: CupertinoButton(
                              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                              onPressed: () async {
                                final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                                if (pickedFile != null) {
                                  setState(() {
                                    _selectedImage = pickedFile;
                                    _imageFileName = p.basename(pickedFile.name);
                                  });
                                }
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    CupertinoIcons.photo,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Chọn Ảnh Đại Diện',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Image Preview
                          if (_selectedImage != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: Color(0xFF9B7EBD).withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        _selectedImage!.path,
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      _imageFileName ?? 'Không có file',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF6A4C93),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else if (user?.image != null && !Uri.parse(user!.image!).isAbsolute)
                            Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: Color(0xFF9B7EBD).withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        'http://10.0.2.2:5000/${user.image!.replaceAll('\\', '/')}',
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Ảnh Hiện Tại',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF6A4C93),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          SizedBox(height: 24),

                          // Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.6),
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(
                                      color: Color(0xFF9B7EBD).withOpacity(0.3),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: CupertinoButton(
                                    padding: EdgeInsets.symmetric(vertical: 14),
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      'Hủy',
                                      style: TextStyle(
                                        color: Color(0xFF6A4C93),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Color(0xFF8B6BB0), Color(0xFF6A4C93)],
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(0xFF6A4C93).withOpacity(0.4),
                                        blurRadius: 8,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: CupertinoButton(
                                    padding: EdgeInsets.symmetric(vertical: 14),
                                    onPressed: () async {
                                      if (_usernameController.text.isEmpty ||
                                          _emailController.text.isEmpty ||
                                          _passwordController.text.isEmpty) {
                                        _showCupertinoAlert('Thiếu Thông Tin', 'Vui lòng điền đầy đủ thông tin để thêm người dùng mới.');
                                        return;
                                      }

                                      final newUser = User(
                                        id: user?.id,
                                        username: _usernameController.text,
                                        email: _emailController.text,
                                        password: _passwordController.text,
                                      );

                                      try {
                                        if (user == null) {
                                          await _userService.createUser(newUser, _selectedImage);
                                        } else {
                                          await _userService.updateUser(user.id!, newUser, _selectedImage);
                                        }
                                        _refreshUsers();
                                        Navigator.pop(context);
                                        _showCupertinoAlert('Thành Công', 'Lưu người dùng thành công.');
                                      } catch (e) {
                                        _showCupertinoAlert('Lỗi', 'Không thể lưu người dùng: $e');
                                      }
                                    },
                                    child: Text(
                                      'Lưu',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8D5F2),  // Tím nhạt
              Color(0xFFD4B5E8),  // Tím pastel
              Color(0xFFB595D6),  // Tím đậm hơn
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom Navigation Bar
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: _logout,
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.arrow_left,
                            color: Colors.white,
                            size: 24,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Đăng Xuất',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Spacer(),
                    Text(
                      'Quản Lý Người Dùng',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _showUserDialog(),
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          CupertinoIcons.add,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Search Bar
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: CupertinoTextField(
                    controller: _searchController,
                    placeholder: 'Tìm kiếm người dùng...',
                    prefix: Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: Icon(
                        CupertinoIcons.search,
                        color: Color(0xFF6A4C93),
                        size: 20,
                      ),
                    ),
                    suffix: _searchController.text.isNotEmpty
                        ? CupertinoButton(
                            padding: EdgeInsets.only(right: 12),
                            minSize: 0,
                            child: Icon(
                              CupertinoIcons.clear_circled_solid,
                              color: Color(0xFF6A4C93).withOpacity(0.5),
                              size: 20,
                            ),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.transparent),
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF6A4C93),
                    ),
                    placeholderStyle: TextStyle(
                      color: Color(0xFF6A4C93).withOpacity(0.5),
                    ),
                  ),
                ),
              ),

              // User List
              Expanded(
                child: FutureBuilder<List<User>>(
                  future: _users,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CupertinoActivityIndicator(
                          radius: 20,
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.exclamationmark_triangle,
                              size: 60,
                              color: Colors.white.withOpacity(0.7),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Lỗi: ${snapshot.error}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.person_3,
                              size: 80,
                              color: Colors.white.withOpacity(0.5),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Chưa có người dùng',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Thêm người dùng đầu tiên để bắt đầu',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Update lists when data is loaded
                    if (_allUsers.isEmpty || _allUsers.length != snapshot.data!.length) {
                      _allUsers = snapshot.data!;
                      if (_searchController.text.isEmpty) {
                        _filteredUsers = _allUsers;
                      } else {
                        _filterUsers();
                      }
                    }

                    final usersToDisplay = _searchController.text.isNotEmpty
                        ? _filteredUsers
                        : _allUsers;

                    if (usersToDisplay.isEmpty && _searchController.text.isNotEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.search,
                              size: 60,
                              color: Colors.white.withOpacity(0.5),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Không tìm thấy kết quả',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Thử tìm kiếm với từ khóa khác',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: usersToDisplay.length,
                      itemBuilder: (context, index) {
                        final user = usersToDisplay[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16.0),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                // Avatar
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withOpacity(0.5),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child: user.image != null && !Uri.parse(user.image!).isAbsolute
                                        ? Image.network(
                                            'http://localhost:5000/${user.image!.replaceAll('\\', '/')}',
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Icon(
                                                CupertinoIcons.person_fill,
                                                size: 30,
                                                color: Color(0xFF6A4C93),
                                              );
                                            },
                                          )
                                        : Icon(
                                            CupertinoIcons.person_fill,
                                            size: 30,
                                            color: Color(0xFF6A4C93),
                                          ),
                                  ),
                                ),
                                SizedBox(width: 16),

                                // User Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.username,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF6A4C93),
                                          decoration: TextDecoration.none,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        user.email,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF8B6BB0),
                                          decoration: TextDecoration.none,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),

                                // Action Buttons
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Color(0xFF9B7EBD),
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0xFF9B7EBD).withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: CupertinoButton(
                                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        minSize: 0,
                                        child: Icon(
                                          CupertinoIcons.pencil,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        onPressed: () => _showUserDialog(user: user),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Color(0xFFFF5252),
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0xFFFF5252).withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: CupertinoButton(
                                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        minSize: 0,
                                        child: Icon(
                                          CupertinoIcons.trash,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        onPressed: () => _deleteUser(user.id!),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}