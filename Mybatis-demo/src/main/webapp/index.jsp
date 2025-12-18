<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SSM框架示例导航</title>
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
        .container {
            background: #fff;
            border-radius: 10px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
            padding: 40px;
            max-width: 800px;
            width: 92%;
        }
        h1 {
            color: #667eea;
            text-align: center;
            margin-bottom: 24px;
        }
        .info-section { margin-bottom: 24px; }
        .info-section h2 {
            color: #764ba2;
            margin-bottom: 10px;
            border-bottom: 2px solid #667eea;
            padding-bottom: 6px;
        }
        .info-list { list-style: none; padding-left: 0; font-size: 14px; }
        .info-list li { padding: 6px 0; }
        .label {
            font-weight: bold;
            color: #667eea;
            display: inline-block;
            width: 150px;
        }
        .btn-group {
            display: flex;
            gap: 15px;
            margin-top: 10px;
            flex-wrap: wrap;
        }
        .btn {
            flex: 1;
            padding: 12px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 16px;
            transition: all 0.3s;
            text-decoration: none;
            text-align: center;
            color: white;
            min-width: 160px;
        }
        .btn-primary { background: #667eea; }
        .btn-primary:hover { background: #5568d3; }
        .btn-success { background: #4caf50; }
        .btn-success:hover { background: #45a049; }
        .code-block {
            background: #f5f5f5;
            padding: 12px;
            border-radius: 5px;
            font-family: 'Consolas', 'Monaco', monospace;
            font-size: 13px;
            overflow-x: auto;
            margin-top: 6px;
        }
    </style>
</head>
<body>
<div class="container">
    <h1>SSM 框架实现</h1>

    <div class="info-section">
        <h2>框架信息</h2>
        <ul class="info-list">
            <li><span class="label">Spring版本:</span> 5.3.x</li>
            <li><span class="label">Spring MVC:</span> 注解驱动</li>
            <li><span class="label">MyBatis版本:</span> 3.5.x</li>
            <li><span class="label">数据库:</span> MySQL 8.0</li>
            <li><span class="label">连接池:</span> Druid</li>
            <li><span class="label">日志框架:</span> Logback</li>
        </ul>
    </div>

    <div class="info-section">
        <h2>API 接口</h2>
        <div class="code-block">
            # 用户相关接口
            GET /user/list - 查询所有用户
            GET /user/{id} - 根据ID查询用户
            POST /user/login - 用户登录
            POST /user - 添加用户
            PUT /user - 更新用户
            DELETE /user/{id} - 删除用户
    
            # 品牌相关接口
            GET /brand/list - 查询所有品牌
            GET /brand/{id} - 根据ID查询品牌
            GET /brand/search - 多条件查询品牌
            POST /brand - 添加品牌
            PUT /brand - 更新品牌
            DELETE /brand/{id} - 删除品牌
            DELETE /brand/batch - 批量删除品牌
        </div>
    </div>

    <div class="info-section">
        <h2>前端演示入口</h2>
        <div id="userInfo" style="margin-bottom:12px; font-size:14px; color:#4b5563;"></div>
        <div class="btn-group">
            <a href="${pageContext.request.contextPath}/login/page" class="btn btn-primary" id="loginLink">用户登录</a>
            <a href="${pageContext.request.contextPath}/brand/page" class="btn btn-primary">进入品牌管理</a>
            <a href="${pageContext.request.contextPath}/user/page" class="btn btn-success">进入用户管理</a>
            <button class="btn btn-secondary" id="logoutBtn" style="display:none;">退出登录</button>
        </div>
    </div>
</div>

<script>
    (function () {
        var contextPath = '${pageContext.request.contextPath}';
        var userInfo = document.getElementById('userInfo');
        var loginLink = document.getElementById('loginLink');
        var logoutBtn = document.getElementById('logoutBtn');

        // 获取当前登录用户
        fetch(contextPath + '/user/current', { method: 'GET' })
            .then(function (res) { return res.json(); })
            .then(function (res) {
                if (res.code === 200 && res.data) {
                    var user = res.data;
                    var permissionText = '';
                    if (user.permission === 0) permissionText = '超级管理员';
                    else if (user.permission === 1) permissionText = '品牌管理员';
                    else if (user.permission === 2) permissionText = '普通用户';
                    else permissionText = '未知权限';

                    userInfo.textContent = '当前登录：' + user.username + ' (' + permissionText + ')';
                    loginLink.style.display = 'none';
                    logoutBtn.style.display = 'inline-block';
                } else {
                    userInfo.textContent = '未登录，请先登录';
                    loginLink.style.display = 'inline-block';
                    logoutBtn.style.display = 'none';
                }
            })
            .catch(function (e) {
                userInfo.textContent = '未登录';
            });

        logoutBtn.onclick = function () {
            fetch(contextPath + '/user/logout', { method: 'POST' })
                .then(function (res) { return res.json(); })
                .then(function (res) {
                    if (res.code === 200) {
                        alert('已退出登录');
                        window.location.reload();
                    }
                })
                .catch(function (e) {
                    alert('退出失败：' + e);
                });
        };
    })();
</script>
</body>
</html>
