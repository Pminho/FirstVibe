<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String no     = request.getParameter("no");
String passwd = request.getParameter("passwd");

if (no == null || no.trim().isEmpty()) {
    response.sendRedirect("list.jsp");
    return;
}

// 비밀번호 확인 없이 삭제 요청인 경우 확인 폼 표시
if (passwd == null) {
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>게시글 삭제</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>게시글 삭제</h2>
    <form action="delete_ok.jsp" method="post">
        <input type="hidden" name="no" value="<%= no %>">
        <p>비밀번호를 입력하세요.</p>
        <input type="password" name="passwd" required>
        <button type="submit">삭제</button>
        <a href="view.jsp?no=<%= no %>"><button type="button">취소</button></a>
    </form>
</div>
</body>
</html>
<%
    return;
}

PreparedStatement pstmt = null;
ResultSet rs = null;
try {
    String checkSql = "SELECT passwd FROM board WHERE no=?";
    pstmt = conn.prepareStatement(checkSql);
    pstmt.setString(1, no);
    rs = pstmt.executeQuery();
    if (!rs.next() || !passwd.equals(rs.getString("passwd"))) {
        out.println("<script>alert('비밀번호가 올바르지 않습니다.'); history.back();</script>");
        return;
    }
    rs.close(); pstmt.close();

    String deleteSql = "DELETE FROM board WHERE no=?";
    pstmt = conn.prepareStatement(deleteSql);
    pstmt.setString(1, no);
    pstmt.executeUpdate();
    response.sendRedirect("list.jsp");
} catch (SQLException e) {
    // [취약점] 정보 노출
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
