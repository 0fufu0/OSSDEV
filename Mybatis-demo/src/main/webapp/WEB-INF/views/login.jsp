<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户登录</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Microsoft YaHei', Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }
        .login-container {
            background: #fff;
            border-radius: 10px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
            padding: 40px;
            max-width: 400px;
            width: 90%;
        }
        h1 {
            color: #667eea;
            text-align: center;
            margin-bottom: 30px;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            margin-bottom: 6px;
            color: #374151;
            font-size: 14px;
        }
        .form-group input {
            width: 100%;
            padding: 10px;
            border: 1px solid #d1d5db;
            border-radius: 5px;
            font-size: 14px;
        }
        .btn {
            width: 100%;
            padding: 12px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 16px;
            color: #fff;
            background: #667eea;
            margin-top: 10px;
        }
        .btn:hover {
            background: #5568d3;
        }
        .message {
            margin-top: 15px;
            font-size: 14px;
            text-align: center;
        }
        .message.success { color: #16a34a; }
        .message.error { color: #dc2626; }
        .back-link {
            display: block;
            text-align: center;
            margin-top: 15px;
            font-size: 14px;
            color: #4b5563;
            text-decoration: none;
        }
        .back-link:hover { text-decoration: underline; }
    </style>
</head>
<body>
<div class="login-container">
    <h1>用户登录</h1>
    <form id="loginForm" onsubmit="return false;">
        <div class="form-group">
            <label for="username">用户名</label>
            <input type="text" id="username" placeholder="请输入用户名" required>
        </div>
        <div class="form-group">
            <label for="password">密码</label>
            <input type="password" id="password" placeholder="请输入密码" required>
        </div>
        <button type="button" class="btn" id="loginBtn">登录</button>
    </form>
    <div id="loginMessage" class="message"></div>
    <a href="${pageContext.request.contextPath}/" class="back-link">返回首页</a>
</div>

<script>
    (function () {
        var contextPath = '${pageContext.request.contextPath}';

        function showMessage(text, success) {
            var msg = document.getElementById('loginMessage');
            msg.textContent = text || '';
            msg.className = 'message ' + (success ? 'success' : 'error');
        }

        document.getElementById('loginBtn').onclick = function () {
            var username = document.getElementById('username').value.trim();
            var password = document.getElementById('password').value.trim();

            if (!username) {
                showMessage('请输入用户名', false);
                return;
            }
            if (!password) {
                showMessage('请输入密码', false);
                return;
            }

            var payload = { username: username, password: password };

            fetch(contextPath + '/user/login', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(payload)
            })
            .then(function (res) { return res.json(); })
            .then(function (res) {
                if (res.code === 200) {
                    showMessage('登录成功，正在跳转...', true);
                    setTimeout(function () {
                        // 跳转到首页
                        window.location.href = contextPath + '/';
                    }, 1000);
                } else {
                    showMessage('登录失败：' + res.message, false);
                }
            })
            .catch(function (e) {
                showMessage('请求异常：' + e, false);
            });
        };
    })();
</script>
</body>
</html>
