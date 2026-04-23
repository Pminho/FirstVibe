<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.oreilly.servlet.*, com.oreilly.servlet.multipart.*" %>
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

String uploadPath = application.getRealPath("/Webcontent/upload");
String no = "", title = "", content = "", passwd = "", oldFile = "", fileName = "";

try {
    MultipartRequest multi = new MultipartRequest(
        request, uploadPath, 5 * 1024 * 1024, "UTF-8", new DefaultFileRenamePolicy()
    );
    no       = multi.getParameter("no");
    title    = multi.getParameter("title");
    content  = multi.getParameter("content");
    passwd   = multi.getParameter("passwd");
    oldFile  = multi.getParameter("old_file");
    fileName = multi.getFilesystemName("file");
    if (fileName == null || fileName.isEmpty()) fileName = oldFile;
} catch (Exception e) {
    out.println("<p style='color:red'>파일 업로드 오류: " + e.getMessage() + "</p>");
    return;
}

PreparedStatement pstmt = null;
try {
    String updateSql = "UPDATE notice SET title=?, content=?, file=? WHERE no=?";
    pstmt = conn.prepareStatement(updateSql);
    pstmt.setString(1, title);
    pstmt.setString(2, content);
    pstmt.setString(3, fileName);
    pstmt.setString(4, no);
    pstmt.executeUpdate();
    response.sendRedirect("view_notice.jsp?no=" + no);
} catch (SQLException e) {
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
