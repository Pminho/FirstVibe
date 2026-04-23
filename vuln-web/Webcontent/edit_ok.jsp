<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.oreilly.servlet.*, com.oreilly.servlet.multipart.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 게시글 수정 처리
 *
 * [취약점] 파일 업로드 — 확장자/MIME 타입 검증 없음 (write_ok.jsp와 동일)
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String uploadPath = application.getRealPath("/Webcontent/upload");

String no       = "";
String title    = "";
String content  = "";
String passwd   = "";
String oldFile  = "";
String fileName = "";

try {
    // [취약점] 확장자/MIME 검증 없이 모든 파일 허용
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
ResultSet rs = null;
try {
    String checkSql = "SELECT passwd FROM board WHERE no=?";
    pstmt = conn.prepareStatement(checkSql);
    pstmt.setString(1, no);
    rs = pstmt.executeQuery();
    if (!rs.next() || !passwd.equals(rs.getString("passwd"))) {
        out.println("<script>alert('비밀번호가 올바르지 않습니다.'); history.back();</script>");
        return;
    }
    rs.close(); pstmt.close();

    String updateSql = "UPDATE board SET title=?, content=?, file=? WHERE no=?";
    pstmt = conn.prepareStatement(updateSql);
    pstmt.setString(1, title);
    pstmt.setString(2, content);
    pstmt.setString(3, fileName);
    pstmt.setString(4, no);
    pstmt.executeUpdate();
    response.sendRedirect("view.jsp?no=" + no);
} catch (SQLException e) {
    // [취약점] 정보 노출
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
