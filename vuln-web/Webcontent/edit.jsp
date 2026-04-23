<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 게시글 수정 폼
 *
 * [취약점] SQL Injection — no 파라미터를 문자열로 직접 쿼리에 삽입
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String no = request.getParameter("no");
PreparedStatement pstmt = null;
ResultSet rs = null;
String title = "", content = "", passwd = "", file = "";
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>게시글 수정</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>게시글 수정</h2>
<%
try {
    // [취약점] SQL Injection — no 파라미터 직접 삽입
    String sql = "SELECT * FROM board WHERE no=" + no;
    pstmt = conn.prepareStatement(sql);
    rs = pstmt.executeQuery();
    if (rs.next()) {
        title   = rs.getString("title");
        content = rs.getString("content");
        passwd  = rs.getString("passwd") != null ? rs.getString("passwd") : "";
        file    = rs.getString("file")   != null ? rs.getString("file")   : "";
    }
} catch (SQLException e) {
    // [취약점] 정보 노출
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
    <form action="edit_ok.jsp" method="post" enctype="multipart/form-data">
        <input type="hidden" name="no" value="<%= no %>">
        <input type="hidden" name="old_file" value="<%= file %>">
        <table class="form-table">
            <tr>
                <th>제목</th>
                <td><input type="text" name="title" value="<%= title %>" required style="width:400px"></td>
            </tr>
            <tr>
                <th>내용</th>
                <td><textarea name="content" rows="10" style="width:400px"><%= content %></textarea></td>
            </tr>
            <tr>
                <th>비밀번호 확인</th>
                <td><input type="password" name="passwd" required></td>
            </tr>
            <tr>
                <th>첨부파일</th>
                <td>
                    <% if (!file.isEmpty()) { %>기존: <%= file %><br><% } %>
                    <input type="file" name="file">
                </td>
            </tr>
        </table>
        <div class="btn-area">
            <button type="submit">수정 완료</button>
            <a href="view.jsp?no=<%= no %>"><button type="button">취소</button></a>
        </div>
    </form>
</div>
</body>
</html>
