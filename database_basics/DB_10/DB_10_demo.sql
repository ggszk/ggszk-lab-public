-- データベースの基礎 第10回 トランザクション：実演用 SQL（PostgreSQL 18 で確認）
-- pgAdmin のクエリツールで，【準備】を実行したあと，実演1〜3 を 1文ずつ（または区切りごとに）選択して実行する
-- 残高の単位は万円．何度でもやり直せる（【準備】を実行し直せば最初の状態に戻る）

-- 【準備】口座の表を作る ------------------------------------------------------
DROP TABLE IF EXISTS 口座;
CREATE TABLE 口座 (
    口座番号 CHAR(4) PRIMARY KEY,
    名義     VARCHAR(20) NOT NULL,
    残高     INTEGER NOT NULL CHECK (残高 >= 0)   -- 一貫性制約：残高は 0 以上
);
INSERT INTO 口座 VALUES ('0001', 'A', 300), ('0002', 'B', 400);
SELECT * FROM 口座 ORDER BY 口座番号;   -- A 300，B 400

-- 【実演1】コミット：A から B へ 100万円を送金する ------------------------------
BEGIN;
SELECT 残高 FROM 口座 WHERE 口座番号 = '0001';                 -- 300（100 以上なので送金できる）
UPDATE 口座 SET 残高 = 残高 - 100 WHERE 口座番号 = '0001';
UPDATE 口座 SET 残高 = 残高 + 100 WHERE 口座番号 = '0002';
COMMIT;
SELECT * FROM 口座 ORDER BY 口座番号;   -- A 200，B 500（確定した）

-- 【実演2】ロールバック：途中まで実行して，なかったことにする --------------------
BEGIN;
UPDATE 口座 SET 残高 = 残高 - 100 WHERE 口座番号 = '0001';
SELECT * FROM 口座 ORDER BY 口座番号;   -- A 100，B 500（トランザクションの中では減って見える．合計が 100 足りない）
ROLLBACK;
SELECT * FROM 口座 ORDER BY 口座番号;   -- A 200，B 500（実演1 のあとの状態に戻った）

-- 【実演3】DBMS によるアボート：制約に違反すると，トランザクション全体が取り消される ----
BEGIN;
UPDATE 口座 SET 残高 = 残高 + 300 WHERE 口座番号 = '0002';     -- B に先に 300 を足す（B 800）
UPDATE 口座 SET 残高 = 残高 - 300 WHERE 口座番号 = '0001';     -- エラー：A は 200 しかない（残高 >= 0 に違反）
SELECT * FROM 口座;                                            -- エラー：トランザクションはアボートされた状態
COMMIT;                                                        -- COMMIT と書いても，結果は ROLLBACK になる
SELECT * FROM 口座 ORDER BY 口座番号;   -- A 200，B 500（B に足した 300 も取り消された）
