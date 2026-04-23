<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
String joinId    = request.getParameter("join_id");
String joinPw    = request.getParameter("join_pw");
String joinNm    = request.getParameter("join_nm");
String joinPhone = request.getParameter("join_phone");
String joinAge   = request.getParameter("join_age");

if (joinId == null || joinId.trim().isEmpty()
 || joinPw == null || joinPw.trim().isEmpty()
 || joinNm == null || joinNm.trim().isEmpty()) {
    response.sendRedirect("join.jsp");
    return;
}

PreparedStatement pstmt = null;
try {
    String sql = "INSERT INTO join_db (join_id, join_pw, join_nm, join_phone, join_age) VALUES (?, ?, ?, ?, ?)";
    pstmt = conn.prepareStatement(sql);
    pstmt.setString(1, joinId);
    pstmt.setString(2, joinPw);
    pstmt.setString(3, joinNm);
    pstmt.setString(4, joinPhone);
    if (joinAge != null && !joinAge.isEmpty()) {
        pstmt.setInt(5, Integer.parseInt(joinAge));
    } else {
        pstmt.setNull(5, java.sql.Types.INTEGER);
    }
    pstmt.executeUpdate();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>가입 신청 완료</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>가입 신청 완료</h2>
    <p>회원가입 신청이 완료되었습니다. 관리자 승인 후 로그인이 가능합니다.</p>
    <p><a href="login.jsp">로그인 페이지로 이동</a></p>
</div>
</body>
</html>
<%
} catch (SQLException e) {
    // [취약점] 정보 노출 — SQL 에러 메시지 그대로 출력
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
