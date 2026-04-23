-- =============================================================
-- 취약점 실습 환경 DB 초기화 스크립트
-- 대상 DB: testdb
-- 문자셋: utf8mb4
-- 주의: 실습 환경 전용. 운영 환경에 절대 사용하지 말 것.
-- =============================================================

CREATE DATABASE IF NOT EXISTS testdb
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE testdb;

-- -------------------------------------------------------------
-- 테이블 생성
-- -------------------------------------------------------------

DROP TABLE IF EXISTS user_db;
CREATE TABLE user_db (
    user_id    VARCHAR(50)  NOT NULL,
    user_pw    VARCHAR(100) NOT NULL,
    user_nm    VARCHAR(50)  NOT NULL,
    user_phone VARCHAR(20)  DEFAULT NULL,
    user_age   INT          DEFAULT NULL,
    user_auth  CHAR(1)      NOT NULL DEFAULT 'U' COMMENT 'A=관리자, U=일반사용자',
    PRIMARY KEY (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS board;
CREATE TABLE board (
    no      INT          NOT NULL AUTO_INCREMENT,
    title   VARCHAR(200) NOT NULL,
    user    VARCHAR(50)  NOT NULL,
    regDate DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    file    VARCHAR(200) DEFAULT NULL,
    count   INT          NOT NULL DEFAULT 0,
    content TEXT         DEFAULT NULL,
    passwd  VARCHAR(100) DEFAULT NULL,
    PRIMARY KEY (no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS notice;
CREATE TABLE notice (
    no      INT          NOT NULL AUTO_INCREMENT,
    title   VARCHAR(200) NOT NULL,
    user    VARCHAR(50)  NOT NULL,
    regDate DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    file    VARCHAR(200) DEFAULT NULL,
    count   INT          NOT NULL DEFAULT 0,
    content TEXT         DEFAULT NULL,
    passwd  VARCHAR(100) DEFAULT NULL,
    PRIMARY KEY (no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS join_db;
CREATE TABLE join_db (
    join_id    VARCHAR(50)  NOT NULL,
    join_pw    VARCHAR(100) NOT NULL,
    join_nm    VARCHAR(50)  NOT NULL,
    join_phone VARCHAR(20)  DEFAULT NULL,
    join_age   INT          DEFAULT NULL,
    PRIMARY KEY (join_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- 초기 계정 데이터
-- 주의: 비밀번호 평문 저장 — 실습용 취약점 (Insecure Password Storage)
-- -------------------------------------------------------------

INSERT INTO user_db (user_id, user_pw, user_nm, user_phone, user_age, user_auth)
VALUES
    ('admin', 'admin1234', '관리자',     '010-0000-0000', 30, 'A'),
    ('user1', 'user1234',  '테스트유저1', '010-1111-1111', 25, 'U'),
    ('user2', 'user1234',  '테스트유저2', '010-2222-2222', 22, 'U');
