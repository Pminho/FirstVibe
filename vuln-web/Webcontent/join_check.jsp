<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 관리자용 회원가입 신청 목록 확인
 *
 * [취약점] 인증/인가 미흡 — 관리자 권한 확인 없이 접근 가능
 * [취약점] SQL Injection — search 파라미터 미검증
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
// [취약점] 관리자 권한 확인 생략 — 일반 사용자도 접근 가능

String search = request.getParameter("search");

PreparedStatement pstmt = null;
ResultSet rs = null;
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>가입 신청 목록</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>가입 신청 목록</h2>
    <form action="join_check.jsp" method="get">
        <input type="text" name="search" value="<%= search != null ? search : "" %>" placeholder="검색어">
        <button type="submit">검색</button>
    </form>
    <table class="list-table">
        <thead>
        <tr>
            <th>아이디</th>
            <th>이름</th>
            <th>전화번호</th>
            <th>나이</th>
            <th>처리</th>
        </tr>
        </thead>
        <tbody>
<%
try {
    String sql;
    if (search != null && !search.trim().isEmpty()) {
        // [취약점] SQL Injection — search 파라미터 직접 연결
        sql = "SELECT * FROM join_db WHERE join_id LIKE '%" + search + "%' OR join_nm LIKE '%" + search + "%'";
    } else {
        sql = "SELECT * FROM join_db";
    }
    pstmt = conn.prepareStatement(sql);
    rs = pstmt.executeQuery();
    while (rs.next()) {
%>
        <tr>
            <td><%= rs.getString("join_id") %></td>
            <td><%= rs.getString("join_nm") %></td>
            <td><%= rs.getString("join_phone") %></td>
            <td><%= rs.getInt("join_age") %></td>
            <td>
                <a href="admin_proc.jsp?action=approve&id=<%= rs.getString("join_id") %>">승인</a>
                <a href="join_del.jsp?id=<%= rs.getString("join_id") %>">삭제</a>
            </td>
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
