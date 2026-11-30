-- 4-1
SELECT employee_id,
       '(02)' || SUBSTR(phone_number, 5) AS phone_number
  FROM employees;


-- 4-2
SELECT employee_id AS 사원번호,
       emp_name AS 사원명,
       hire_date AS 입사일자,
       TRUNC(MONTHS_BETWEEN(SYSDATE, hire_date) / 12) AS 근속년수
  FROM employees
 WHERE TRUNC(MONTHS_BETWEEN(SYSDATE, hire_date) / 12) >= 10
 ORDER BY 3;


-- 4-3
SELECT cust_name, cust_main_phone_number,
       REPLACE(cust_main_phone_number, '-', '/') new_phone_number
  FROM customers;


-- 4-4
SELECT cust_name, cust_main_phone_number,
       TRANSLATE(cust_main_phone_number, '0123456789', 'acielsifke') new_phone_number
  FROM customers;


-- 4-5
SELECT cust_name,
       cust_year_of_birth,
       DECODE(TRUNC((TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth) / 10), 3, '30대',
                                                                           4, '40대',
                                                                           5, '50대',
                                                                           '기타') generation
  FROM customers;


-- 4-6
SELECT cust_name,
       cust_year_of_birth,
       CASE WHEN TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth BETWEEN  1 AND 19 THEN '10대'
            WHEN TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth BETWEEN 20 AND 29 THEN '20대'
            WHEN TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth BETWEEN 30 AND 39 THEN '30대'
            WHEN TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth BETWEEN 40 AND 49 THEN '40대'
            WHEN TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth BETWEEN 50 AND 59 THEN '50대'
            WHEN TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth BETWEEN 60 AND 69 THEN '60대'
            WHEN TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth BETWEEN 70 AND 79 THEN '70대'
            WHEN TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth BETWEEN 80 AND 89 THEN '80대'
            WHEN TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth BETWEEN 90 AND 99 THEN '90대'
            WHEN TO_CHAR(SYSDATE, 'YYYY') - cust_year_of_birth >= 100 THEN '100세 이상'
            ELSE '기타' END AS new_generation
  FROM customers;
