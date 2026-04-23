<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>회원가입 신청</title>
<link rel="stylesheet" href="css/style.css">
<script src="js/common.js"></script>
</head>
<body>
<div class="container">
    <h2>회원가입 신청</h2>
    <form action="join_proc.jsp" method="post" name="joinForm" onsubmit="return validateJoin()">
        <table class="form-table">
            <tr>
                <th>아이디</th>
                <td>
                    <input type="text" id="join_id" name="join_id" required>
                    <button type="button" onclick="checkId()">중복 확인</button>
                    <span id="id_msg"></span>
                </td>
            </tr>
            <tr>
                <th>비밀번호</th>
                <td><input type="password" name="join_pw" required></td>
            </tr>
            <tr>
                <th>이름</th>
                <td><input type="text" name="join_nm" required></td>
            </tr>
            <tr>
                <th>전화번호</th>
                <td><input type="text" name="join_phone" placeholder="010-0000-0000"></td>
            </tr>
            <tr>
                <th>나이</th>
                <td><input type="number" name="join_age" min="1" max="120"></td>
            </tr>
        </table>
        <div class="btn-area">
            <button type="submit">신청하기</button>
            <a href="login.jsp"><button type="button">취소</button></a>
        </div>
    </form>
</div>
<script>
function checkId() {
    var id = document.getElementById('join_id').value;
    if (!id) {
        alert('아이디를 입력하세요.');
        return;
    }
    var win = window.open('id_check.jsp?id=' + encodeURIComponent(id), 'idCheck', 'width=400,height=200');
}

function validateJoin() {
    var msg = document.getElementById('id_msg').innerText;
    if (msg !== '사용 가능한 아이디입니다.') {
        alert('아이디 중복 확인을 해주세요.');
        return false;
    }
    return true;
}
</script>
</body>
</html>
