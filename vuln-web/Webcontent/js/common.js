/* 취약점 실습 환경 공통 스크립트 */

// 폼 제출 전 필수 항목 확인
function validateJoin() {
    var id  = document.getElementById('join_id');
    var msg = document.getElementById('id_msg');
    if (!id || !id.value.trim()) {
        alert('아이디를 입력해 주세요.');
        return false;
    }
    if (msg && msg.innerText !== '사용 가능한 아이디입니다.') {
        alert('아이디 중복 확인을 먼저 해주세요.');
        return false;
    }
    return true;
}

// 삭제 확인
function confirmDelete(msg) {
    return confirm(msg || '삭제하시겠습니까?');
}
