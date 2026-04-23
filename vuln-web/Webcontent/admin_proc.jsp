<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
if (!"A".equals(session.getAttribute("user_auth"))) {
    response.sendRedirect("home.jsp");
    return;
}

String action = request.getParameter("action");
String id     = request.getParameter("id");

if (id == null || id.trim().isEmpty()) {
    response.sendRedirect("admin_page.jsp");
    return;
}

PreparedStatement pstmt = null;
ResultSet rs = null;

try {
    if ("delete".equals(action)) {
        String sql = "DELETE FROM user_db WHERE user_id=?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, id);
        pstmt.executeUpdate();
        response.sendRedirect("admin_page.jsp");

    } else if ("approve".equals(action)) {
        // 가입 신청 승인: join_db → user_db 이동
        String selectSql = "SELECT * FROM join_db WHERE join_id=?";
        pstmt = conn.prepareStatement(selectSql);
        pstmt.setString(1, id);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            String insertSql = "INSERT INTO user_db (user_id, user_pw, user_nm, user_phone, user_age, user_auth) VALUES (?, ?, ?, ?, ?, 'U')";
            PreparedStatement insertStmt = conn.prepareStatement(insertSql);
            insertStmt.setString(1, rs.getString("join_id"));
            insertStmt.setString(2, rs.getString("join_pw"));
            insertStmt.setString(3, rs.getString("join_nm"));
            insertStmt.setString(4, rs.getString("join_phone"));
            insertStmt.setInt(5,    rs.getInt("join_age"));
            insertStmt.executeUpdate();
            insertStmt.close();

            String deleteSql = "DELETE FROM join_db WHERE join_id=?";
            PreparedStatement deleteStmt = conn.prepareStatement(deleteSql);
            deleteStmt.setString(1, id);
            deleteStmt.executeUpdate();
            deleteStmt.close();
        }
        response.sendRedirect("join_check.jsp");
    } else {
        response.sendRedirect("admin_page.jsp");
    }
} catch (SQLException e) {
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
