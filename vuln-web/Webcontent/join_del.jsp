<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 가입 신청 삭제
 * [취약점] 인가 미흡 — 관리자 권한 확인 없이 삭제 가능
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String id = request.getParameter("id");
if (id == null || id.trim().isEmpty()) {
    response.sendRedirect("join_check.jsp");
    return;
}

PreparedStatement pstmt = null;
try {
    String sql = "DELETE FROM join_db WHERE join_id=?";
    pstmt = conn.prepareStatement(sql);
    pstmt.setString(1, id);
    pstmt.executeUpdate();
    response.sendRedirect("join_check.jsp");
} catch (SQLException e) {
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
