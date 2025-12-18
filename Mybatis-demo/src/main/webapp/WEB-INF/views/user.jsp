<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户管理</title>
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
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
            padding: 30px 36px;
            max-width: 900px;
            width: 96%;
        }
        h1 {
            color: #667eea;
            text-align: center;
            margin-bottom: 20px;
        }
        .toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
        }
        .back-link {
            font-size: 14px;
            color: #4b5563;
            text-decoration: none;
        }
        .back-link:hover { text-decoration: underline; }
        .user-panel {
            margin-top: 10px;
            padding: 15px;
            border-radius: 8px;
            background: #f9fafb;
            border: 1px solid #e5e7eb;
        }
        .user-form {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 12px 16px;
            margin-bottom: 16px;
        }
        .form-group { display: flex; flex-direction: column; font-size: 14px; }
        .form-group label { margin-bottom: 4px; color: #374151; }
        .form-group input,
        .form-group select {
            padding: 6px 8px;
            border-radius: 4px;
            border: 1px solid #d1d5db;
            font-size: 14px;
        }
        .form-actions {
            margin-top: 10px;
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }
        .btn { padding: 8px 16px; border: none; border-radius: 4px; cursor: pointer; font-size: 14px; color: #fff; }
        .btn-primary { background: #667eea; }
        .btn-primary:hover { background: #5568d3; }
        .btn-secondary { background: #6b7280; }
        .btn-secondary:hover { background: #4b5563; }
        .btn-danger { background: #ef4444; }
        .btn-danger:hover { background: #dc2626; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; font-size: 14px; }
        th, td { padding: 8px; border: 1px solid #e5e7eb; text-align: left; }
        thead { background: #eef2ff; }
        tbody tr:nth-child(even) { background: #f9fafb; }
        .message { margin-top: 10px; font-size: 14px; }
        .message.success { color: #16a34a; }
        .message.error { color: #dc2626; }
    </style>
</head>
<body>
<div class="container">
    <div class="toolbar">
        <h1>用户管理</h1>
        <a class="back-link" href="${pageContext.request.contextPath}/">&lt; 返回首页</a>
    </div>

    <div class="user-panel">
        <form id="userForm" class="user-form" onsubmit="return false;">
            <input type="hidden" id="userId">

            <div class="form-group">
                <label for="username">用户名</label>
                <input type="text" id="username" placeholder="请输入用户名" required>
            </div>
            <div class="form-group">
                <label for="password">密码</label>
                <input type="password" id="password" placeholder="请输入密码" required>
            </div>
            <div class="form-group">
                <label for="gender">性别</label>
                <select id="gender">
                    <option value="">-- 请选择 --</option>
                    <option value="男">男</option>
                    <option value="女">女</option>
                </select>
            </div>
            <div class="form-group">
                <label for="addr">地址</label>
                <input type="text" id="addr" placeholder="如：北京">
            </div>
            <div class="form-group" id="permissionGroup">
                <label for="permission">权限</label>
                <select id="permission">
                    <option value="2">普通用户</option>
                    <option value="1">品牌管理员</option>
                    <option value="0">超级管理员</option>
                </select>
            </div>
            <div class="form-group" id="brandIdGroup">
                <label for="brandId">所属品牌ID</label>
                <input type="number" id="brandId" placeholder="请输入品牌ID">
            </div>
        </form>

        <div class="form-actions">
            <button class="btn btn-primary" id="saveUserBtn">保存（新增/更新）</button>
            <button class="btn btn-secondary" type="button" id="resetUserBtn">重置表单</button>
        </div>

        <div id="userMessage" class="message"></div>

        <table>
            <thead>
            <tr>
                <th>序号</th>
                <th>用户名</th>
                <th>性别</th>
                <th>地址</th>
                <th>权限</th>
                <th>操作</th>
            </tr>
            </thead>
            <tbody id="userTableBody">
            </tbody>
        </table>
    </div>
</div>

<script>
    (function () {
        var contextPath = '${pageContext.request.contextPath}';
        var currentUser = null;

        function showMessage(text, success) {
            var msg = document.getElementById('userMessage');
            msg.textContent = text || '';
            msg.className = 'message ' + (success ? 'success' : 'error');
        }

        function clearForm() {
            document.getElementById('userId').value = '';
            document.getElementById('username').value = '';
            document.getElementById('password').value = '';
            document.getElementById('gender').value = '';
            document.getElementById('addr').value = '';
            document.getElementById('permission').value = '2';
            document.getElementById('brandId').value = '';
        }

        function renderUsers(list) {
            var tbody = document.getElementById('userTableBody');
            tbody.innerHTML = '';
            if (!list || list.length === 0) {
                var tr = document.createElement('tr');
                var td = document.createElement('td');
                td.colSpan = 6;
                td.textContent = '暂无数据';
                td.style.textAlign = 'center';
                tr.appendChild(td);
                tbody.appendChild(tr);
                return;
            }
            list.forEach(function (u, index) {
                var tr = document.createElement('tr');

                function appendCell(text) {
                    var td = document.createElement('td');
                    td.textContent = text == null ? '' : text;
                    tr.appendChild(td);
                }

                // 显示序号而不是真实 ID
                appendCell(index + 1);
                appendCell(u.username);
                appendCell(u.gender);
                appendCell(u.addr);
                
                // 显示权限
                var permText = '';
                if (u.permission === 0) permText = '超级管理员';
                else if (u.permission === 1) permText = '品牌管理员';
                else if (u.permission === 2) permText = '普通用户';
                else permText = '未知';
                appendCell(permText);

                var tdOp = document.createElement('td');
                
                // 根据权限决定是否显示操作按钮
                var canOperate = false;
                if (currentUser && currentUser.permission === 0) {
                    canOperate = true; // 超管可以操作任何用户
                } else if (currentUser && currentUser.permission === 1) {
                    // 品牌管理员可以操作同品牌用户（这里简化为能看到就能操作）
                    canOperate = true;
                } else if (currentUser && currentUser.permission === 2) {
                    // 普通用户只能操作自己
                    canOperate = (currentUser.id === u.id);
                }

                if (canOperate) {
                    var editBtn = document.createElement('button');
                    editBtn.textContent = '编辑';
                    editBtn.className = 'btn btn-primary';
                    editBtn.style.padding = '4px 10px';
                    editBtn.onclick = function () {
                        document.getElementById('userId').value = u.id;
                        document.getElementById('username').value = u.username || '';
                        document.getElementById('password').value = ''; // 不显示旧密码
                        document.getElementById('gender').value = u.gender || '';
                        document.getElementById('addr').value = u.addr || '';
                        document.getElementById('permission').value = u.permission == null ? '2' : String(u.permission);
                    };

                    var delBtn = document.createElement('button');
                    delBtn.textContent = '删除';
                    delBtn.className = 'btn btn-danger';
                    delBtn.style.padding = '4px 10px';
                    delBtn.style.marginLeft = '6px';
                    delBtn.onclick = function () {
                        if (!confirm('确定删除该用户吗？')) {
                            return;
                        }
                        deleteUser(u.id);
                    };

                    tdOp.appendChild(editBtn);
                    tdOp.appendChild(delBtn);
                } else {
                    tdOp.textContent = '无权操作';
                }
                
                tr.appendChild(tdOp);
                tbody.appendChild(tr);
            });
        }

        function loadCurrentUser() {
            fetch(contextPath + '/user/current', { method: 'GET' })
                .then(function (res) { return res.json(); })
                .then(function (res) {
                    if (res.code === 200 && res.data) {
                        currentUser = res.data;
                        loadUsers();
                    } else {
                        showMessage('请先登录', false);
                        setTimeout(function () {
                            window.location.href = contextPath + '/login/page';
                        }, 1500);
                    }
                })
                .catch(function (e) {
                    showMessage('请求异常：' + e, false);
                });
        }

        function loadUsers() {
            fetch(contextPath + '/user/list', { method: 'GET' })
                .then(function (res) { return res.json(); })
                .then(function (res) {
                    if (res.code === 200) {
                        renderUsers(res.data);
                        showMessage('用户列表加载完成', true);
                    } else if (res.code === 401) {
                        showMessage('请先登录', false);
                        setTimeout(function () {
                            window.location.href = contextPath + '/login/page';
                        }, 1500);
                    } else {
                        showMessage('加载失败：' + res.message, false);
                    }
                })
                .catch(function (e) {
                    showMessage('请求异常：' + e, false);
                });
        }

        function saveUser() {
            var id = document.getElementById('userId').value;
            var payload = {
                id: id ? parseInt(id, 10) : null,
                username: document.getElementById('username').value,
                password: document.getElementById('password').value,
                gender: document.getElementById('gender').value,
                addr: document.getElementById('addr').value,
                permission: parseInt(document.getElementById('permission').value, 10),
                brandId: document.getElementById('brandId').value ? parseInt(document.getElementById('brandId').value, 10) : null
            };

            if (!payload.username) {
                showMessage('用户名不能为空', false);
                return;
            }
            if (!payload.password) {
                showMessage('密码不能为空', false);
                return;
            }

            var isUpdate = !!id;
            var url = contextPath + '/user';
            var method = isUpdate ? 'PUT' : 'POST';

            fetch(url, {
                method: method,
                headers: { 'Content-Type': 'application/json;charset=UTF-8' },
                body: JSON.stringify(payload)
            })
                .then(function (res) { return res.json(); })
                .then(function (res) {
                    if (res.code === 200) {
                        showMessage((isUpdate ? '更新' : '新增') + '成功', true);
                        clearForm();
                        loadUsers();
                    } else if (res.code === 401 || res.code === 403) {
                        showMessage((isUpdate ? '更新' : '新增') + '失败：' + res.message, false);
                    } else {
                        showMessage((isUpdate ? '更新' : '新增') + '失败：' + res.message, false);
                    }
                })
                .catch(function (e) {
                    showMessage('请求异常：' + e, false);
                });
        }

        function deleteUser(id) {
            fetch(contextPath + '/user/' + id, { method: 'DELETE' })
                .then(function (res) { return res.json(); })
                .then(function (res) {
                    if (res.code === 200) {
                        showMessage('删除成功', true);
                        loadUsers();
                    } else {
                        showMessage('删除失败：' + res.message, false);
                    }
                })
                .catch(function (e) {
                    showMessage('请求异常：' + e, false);
                });
        }

        document.getElementById('saveUserBtn').onclick = saveUser;
        document.getElementById('resetUserBtn').onclick = function () {
            clearForm();
            showMessage('', true);
        };

        loadCurrentUser();
    })();
</script>
</body>
</html>
