<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 관리자 확인 처리 — 관리자 비밀번호 재확인
 *
 * [취약점] SQL Injection — pw 파라미터 직접 삽입
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String pw         = request.getParameter("pw");
String redirectTo = request.getParameter("redirect");
String adminId    = (String) session.getAttribute("user_id");

if (pw == null || pw.trim().isEmpty()) {
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>관리자 확인</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>관리자 비밀번호 확인</h2>
    <form action="check_proc.jsp" method="post">
        <input type="hidden" name="redirect" value="<%= redirectTo != null ? redirectTo : "admin_page.jsp" %>">
        <input type="password" name="pw" placeholder="비밀번호" required>
        <button type="submit">확인</button>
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
    // [취약점] SQL Injection — pw 파라미터 직접 삽입
    String sql = "SELECT * FROM user_db WHERE user_id='" + adminId + "' AND user_pw='" + pw + "' AND user_auth='A'";
    pstmt = conn.prepareStatement(sql);
    rs = pstmt.executeQuery();
    if (rs.next()) {
        session.setAttribute("admin_verified", "Y");
        response.sendRedirect(redirectTo != null ? redirectTo : "admin_page.jsp");
    } else {
        out.println("<script>alert('비밀번호가 올바르지 않습니다.'); history.back();</script>");
    }
} catch (SQLException e) {
    // [취약점] 정보 노출
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
