<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 공지사항 목록
 *
 * [취약점] SQL Injection — search 파라미터 직접 삽입
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String search = request.getParameter("search");
String userAuth = (String) session.getAttribute("user_auth");

PreparedStatement pstmt = null;
ResultSet rs = null;
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>공지사항</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>공지사항</h2>
    <div class="top-bar">
        <% if ("A".equals(userAuth)) { %>
        <a href="write_notice.jsp"><button>공지 작성</button></a>
        <% } %>
        <form action="notice.jsp" method="get" style="display:inline">
            <input type="text" name="search" value="<%= search != null ? search : "" %>" placeholder="검색어">
            <button type="submit">검색</button>
        </form>
    </div>
    <table class="list-table">
        <thead>
        <tr>
            <th>번호</th>
            <th>제목</th>
            <th>작성자</th>
            <th>날짜</th>
            <th>조회수</th>
        </tr>
        </thead>
        <tbody>
<%
try {
    String sql;
    if (search != null && !search.trim().isEmpty()) {
        // [취약점] SQL Injection — search 파라미터 직접 삽입
        sql = "SELECT * FROM notice WHERE title LIKE '%" + search + "%' ORDER BY no DESC";
    } else {
        sql = "SELECT * FROM notice ORDER BY no DESC";
    }
    pstmt = conn.prepareStatement(sql);
    rs = pstmt.executeQuery();
    while (rs.next()) {
%>
        <tr onclick="location.href='view_notice.jsp?no=<%= rs.getInt("no") %>'">
            <td><%= rs.getInt("no") %></td>
            <td><%= rs.getString("title") %></td>
            <td><%= rs.getString("user") %></td>
            <td><%= rs.getString("regDate") %></td>
            <td><%= rs.getInt("count") %></td>
        </tr>
<%
    }
} catch (SQLException e) {
    // [취약점] 정보 노출
    out.println("<tr><td colspan='5' style='color:red'>오류: " + e.getMessage() + "</td></tr>");
} finally {
    if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
        </tbody>
    </table>
    <p><a href="home.jsp">메인으로</a></p>
</div>
</body>
</html>
