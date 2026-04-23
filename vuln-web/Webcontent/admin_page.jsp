<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 관리자 페이지 — 사용자 목록
 *
 * [취약점] 취약한 인증/인가 — 세션의 user_auth 값만으로 접근 제어
 * SQL Injection으로 user_auth='A' 세션 설정이 가능하면 우회 가능
 *
 * [취약점] SQL Injection — search 파라미터 직접 삽입
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
// [취약점] 인가 로직 — user_auth 값만 확인 (세션 탈취 또는 로직 우회 시 접근 가능)
if (!"A".equals(session.getAttribute("user_auth"))) {
    response.sendRedirect("home.jsp");
    return;
}
// 관리자 비밀번호 재확인 — check_proc.jsp에서 admin_verified 세션이 설정된 경우에만 접근 허용
if (!"Y".equals(session.getAttribute("admin_verified"))) {
    response.sendRedirect("check_proc.jsp?redirect=admin_page.jsp");
    return;
}

String search = request.getParameter("search");
PreparedStatement pstmt = null;
ResultSet rs = null;
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>관리자 페이지</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>관리자 페이지 — 회원 관리</h2>
    <div class="top-bar">
        <form action="admin_page.jsp" method="get" style="display:inline">
            <input type="text" name="search" value="<%= search != null ? search : "" %>" placeholder="검색어">
            <button type="submit">검색</button>
        </form>
        <a href="join_check.jsp"><button>가입 신청 관리</button></a>
    </div>
    <table class="list-table">
        <thead>
        <tr>
            <th>아이디</th>
            <th>이름</th>
            <th>전화번호</th>
            <th>나이</th>
            <th>권한</th>
            <th>처리</th>
        </tr>
        </thead>
        <tbody>
<%
try {
    String sql;
    if (search != null && !search.trim().isEmpty()) {
        // [취약점] SQL Injection — search 파라미터 직접 삽입
        sql = "SELECT * FROM user_db WHERE user_id LIKE '%" + search + "%' OR user_nm LIKE '%" + search + "%'";
    } else {
        sql = "SELECT * FROM user_db ORDER BY user_auth, user_id";
    }
    pstmt = conn.prepareStatement(sql);
    rs = pstmt.executeQuery();
    while (rs.next()) {
%>
        <tr>
            <td><%= rs.getString("user_id") %></td>
            <td><%= rs.getString("user_nm") %></td>
            <td><%= rs.getString("user_phone") %></td>
            <td><%= rs.getInt("user_age") %></td>
            <td><%= "A".equals(rs.getString("user_auth")) ? "관리자" : "일반" %></td>
            <td>
                <a href="admin_proc.jsp?action=delete&id=<%= rs.getString("user_id") %>"
                   onclick="return confirm('삭제하시겠습니까?')">삭제</a>
            </td>
        </tr>
<%
    }
} catch (SQLException e) {
    // [취약점] 정보 노출
    out.println("<tr><td colspan='6' style='color:red'>오류: " + e.getMessage() + "</td></tr>");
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
