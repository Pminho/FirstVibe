<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.oreilly.servlet.*, com.oreilly.servlet.multipart.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 공지사항 저장 처리
 *
 * [취약점] 파일 업로드 — 확장자/MIME 타입 검증 없음 (write_ok.jsp와 동일)
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
if (!"A".equals(session.getAttribute("user_auth"))) {
    response.sendRedirect("notice.jsp");
    return;
}

String uploadPath = application.getRealPath("/Webcontent/upload");
String userId = (String) session.getAttribute("user_id");

String title    = "";
String content  = "";
String passwd   = "";
String fileName = "";

try {
    // [취약점] 확장자/MIME 검증 없이 모든 파일 허용
    MultipartRequest multi = new MultipartRequest(
        request, uploadPath, 5 * 1024 * 1024, "UTF-8", new DefaultFileRenamePolicy()
    );
    title    = multi.getParameter("title");
    content  = multi.getParameter("content");
    passwd   = multi.getParameter("passwd");
    fileName = multi.getFilesystemName("file");
    if (fileName == null) fileName = "";
} catch (Exception e) {
    out.println("<p style='color:red'>파일 업로드 오류: " + e.getMessage() + "</p>");
    return;
}

PreparedStatement pstmt = null;
try {
    String sql = "INSERT INTO notice (title, user, file, content, passwd) VALUES (?, ?, ?, ?, ?)";
    pstmt = conn.prepareStatement(sql);
    pstmt.setString(1, title);
    pstmt.setString(2, userId);
    pstmt.setString(3, fileName);
    pstmt.setString(4, content);
    pstmt.setString(5, passwd);
    pstmt.executeUpdate();
    response.sendRedirect("notice.jsp");
} catch (SQLException e) {
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
