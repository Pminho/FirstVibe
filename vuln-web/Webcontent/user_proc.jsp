<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String userId   = (String) session.getAttribute("user_id");
String userNm   = request.getParameter("user_nm");
String userPhone= request.getParameter("user_phone");
String userAge  = request.getParameter("user_age");
String userPw   = request.getParameter("user_pw");

PreparedStatement pstmt = null;
try {
    String sql;
    if (userPw != null && !userPw.trim().isEmpty()) {
        sql = "UPDATE user_db SET user_nm=?, user_phone=?, user_age=?, user_pw=? WHERE user_id=?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, userNm);
        pstmt.setString(2, userPhone);
        pstmt.setInt(3, Integer.parseInt(userAge));
        pstmt.setString(4, userPw);
        pstmt.setString(5, userId);
    } else {
        sql = "UPDATE user_db SET user_nm=?, user_phone=?, user_age=? WHERE user_id=?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, userNm);
        pstmt.setString(2, userPhone);
        pstmt.setInt(3, Integer.parseInt(userAge));
        pstmt.setString(4, userId);
    }
    pstmt.executeUpdate();
    session.setAttribute("user_nm", userNm);
    response.sendRedirect("user_page.jsp");
} catch (SQLException e) {
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
