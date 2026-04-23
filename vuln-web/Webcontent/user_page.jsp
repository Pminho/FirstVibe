<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
/*
 * 마이페이지 — 회원정보 조회
 *
 * [취약점] SQL Injection — user_id 파라미터 직접 삽입
 * 다른 사용자의 id를 파라미터로 넘기면 타 회원 정보 조회 가능 (인가 미흡)
 */

if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String sessionId = (String) session.getAttribute("user_id");
// [취약점] 파라미터로 넘어온 id를 세션 id와 비교하지 않아 다른 사용자 정보 조회 가능
String userId = request.getParameter("id");
if (userId == null || userId.trim().isEmpty()) {
    userId = sessionId;
}

PreparedStatement pstmt = null;
ResultSet rs = null;
String userNm = "", userPhone = "", userAuth = "";
int userAge = 0;
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>마이페이지</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>마이페이지</h2>
<%
try {
    // [취약점] SQL Injection — userId 파라미터 직접 삽입
    String sql = "SELECT * FROM user_db WHERE user_id='" + userId + "'";
    pstmt = conn.prepareStatement(sql);
    rs = pstmt.executeQuery();
    if (rs.next()) {
        userNm    = rs.getString("user_nm");
        userPhone = rs.getString("user_phone") != null ? rs.getString("user_phone") : "";
        userAge   = rs.getInt("user_age");
        userAuth  = rs.getString("user_auth");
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
    <table class="view-table">
        <tr><th>아이디</th><td><%= userId %></td></tr>
        <tr><th>이름</th><td><%= userNm %></td></tr>
        <tr><th>전화번호</th><td><%= userPhone %></td></tr>
        <tr><th>나이</th><td><%= userAge %></td></tr>
        <tr><th>권한</th><td><%= "A".equals(userAuth) ? "관리자" : "일반 사용자" %></td></tr>
    </table>
    <div class="btn-area">
        <a href="user_view.jsp"><button>정보 수정</button></a>
        <a href="user_del.jsp" onclick="return confirm('탈퇴하시겠습니까?')"><button>회원 탈퇴</button></a>
        <a href="home.jsp"><button>메인으로</button></a>
    </div>
</div>
</body>
</html>
