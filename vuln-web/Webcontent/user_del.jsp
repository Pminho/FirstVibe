<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String userId = (String) session.getAttribute("user_id");
PreparedStatement pstmt = null;

try {
    String sql = "DELETE FROM user_db WHERE user_id=?";
    pstmt = conn.prepareStatement(sql);
    pstmt.setString(1, userId);
    pstmt.executeUpdate();
    session.invalidate();
    response.sendRedirect("login.jsp");
} catch (SQLException e) {
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
