import 'package:flutter/material.dart';
import 'dart:convert'; // 用于JSON解析
import 'package:http/http.dart' as http; // 添加HTTP请求支持

void main() => runApp(const LoginApp());

class LoginApp extends StatelessWidget {
  const LoginApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '跨平台登录系统',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.9),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const LoginPage(),
      // 添加新路由
      routes: {
        '/profile': (context) => const ProfilePage(),
      },
    );
  }
}

// 用户信息数据模型
class UserProfile {
  final String userId;
  final String username;
  final String avatar;
  final String bio;
  final String joinDate;

  UserProfile({
    required this.userId,
    required this.username,
    required this.avatar,
    required this.bio,
    required this.joinDate,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: json['userId'],
      username: json['username'],
      avatar: json['avatar'],
      bio: json['bio'],
      joinDate: json['joinDate'],
    );
  }
}

// 新增个人主页
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfile? _user;
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      const apiUrl = 'http://127.0.0.1:4523/m1/6882602-6598140-default/m1/6882602-6598140-default/user/profile';
      final response = await http.get(Uri.parse(apiUrl));

      print("响应状态: ${response.statusCode}");
      print("原始响应: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        // 空值检查
        if (jsonData['data'] != null) {
          final data = jsonData['data'] as Map<String, dynamic>;
          setState(() {
            _user = UserProfile.fromJson(data);
            _isLoading = false;
          });
        } else {
          // 处理 data 字段缺失情况
          throw Exception('API 返回数据异常: data 字段缺失');
        }
      }
    } catch (e) {
      setState(() {
        _error = '加载失败: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('个人主页'),
        backgroundColor: Colors.blue.shade700,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
          ? Center(child: Text(_error, style: const TextStyle(color: Colors.red)))
          : Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 头像
            CircleAvatar(
              backgroundImage: NetworkImage(_user!.avatar),
              radius: 60,
              backgroundColor: Colors.grey.shade200,
            ),
            const SizedBox(height: 20),

            // 用户名
            Text(
              _user!.username,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            // 用户ID
            Text(
              'ID: ${_user!.userId}',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 20),

            // 个人简介
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _user!.bio,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 20),

            // 加入日期
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 8),
                Text(
                  '加入日期: ${_user!.joinDate}',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  String _loginError = '';

  // 更新后的登录方法：使用API进行用户验证
  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _loginError = '';
    });

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    // 检查输入是否为空
    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _isLoading = false;
        _loginError = '用户名和密码不能为空';
      });
      return;
    }

    // API请求配置
    const apiUrl = 'http://127.0.0.1:4523/m1/6905580-6621422-default/api/login';
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({
      'username': username,
      'password': password,
    });

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: body,
      );

      print('登录响应状态码: ${response.statusCode}');
      print('响应体: ${response.body}');

      // 响应始终为200，根据响应体中的code字段判断业务状态
      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        final int code = responseBody['code'];
        final String message = responseBody['message'] ?? '';

        if (code == 200) {
          // 登录成功跳转到个人主页
          Navigator.pushReplacementNamed(context, '/profile');
        } else if (code == 404) {
          // 用户不存在
          setState(() {
            _loginError = message.isNotEmpty ? message : '用户不存在';
          });
        } else if (code == 401) {
          // 密码错误
          setState(() {
            _loginError = message.isNotEmpty ? message : '密码错误';
          });
        } else {
          // 其他错误代码
          setState(() {
            _loginError = message.isNotEmpty ? message : '登录失败，错误码: $code';
          });
        }
      } else {
        // 处理非200状态码（理论上不会发生）
        setState(() {
          _loginError = '服务器异常，状态码: ${response.statusCode}';
        });
      }
    } catch (e) {
      print('登录请求异常: $e');
      setState(() {
        _loginError = '网络请求失败，请检查网络连接';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade700,
              Colors.blue.shade400,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 应用标题
                  const Text(
                    "系统登录",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "欢迎使用跨平台应用",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // 登录表单卡片
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          // 用户名输入
                          TextField(
                            controller: _usernameController,
                            decoration: const InputDecoration(
                              labelText: "用户名",
                              prefixIcon: Icon(Icons.person),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 20),

                          // 密码输入
                          TextField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            decoration: InputDecoration(
                              labelText: "密码",
                              prefixIcon: const Icon(Icons.lock),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                            ),
                          ),

                          // 错误提示
                          if (_loginError.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                _loginError,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          const SizedBox(height: 24),

                          // 登录按钮
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                                  : const Text(
                                "登 录",
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                          ),

                          // 额外选项
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: () {},
                                child: const Text("忘记密码?"),
                              ),
                              TextButton(
                                onPressed: () {},
                                child: const Text("注册账号"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 平台信息
                  const SizedBox(height: 30),
                  Text(
                    "运行平台: ${Theme.of(context).platform.toString().split('.').last}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}