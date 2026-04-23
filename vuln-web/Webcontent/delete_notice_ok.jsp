<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
if (!"A".equals(session.getAttribute("user_auth"))) {
    response.sendRedirect("notice.jsp");
    return;
}

String no = request.getParameter("no");
if (no == null || no.trim().isEmpty()) {
    response.sendRedirect("notice.jsp");
    return;
}

PreparedStatement pstmt = null;
try {
    String sql = "DELETE FROM notice WHERE no=?";
    pstmt = conn.prepareStatement(sql);
    pstmt.setString(1, no);
    pstmt.executeUpdate();
    response.sendRedirect("notice.jsp");
} catch (SQLException e) {
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
