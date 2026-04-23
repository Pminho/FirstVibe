<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.oreilly.servlet.*, com.oreilly.servlet.multipart.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 게시글 저장 처리
 *
 * [취약점] 파일 업로드 — 확장자/MIME 타입 검증 없음
 * .jsp 웹쉘 업로드 후 /Webcontent/upload/webshell.jsp 직접 접근 시 RCE 가능
 * 파일 크기 제한만 있고, 파일 유형 검증은 전혀 없음
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String uploadPath = application.getRealPath("/Webcontent/upload");
String userId = (String) session.getAttribute("user_id");

String title   = "";
String content = "";
String passwd  = "";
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
    String sql = "INSERT INTO board (title, user, file, content, passwd) VALUES (?, ?, ?, ?, ?)";
    pstmt = conn.prepareStatement(sql);
    pstmt.setString(1, title);
    pstmt.setString(2, userId);
    pstmt.setString(3, fileName);
    pstmt.setString(4, content);
    pstmt.setString(5, passwd);
    pstmt.executeUpdate();
    response.sendRedirect("list.jsp");
} catch (SQLException e) {
    // [취약점] 정보 노출
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
