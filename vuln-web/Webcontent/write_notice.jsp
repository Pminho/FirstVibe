<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
if (!"A".equals(session.getAttribute("user_auth"))) {
    response.sendRedirect("notice.jsp");
    return;
}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>공지 작성</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>공지 작성</h2>
    <form action="write_notice_ok.jsp" method="post" enctype="multipart/form-data">
        <table class="form-table">
            <tr>
                <th>제목</th>
                <td><input type="text" name="title" required style="width:400px"></td>
            </tr>
            <tr>
                <th>내용</th>
                <td><textarea name="content" rows="10" style="width:400px"></textarea></td>
            </tr>
            <tr>
                <th>비밀번호</th>
                <td><input type="password" name="passwd"></td>
            </tr>
            <tr>
                <th>첨부파일</th>
                <!-- [취약점] 파일 유형 제한 없음 -->
                <td><input type="file" name="file"></td>
            </tr>
        </table>
        <div class="btn-area">
            <button type="submit">등록</button>
            <a href="notice.jsp"><button type="button">취소</button></a>
        </div>
    </form>
</div>
</body>
</html>
