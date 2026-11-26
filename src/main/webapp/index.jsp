<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Quản lý sinh viên</title>
    <style>
        :root {
            --bg: #f4f6fb;
            --card: #ffffff;
            --text: #1f2937;
            --muted: #6b7280;
            --border: #e5e7eb;
            --primary: #2563eb;
            --primary-hover: #1d4ed8;
            --danger: #dc2626;
            --danger-hover: #b91c1c;
            --success-bg: #ecfdf5;
            --success-text: #065f46;
            --error-bg: #fef2f2;
            --error-text: #991b1b;
        }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
            background: var(--bg);
            color: var(--text);
        }
        .container { max-width: 1000px; margin: 0 auto; padding: 24px 16px; }
        h1 { margin: 0 0 20px; font-size: 26px; }
        .layout { display: grid; grid-template-columns: 320px 1fr; gap: 20px; align-items: start; }
        @media (max-width: 760px) { .layout { grid-template-columns: 1fr; } }
        .card {
            background: var(--card);
            border: 1px solid var(--border);
            border-radius: 10px;
            padding: 20px;
            box-shadow: 0 1px 3px rgba(0, 0, 0, .04);
        }
        .card h2 { margin: 0 0 16px; font-size: 18px; }
        label { display: block; font-size: 14px; font-weight: 600; margin-bottom: 4px; }
        input {
            width: 100%;
            padding: 9px 11px;
            border: 1px solid var(--border);
            border-radius: 6px;
            font-size: 14px;
            margin-bottom: 14px;
        }
        input:focus { outline: 2px solid var(--primary); outline-offset: -1px; border-color: transparent; }
        .actions { display: flex; gap: 8px; }
        button {
            border: none;
            border-radius: 6px;
            padding: 9px 14px;
            font-size: 14px;
            cursor: pointer;
            font-weight: 600;
        }
        button:disabled { opacity: .6; cursor: not-allowed; }
        .btn-primary { background: var(--primary); color: #fff; }
        .btn-primary:hover:not(:disabled) { background: var(--primary-hover); }
        .btn-secondary { background: #e5e7eb; color: var(--text); }
        .btn-secondary:hover { background: #d1d5db; }
        .btn-sm { padding: 6px 10px; font-size: 13px; }
        .btn-edit { background: #eff6ff; color: var(--primary); }
        .btn-edit:hover { background: #dbeafe; }
        .btn-delete { background: #fef2f2; color: var(--danger); }
        .btn-delete:hover { background: #fee2e2; color: var(--danger-hover); }
        .toolbar { display: flex; gap: 10px; align-items: center; justify-content: space-between; margin-bottom: 12px; }
        .toolbar input { margin: 0; max-width: 260px; }
        .count { color: var(--muted); font-size: 14px; }
        .table-wrap { overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; font-size: 14px; }
        th, td { text-align: left; padding: 10px 8px; border-bottom: 1px solid var(--border); }
        th { color: var(--muted); font-weight: 600; font-size: 13px; text-transform: uppercase; }
        tr.editing td { background: #fffbeb; }
        td.row-actions { white-space: nowrap; text-align: right; }
        td.row-actions button + button { margin-left: 6px; }
        .empty { text-align: center; color: var(--muted); padding: 28px 8px; }
        .message {
            display: none;
            padding: 10px 14px;
            border-radius: 6px;
            margin-bottom: 16px;
            font-size: 14px;
        }
        .message.success { display: block; background: var(--success-bg); color: var(--success-text); }
        .message.error { display: block; background: var(--error-bg); color: var(--error-text); }
    </style>
</head>
<body>
<div class="container">
    <h1>Quản lý sinh viên</h1>

    <div id="message" class="message" role="status"></div>

    <div class="layout">
        <!-- FORM -->
        <div class="card">
            <h2 id="formTitle">Thêm sinh viên</h2>
            <form id="studentForm" novalidate>
                <input type="hidden" id="studentId">

                <label for="name">Họ tên *</label>
                <input id="name" maxlength="100" required placeholder="Nguyễn Văn A">

                <label for="email">Email *</label>
                <input id="email" type="email" required placeholder="a@example.com">

                <label for="age">Tuổi</label>
                <input id="age" type="number" min="0" max="150" placeholder="20">

                <div class="actions">
                    <button type="submit" id="submitBtn" class="btn-primary">Thêm</button>
                    <button type="button" id="cancelBtn" class="btn-secondary" style="display:none">Hủy</button>
                </div>
            </form>
        </div>

        <!-- LIST -->
        <div class="card">
            <div class="toolbar">
                <input id="search" type="search" placeholder="Tìm theo tên hoặc email...">
                <span id="count" class="count"></span>
            </div>
            <div class="table-wrap">
                <table>
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>Họ tên</th>
                        <th>Email</th>
                        <th>Tuổi</th>
                        <th></th>
                    </tr>
                    </thead>
                    <tbody id="studentTable">
                    <tr><td colspan="5" class="empty">Đang tải...</td></tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script>
    // Lưu ý: không dùng template literal (dấu đô la + ngoặc nhọn) vì JSP sẽ hiểu là biểu thức EL.
    var API = '<%= request.getContextPath() %>/api/students';

    var students = [];

    var form = document.getElementById('studentForm');
    var idInput = document.getElementById('studentId');
    var nameInput = document.getElementById('name');
    var emailInput = document.getElementById('email');
    var ageInput = document.getElementById('age');
    var submitBtn = document.getElementById('submitBtn');
    var cancelBtn = document.getElementById('cancelBtn');
    var formTitle = document.getElementById('formTitle');
    var tableBody = document.getElementById('studentTable');
    var searchInput = document.getElementById('search');
    var countEl = document.getElementById('count');
    var messageEl = document.getElementById('message');
    var messageTimer = null;

    var ERROR_TEXT = {
        'Name cannot be empty': 'Họ tên không được để trống',
        'Name must be at most 100 characters': 'Họ tên tối đa 100 ký tự',
        'Email cannot be empty': 'Email không được để trống',
        'Email is invalid': 'Email không hợp lệ',
        'Age must be between 0 and 150': 'Tuổi phải từ 0 đến 150',
        'Student not found': 'Không tìm thấy sinh viên',
        'Invalid JSON body': 'Dữ liệu gửi lên không hợp lệ',
        'Internal server error': 'Lỗi máy chủ, vui lòng thử lại'
    };

    function translateError(msg) {
        if (!msg) return 'Đã xảy ra lỗi';
        if (msg.indexOf('Email already exists') === 0) return 'Email đã tồn tại';
        return ERROR_TEXT[msg] || msg;
    }

    function showMessage(text, type) {
        messageEl.textContent = text;
        messageEl.className = 'message ' + type;
        clearTimeout(messageTimer);
        messageTimer = setTimeout(function () {
            messageEl.className = 'message';
        }, 4000);
    }

    function escapeHtml(value) {
        return String(value == null ? '' : value)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    async function request(method, url, body) {
        var options = { method: method, headers: {} };
        if (body !== undefined) {
            options.headers['Content-Type'] = 'application/json';
            options.body = JSON.stringify(body);
        }
        var res = await fetch(url, options);
        if (res.status === 204) return null;

        var data = null;
        try { data = await res.json(); } catch (e) { /* không có body JSON */ }

        if (!res.ok) {
            throw new Error(translateError(data && data.error));
        }
        return data;
    }

    async function loadStudents() {
        try {
            students = await request('GET', API);
            renderTable();
        } catch (e) {
            tableBody.innerHTML = '<tr><td colspan="5" class="empty">Không tải được dữ liệu</td></tr>';
            showMessage(e.message, 'error');
        }
    }

    function renderTable() {
        var keyword = searchInput.value.trim().toLowerCase();
        var list = students.filter(function (s) {
            return !keyword ||
                (s.name || '').toLowerCase().indexOf(keyword) !== -1 ||
                (s.email || '').toLowerCase().indexOf(keyword) !== -1;
        });

        countEl.textContent = list.length + ' / ' + students.length + ' sinh viên';

        if (list.length === 0) {
            tableBody.innerHTML = '<tr><td colspan="5" class="empty">' +
                (students.length === 0 ? 'Chưa có sinh viên nào' : 'Không có kết quả phù hợp') +
                '</td></tr>';
            return;
        }

        var editingId = idInput.value;
        tableBody.innerHTML = list.map(function (s) {
            return '<tr' + (String(s.id) === editingId ? ' class="editing"' : '') + '>' +
                '<td>' + escapeHtml(s.id) + '</td>' +
                '<td>' + escapeHtml(s.name) + '</td>' +
                '<td>' + escapeHtml(s.email) + '</td>' +
                '<td>' + escapeHtml(s.age) + '</td>' +
                '<td class="row-actions">' +
                '<button class="btn-sm btn-edit" data-action="edit" data-id="' + s.id + '">Sửa</button>' +
                '<button class="btn-sm btn-delete" data-action="delete" data-id="' + s.id + '">Xóa</button>' +
                '</td></tr>';
        }).join('');
    }

    function resetForm() {
        form.reset();
        idInput.value = '';
        formTitle.textContent = 'Thêm sinh viên';
        submitBtn.textContent = 'Thêm';
        cancelBtn.style.display = 'none';
        renderTable();
    }

    function startEdit(id) {
        var s = students.find(function (x) { return String(x.id) === String(id); });
        if (!s) return;
        idInput.value = s.id;
        nameInput.value = s.name || '';
        emailInput.value = s.email || '';
        ageInput.value = s.age == null ? '' : s.age;
        formTitle.textContent = 'Sửa sinh viên #' + s.id;
        submitBtn.textContent = 'Lưu';
        cancelBtn.style.display = '';
        renderTable();
        nameInput.focus();
    }

    async function deleteStudent(id) {
        var s = students.find(function (x) { return String(x.id) === String(id); });
        if (!confirm('Xóa sinh viên "' + (s ? s.name : id) + '"?')) return;
        try {
            await request('DELETE', API + '/' + id);
            if (idInput.value === String(id)) resetForm();
            showMessage('Đã xóa sinh viên', 'success');
            await loadStudents();
        } catch (e) {
            showMessage(e.message, 'error');
        }
    }

    form.addEventListener('submit', async function (event) {
        event.preventDefault();

        var name = nameInput.value.trim();
        var email = emailInput.value.trim();
        var ageText = ageInput.value.trim();

        if (!name) { showMessage('Họ tên không được để trống', 'error'); nameInput.focus(); return; }
        if (!email) { showMessage('Email không được để trống', 'error'); emailInput.focus(); return; }
        if (!emailInput.checkValidity()) { showMessage('Email không hợp lệ', 'error'); emailInput.focus(); return; }
        if (ageText && !ageInput.checkValidity()) { showMessage('Tuổi phải từ 0 đến 150', 'error'); ageInput.focus(); return; }

        var payload = { name: name, email: email, age: ageText ? parseInt(ageText, 10) : null };
        var id = idInput.value;

        submitBtn.disabled = true;
        try {
            if (id) {
                await request('PUT', API + '/' + id, payload);
                showMessage('Đã cập nhật sinh viên', 'success');
            } else {
                await request('POST', API, payload);
                showMessage('Đã thêm sinh viên', 'success');
            }
            resetForm();
            await loadStudents();
        } catch (e) {
            showMessage(e.message, 'error');
        } finally {
            submitBtn.disabled = false;
        }
    });

    cancelBtn.addEventListener('click', resetForm);
    searchInput.addEventListener('input', renderTable);

    tableBody.addEventListener('click', function (event) {
        var btn = event.target.closest('button[data-action]');
        if (!btn) return;
        if (btn.dataset.action === 'edit') startEdit(btn.dataset.id);
        if (btn.dataset.action === 'delete') deleteStudent(btn.dataset.id);
    });

    loadStudents();
</script>
</body>
</html>
