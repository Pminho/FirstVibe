<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 자유게시판 목록
 *
 * [취약점] SQL Injection — 검색 기능
 * search, choice 파라미터를 문자열로 직접 쿼리에 삽입
 * 페이로드 예시: search = %' UNION SELECT user_id, user_pw, user_nm, user_phone, user_age, user_auth FROM user_db --
 *
 * [취약점] XSS (Reflected) — 검색어를 HTML 인코딩 없이 출력
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String search = request.getParameter("search");
String choice = request.getParameter("choice");
if (choice == null || choice.isEmpty()) choice = "title";

int pageNum = 1;
try {
    pageNum = Integer.parseInt(request.getParameter("page"));
    if (pageNum < 1) pageNum = 1;
} catch (Exception ignore) {}

int pageSize = 10;
int offset   = (pageNum - 1) * pageSize;

PreparedStatement pstmt = null;
ResultSet rs = null;
int totalCount = 0;
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>자유게시판</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>자유게시판</h2>
    <div class="top-bar">
        <a href="write.jsp"><button>글쓰기</button></a>
        <form action="list.jsp" method="get" style="display:inline">
            <select name="choice">
                <option value="title"  <%= "title".equals(choice)   ? "selected" : "" %>>제목</option>
                <option value="user"   <%= "user".equals(choice)    ? "selected" : "" %>>작성자</option>
                <option value="content"<%= "content".equals(choice) ? "selected" : "" %>>내용</option>
            </select>
            <input type="text" name="search" value="<%= search != null ? search : "" %>">
            <button type="submit">검색</button>
        </form>
    </div>
    <% if (search != null && !search.isEmpty()) { %>
    <!-- [취약점] XSS — search 값을 이스케이프 없이 출력 -->
    <p>검색어: <%= search %></p>
    <% } %>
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
    String countSql;
    String listSql;
    if (search != null && !search.trim().isEmpty()) {
        // [취약점] SQL Injection — choice, search 파라미터 직접 삽입
        countSql = "SELECT COUNT(*) FROM board WHERE " + choice + " LIKE '%" + search + "%'";
        listSql  = "SELECT * FROM board WHERE " + choice + " LIKE '%" + search + "%' ORDER BY no DESC LIMIT " + pageSize + " OFFSET " + offset;
    } else {
        countSql = "SELECT COUNT(*) FROM board";
        listSql  = "SELECT * FROM board ORDER BY no DESC LIMIT " + pageSize + " OFFSET " + offset;
    }

    pstmt = conn.prepareStatement(countSql);
    rs = pstmt.executeQuery();
    if (rs.next()) totalCount = rs.getInt(1);
    rs.close(); pstmt.close();

    pstmt = conn.prepareStatement(listSql);
    rs = pstmt.executeQuery();
    while (rs.next()) {
%>
        <tr onclick="location.href='view.jsp?no=<%= rs.getInt("no") %>'">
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
int totalPage = (int) Math.ceil((double) totalCount / pageSize);
%>
        </tbody>
    </table>
    <div class="paging">
<%
for (int i = 1; i <= totalPage; i++) {
%>
    <a href="list.jsp?page=<%= i %>&amp;choice=<%= choice %>&amp;search=<%= search != null ? search : "" %>"><%= i %></a>
<%
}
%>
    </div>
    <p><a href="home.jsp">메인으로</a></p>
</div>
</body>
</html>
