-- 2-1
CREATE TABLE ORDERS (
       ORDER_ID      NUMBER(12,0),
       ORDER_DATE    DATE,
       ORDER_MODE    VARCHAR2(8 BYTE),
       CUSTOMER_ID   NUMBER(6,0),
       ORDER_STATUS  NUMBER(2,0),
       ORDER_TOTAL   NUMBER(8,2) DEFAULT 0,
       SALES_REP_ID  NUMBER(6,0),
       PROMOTION_ID  NUMBER(6,0),
       CONSTRAINT PK_ORDER PRIMARY KEY (ORDER_ID),
       CONSTRAINT CK_ORDER_MODE CHECK (ORDER_MODE IN ('direct','online'))
);

SELECT column_name, data_type, data_length, data_precision, data_scale, data_default
  FROM user_tab_columns
 WHERE table_name = 'ORDERS'
 ORDER BY column_id;


-- 2-2
CREATE TABLE ORDER_ITEMS (
       ORDER_ID      NUMBER(12,0),
       LINE_ITEM_ID  NUMBER(3,0),
       PRODUCT_ID    NUMBER(3,0),
       UNIT_PRICE    NUMBER(8,2) DEFAULT 0,
       QUANTITY      NUMBER(8,0) DEFAULT 0,
       CONSTRAINT PK_ORDER_ITEMS PRIMARY KEY (ORDER_ID, LINE_ITEM_ID)
);

SELECT column_name, data_type, data_length, data_precision, data_scale, data_default
  FROM user_tab_columns
 WHERE table_name = 'ORDER_ITEMS'
 ORDER BY column_id;


-- 2-3
CREATE TABLE PROMOTIONS (
       PROMO_ID    NUMBER(6,0),
       PROMO_NAME  VARCHAR2(20),
       CONSTRAINT PK_PROMOTIONS PRIMARY KEY (PROMO_ID)
);

SELECT column_name, data_type, data_length, data_precision, data_scale
  FROM user_tab_columns
 WHERE table_name = 'PROMOTIONS'
 ORDER BY column_id;


-- 2-4
-- FLOAT의 126은 이진수 자릿수라서 NUMBER랑 비교하려면 십진수 자릿수로 바꿔야 한다.
-- 10을 0.30103제곱하면 2가 되므로(log10(2) = 0.30103) 이진수 한 자리는 십진수로 약 0.30103자리이다.
-- 그래서 126에 0.30103을 곱하면 약 38자리가 나온다.
SELECT LOG(10, 2), 126 * 0.30103
  FROM DUAL;


-- 2-5
CREATE SEQUENCE ORDERS_SEQ
MINVALUE 1
MAXVALUE 99999999
INCREMENT BY 1
START WITH 1000
NOCACHE
NOORDER
NOCYCLE;

SELECT sequence_name, min_value, max_value, increment_by, last_number
  FROM user_sequences
 WHERE sequence_name = 'ORDERS_SEQ';
