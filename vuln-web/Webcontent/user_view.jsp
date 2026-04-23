<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="/include/dbconn.jsp" %>
<%
if (session.getAttribute("user_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

String userId = (String) session.getAttribute("user_id");
PreparedStatement pstmt = null;
ResultSet rs = null;
String userNm = "", userPhone = "";
int userAge = 0;
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>회원정보 수정</title>
<link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="container">
    <h2>회원정보 수정</h2>
<%
try {
    String sql = "SELECT * FROM user_db WHERE user_id=?";
    pstmt = conn.prepareStatement(sql);
    pstmt.setString(1, userId);
    rs = pstmt.executeQuery();
    if (rs.next()) {
        userNm    = rs.getString("user_nm");
        userPhone = rs.getString("user_phone") != null ? rs.getString("user_phone") : "";
        userAge   = rs.getInt("user_age");
    }
} catch (SQLException e) {
    out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
} finally {
    if (rs    != null) try { rs.close();    } catch (SQLException ignore) {}
    if (pstmt != null) try { pstmt.close(); } catch (SQLException ignore) {}
    if (conn  != null) try { conn.close();  } catch (SQLException ignore) {}
}
%>
    <form action="user_proc.jsp" method="post">
        <table class="form-table">
            <tr><th>아이디</th><td><%= userId %> (변경 불가)</td></tr>
            <tr>
                <th>이름</th>
                <td><input type="text" name="user_nm" value="<%= userNm %>" required></td>
            </tr>
            <tr>
                <th>전화번호</th>
                <td><input type="text" name="user_phone" value="<%= userPhone %>"></td>
            </tr>
            <tr>
                <th>나이</th>
                <td><input type="number" name="user_age" value="<%= userAge %>" min="1" max="120"></td>
            </tr>
            <tr>
                <th>새 비밀번호</th>
                <td><input type="password" name="user_pw" placeholder="변경 시에만 입력"></td>
            </tr>
        </table>
        <div class="btn-area">
            <button type="submit">수정 완료</button>
            <a href="user_page.jsp"><button type="button">취소</button></a>
        </div>
    </form>
</div>
</body>
</html>
