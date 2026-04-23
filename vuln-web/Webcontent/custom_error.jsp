<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>오류 발생</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>오류가 발생했습니다</h2>
    <p>요청을 처리하는 중 문제가 발생했습니다. 잠시 후 다시 시도해 주세요.</p>
    <%
    /*
     * [취약점] 정보 노출 — 에러 상세 메시지를 화면에 노출
     * 공격자가 서버 내부 정보, 클래스 경로, 스택 트레이스 등을 수집 가능
     */
    if (exception != null) {
    %>
    <p style="color:red; font-family:monospace;">오류 내용: <%= exception.getMessage() %></p>
    <%
    }
    %>
    <p><a href="login.jsp">로그인 페이지로 이동</a></p>
</div>
</body>
</html>
