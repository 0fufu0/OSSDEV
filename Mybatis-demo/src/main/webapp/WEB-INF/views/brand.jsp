<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>品牌管理</title>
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
            max-width: 1000px;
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
        .brand-panel {
            margin-top: 10px;
            padding: 15px;
            border-radius: 8px;
            background: #f9fafb;
            border: 1px solid #e5e7eb;
        }
        .brand-form {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 12px 16px;
            margin-bottom: 16px;
        }
        .form-group { display: flex; flex-direction: column; font-size: 14px; }
        .form-group label { margin-bottom: 4px; color: #374151; }
        .form-group input,
        .form-group select,
        .form-group textarea {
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
        .btn {
            padding: 8px 16px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            color: #fff;
        }
        .btn-primary { background: #667eea; }
        .btn-primary:hover { background: #5568d3; }
        .btn-danger { background: #ef4444; }
        .btn-danger:hover { background: #dc2626; }
        .btn-secondary { background: #6b7280; }
        .btn-secondary:hover { background: #4b5563; }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
            font-size: 14px;
        }
        th, td {
            padding: 8px;
            border: 1px solid #e5e7eb;
            text-align: left;
        }
        thead { background: #eef2ff; }
        tbody tr:nth-child(even) { background: #f9fafb; }
        .status-badge {
            padding: 2px 6px;
            border-radius: 999px;
            font-size: 12px;
        }
        .status-1 { background: #dcfce7; color: #166534; }
        .status-0 { background: #fee2e2; color: #991b1b; }
        .message { margin-top: 10px; font-size: 14px; }
        .message.success { color: #16a34a; }
        .message.error { color: #dc2626; }
    </style>
</head>
<body>
<div class="container">
    <div class="toolbar">
        <h1>品牌管理</h1>
        <a class="back-link" href="${pageContext.request.contextPath}/">&lt; 返回首页</a>
    </div>

    <div class="brand-panel">
        <form id="brandForm" class="brand-form" onsubmit="return false;">
            <input type="hidden" id="brandId">

            <div class="form-group">
                <label for="brandName">品牌名称</label>
                <input type="text" id="brandName" placeholder="如：华为" required>
            </div>
            <div class="form-group">
                <label for="companyName">企业名称</label>
                <input type="text" id="companyName" placeholder="如：华为技术有限公司">
            </div>
            <div class="form-group">
                <label for="ordered">排序值</label>
                <input type="number" id="ordered" placeholder="越小越靠前">
            </div>
            <div class="form-group">
                <label for="status">状态</label>
                <select id="status">
                    <option value="1">启用</option>
                    <option value="0">禁用</option>
                </select>
            </div>
            <div class="form-group" style="grid-column: 1 / -1;">
                <label for="description">描述</label>
                <textarea id="description" rows="2" placeholder="品牌描述"></textarea>
            </div>
        </form>

        <div class="form-actions">
            <button class="btn btn-primary" id="saveBrandBtn">保存（新增/更新）</button>
            <button class="btn btn-secondary" type="button" id="resetBrandBtn">重置表单</button>
            <button class="btn btn-danger" type="button" id="deleteSelectedBtn">批量删除选中</button>
        </div>

        <div id="brandMessage" class="message"></div>

        <table>
            <thead>
            <tr>
                <th><input type="checkbox" id="selectAll"></th>
                <th>序号</th>
                <th>品牌名称</th>
                <th>企业名称</th>
                <th>排序</th>
                <th>状态</th>
                <th>描述</th>
                <th>操作</th>
            </tr>
            </thead>
            <tbody id="brandTableBody">
            </tbody>
        </table>
    </div>
</div>

<script>
    (function () {
        var contextPath = '${pageContext.request.contextPath}';
        var currentUser = null;

        function showMessage(text, success) {
            var msg = document.getElementById('brandMessage');
            msg.textContent = text || '';
            msg.className = 'message ' + (success ? 'success' : 'error');
        }

        function clearForm() {
            document.getElementById('brandId').value = '';
            document.getElementById('brandName').value = '';
            document.getElementById('companyName').value = '';
            document.getElementById('ordered').value = '';
            document.getElementById('status').value = '1';
            document.getElementById('description').value = '';
        }

        function renderBrands(list) {
            var tbody = document.getElementById('brandTableBody');
            tbody.innerHTML = '';
            if (!list || list.length === 0) {
                var tr = document.createElement('tr');
                var td = document.createElement('td');
                td.colSpan = 8;
                td.textContent = '暂无数据';
                td.style.textAlign = 'center';
                tr.appendChild(td);
                tbody.appendChild(tr);
                return;
            }
            list.forEach(function (b, index) {
                var tr = document.createElement('tr');

                var tdCheck = document.createElement('td');
                var checkbox = document.createElement('input');
                checkbox.type = 'checkbox';
                checkbox.className = 'row-check';
                checkbox.value = b.id;
                tdCheck.appendChild(checkbox);
                tr.appendChild(tdCheck);

                function appendCell(text) {
                    var td = document.createElement('td');
                    td.textContent = text == null ? '' : text;
                    tr.appendChild(td);
                }

                // 显示序号而不是真实 ID
                appendCell(index + 1);
                appendCell(b.brandName);
                appendCell(b.companyName);
                appendCell(b.ordered);

                var tdStatus = document.createElement('td');
                var span = document.createElement('span');
                span.className = 'status-badge ' + (b.status === 1 ? 'status-1' : 'status-0');
                span.textContent = b.status === 1 ? '启用' : '禁用';
                tdStatus.appendChild(span);
                tr.appendChild(tdStatus);

                appendCell(b.description);

                var tdOp = document.createElement('td');
                
                // 根据权限决定是否显示操作按钮
                var canOperate = false;
                if (currentUser && currentUser.permission === 0) {
                    canOperate = true; // 超管可以操作任何品牌
                } else if (currentUser && currentUser.permission === 1) {
                    // 品牌管理员可以操作自己所属品牌（这里简化为能看到就能操作）
                    canOperate = true;
                } else if (currentUser && currentUser.permission === 2) {
                    // 普通用户只能查看，不能操作
                    canOperate = false;
                }

                if (canOperate) {
                    var editBtn = document.createElement('button');
                    editBtn.textContent = '编辑';
                    editBtn.className = 'btn btn-primary';
                    editBtn.style.padding = '4px 10px';
                    editBtn.onclick = function () {
                        document.getElementById('brandId').value = b.id;
                        document.getElementById('brandName').value = b.brandName || '';
                        document.getElementById('companyName').value = b.companyName || '';
                        document.getElementById('ordered').value = b.ordered == null ? '' : b.ordered;
                        document.getElementById('status').value = b.status == null ? '1' : String(b.status);
                        document.getElementById('description').value = b.description || '';
                    };

                    var delBtn = document.createElement('button');
                    delBtn.textContent = '删除';
                    delBtn.className = 'btn btn-danger';
                    delBtn.style.padding = '4px 10px';
                    delBtn.style.marginLeft = '6px';
                    delBtn.onclick = function () {
                        if (!confirm('确定删除该品牌吗？')) {
                            return;
                        }
                        deleteBrand(b.id);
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
                        loadBrands();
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

        function loadBrands() {
            fetch(contextPath + '/brand/list', { method: 'GET' })
                .then(function (res) { return res.json(); })
                .then(function (res) {
                    if (res.code === 200) {
                        renderBrands(res.data);
                        showMessage('品牌列表加载完成', true);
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

        function saveBrand() {
            var id = document.getElementById('brandId').value;
            var payload = {
                id: id ? parseInt(id, 10) : null,
                brandName: document.getElementById('brandName').value,
                companyName: document.getElementById('companyName').value,
                ordered: document.getElementById('ordered').value ? parseInt(document.getElementById('ordered').value, 10) : null,
                status: document.getElementById('status').value ? parseInt(document.getElementById('status').value, 10) : null,
                description: document.getElementById('description').value
            };

            if (!payload.brandName) {
                showMessage('品牌名称不能为空', false);
                return;
            }

            var isUpdate = !!id;
            var url = contextPath + '/brand';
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
                        loadBrands();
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

        function deleteBrand(id) {
            fetch(contextPath + '/brand/' + id, { method: 'DELETE' })
                .then(function (res) { return res.json(); })
                .then(function (res) {
                    if (res.code === 200) {
                        showMessage('删除成功', true);
                        loadBrands();
                    } else {
                        showMessage('删除失败：' + res.message, false);
                    }
                })
                .catch(function (e) {
                    showMessage('请求异常：' + e, false);
                });
        }

        function deleteSelected() {
            var checks = document.querySelectorAll('.row-check:checked');
            if (!checks.length) {
                showMessage('请先勾选要删除的品牌', false);
                return;
            }
            var ids = [];
            checks.forEach(function (c) { ids.push(parseInt(c.value, 10)); });

            if (!confirm('确定批量删除选中的 ' + ids.length + ' 条记录吗？')) {
                return;
            }

            fetch(contextPath + '/brand/batch', {
                method: 'DELETE',
                headers: { 'Content-Type': 'application/json;charset=UTF-8' },
                body: JSON.stringify(ids)
            })
                .then(function (res) { return res.json(); })
                .then(function (res) {
                    if (res.code === 200) {
                        showMessage('批量删除成功', true);
                        loadBrands();
                    } else {
                        showMessage('批量删除失败：' + res.message, false);
                    }
                })
                .catch(function (e) {
                    showMessage('请求异常：' + e, false);
                });
        }

        document.getElementById('saveBrandBtn').onclick = saveBrand;
        document.getElementById('resetBrandBtn').onclick = function () {
            clearForm();
            showMessage('', true);
        };
        document.getElementById('deleteSelectedBtn').onclick = deleteSelected;
        document.getElementById('selectAll').onclick = function () {
            var checked = this.checked;
            var checks = document.querySelectorAll('.row-check');
            checks.forEach(function (c) { c.checked = checked; });
        };

        loadCurrentUser();
    })();
</script>
</body>
</html>
