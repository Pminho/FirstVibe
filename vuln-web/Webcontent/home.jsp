<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
String userId   = (String) session.getAttribute("user_id");
String userNm   = (String) session.getAttribute("user_nm");
String userAuth = (String) session.getAttribute("user_auth");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>메인</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>웹 취약점 실습 환경</h2>
    <p>안녕하세요, <strong><%= userNm %></strong>님 (<%= userId %>)</p>

    <nav class="menu">
        <a href="list.jsp">자유게시판</a>
        <a href="notice.jsp">공지사항</a>
        <a href="user_page.jsp">마이페이지</a>
        <% if ("A".equals(userAuth)) { %>
        <a href="admin_page.jsp">관리자 페이지</a>
        <% } %>
        <a href="logout.jsp">로그아웃</a>
    </nav>

    <hr>
    <p class="notice-box">
        ⚠️ 이 사이트는 웹 취약점 실습을 위한 교육용 환경입니다.<br>
        외부 네트워크에 절대 공개하지 마십시오.
    </p>
</div>
</body>
</html>
