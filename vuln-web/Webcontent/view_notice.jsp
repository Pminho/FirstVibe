<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String no       = request.getParameter("no");
String userAuth = (String) session.getAttribute("user_auth");
PreparedStatement pstmt = null;
ResultSet rs = null;
String title = "", user = "", regDate = "", content = "", file = "";
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>공지사항 상세</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
<%
try {
    String updateSql = "UPDATE notice SET count = count + 1 WHERE no=?";
    pstmt = conn.prepareStatement(updateSql);
    pstmt.setString(1, no);
    pstmt.executeUpdate();
    pstmt.close();

    String selectSql = "SELECT * FROM notice WHERE no=?";
    pstmt = conn.prepareStatement(selectSql);
    pstmt.setString(1, no);
    rs = pstmt.executeQuery();
    if (rs.next()) {
        title   = rs.getString("title");
        user    = rs.getString("user");
        regDate = rs.getString("regDate");
        content = rs.getString("content");
        file    = rs.getString("file") != null ? rs.getString("file") : "";
    }
} catch (SQLException e) {
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
    <h2>공지사항 상세</h2>
    <table class="view-table">
        <tr><th>제목</th><td><%= title %></td></tr>
        <tr><th>작성자</th><td><%= user %></td></tr>
        <tr><th>날짜</th><td><%= regDate %></td></tr>
        <tr><th>내용</th><td><%= content %></td></tr>
        <% if (!file.isEmpty()) { %>
        <tr>
            <th>첨부파일</th>
            <td><a href="download.jsp?file=<%= file %>"><%= file %></a></td>
        </tr>
        <% } %>
    </table>
    <div class="btn-area">
        <% if ("A".equals(userAuth)) { %>
        <a href="edit_notice.jsp?no=<%= no %>"><button>수정</button></a>
        <a href="delete_notice_ok.jsp?no=<%= no %>" onclick="return confirm('삭제하시겠습니까?')"><button>삭제</button></a>
        <% } %>
        <a href="notice.jsp"><button>목록</button></a>
    </div>
</div>
</body>
</html>
