<%@ page language="java" contentType="application/octet-stream" pageEncoding="UTF-8" %>
<%@ page import="java.io.*, java.net.*" %>
<%
/*
 * 파일 다운로드 처리
 *
 * [취약점] Path Traversal (디렉토리 경로 탈출)
 * file 파라미터를 검증 없이 파일 경로에 직접 사용
 * 페이로드: file=../../../Windows/win.ini
 * 결과: 서버의 임의 파일 다운로드 가능
 */

if (session.getAttribute("user_id") == null) {
    response.reset();
    response.setContentType("text/html; charset=UTF-8");
    response.sendRedirect("login.jsp");
    return;
}

String fileName = request.getParameter("file");

if (fileName == null || fileName.trim().isEmpty()) {
    response.reset();
    response.setContentType("text/html; charset=UTF-8");
    out.println("<script>alert('파일명이 없습니다.'); history.back();</script>");
    return;
}

// [취약점] 경로 정규화 및 경로 탈출 검증 없음
// uploadPath + fileName 으로 임의 경로 접근 가능
String uploadPath = application.getRealPath("/Webcontent/upload");
String fullPath   = uploadPath + File.separator + fileName;

File file = new File(fullPath);

if (!file.exists() || !file.isFile()) {
    response.reset();
    response.setContentType("text/html; charset=UTF-8");
    out.println("<script>alert('파일을 찾을 수 없습니다.'); history.back();</script>");
    return;
}

response.setContentType("application/octet-stream");
response.setHeader("Content-Disposition",
    "attachment; filename=\"" + URLEncoder.encode(file.getName(), "UTF-8") + "\"");
response.setContentLength((int) file.length());

FileInputStream fis = null;
OutputStream os = response.getOutputStream();
try {
    fis = new FileInputStream(file);
    byte[] buf = new byte[4096];
    int len;
    while ((len = fis.read(buf)) != -1) {
        os.write(buf, 0, len);
    }
} finally {
    if (fis != null) try { fis.close(); } catch (IOException ignore) {}
}
%>
