<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
if (session.getAttribute("user_id") != null) {
    response.sendRedirect("home.jsp");
    return;
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>로그인</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>로그인</h2>
    <%
    String msg = request.getParameter("msg");
    if ("fail".equals(msg)) {
    %>
    <p class="error">아이디 또는 비밀번호가 올바르지 않습니다.</p>
    <% } %>
    <form action="login_proc.jsp" method="post">
        <table class="form-table">
            <tr>
                <th>아이디</th>
                <td><input type="text" name="id" required></td>
            </tr>
            <tr>
                <th>비밀번호</th>
                <td><input type="password" name="pw" required></td>
            </tr>
        </table>
        <div class="btn-area">
            <button type="submit">로그인</button>
            <a href="join.jsp"><button type="button">회원가입 신청</button></a>
        </div>
    </form>
</div>
</body>
</html>
