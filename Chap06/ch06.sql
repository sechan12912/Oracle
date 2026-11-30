-- 6-1
SELECT a.employee_id AS 사번,
       a.emp_name AS 사원명,
       d.job_title AS job명칭,
       b.start_date AS job시작일자,
       b.end_date AS job종료일자,
       c.department_name AS job수행부서명
  FROM employees a,
       job_history b,
       departments c,
       jobs d
 WHERE a.employee_id   = b.employee_id
   AND b.department_id = c.department_id
   AND b.job_id        = d.job_id
   AND a.employee_id = 101;


-- 6-2
-- 외부 조인에서 (+)는 데이터가 없는 쪽 테이블에만 붙여야 한다.
-- 그런데 첫 번째 조건은 job_history에, 두 번째 조건은 employees에 (+)를 붙여서
-- 두 테이블이 서로 외부 조인을 하는 모양이 되어 오류가 난다.
-- 두 번째 조건을 a.department_id = b.department_id(+)로 고치면 된다.


-- 6-3
-- 오라클은 IN 절의 값들을 OR 조건으로 바꿔서 처리하는데, 외부 조인에서는 (+)를 OR와 같이 쓸 수 없다.
-- 값이 한 개이면 department_id IN (10)이 department_id = 10과 같아져서 OR가 생기지 않으므로 (+)를 쓸 수 있다.


-- 6-4
SELECT a.department_id, a.department_name
  FROM departments a
 INNER JOIN employees b
    ON (a.department_id = b.department_id)
 WHERE b.salary > 3000
 ORDER BY a.department_name;


-- 6-5
SELECT a.department_id, a.department_name
  FROM departments a
 WHERE a.department_id IN (SELECT department_id
                             FROM job_history);


-- 6-6
SELECT emp.years,
       emp.employee_id,
       emp2.emp_name,
       emp.amount_sold
  FROM ( SELECT SUBSTR(a.sales_month, 1, 4) AS years,
                a.employee_id,
                SUM(a.amount_sold) AS amount_sold
           FROM sales a,
                customers b,
                countries c
          WHERE a.cust_id = b.cust_id
            AND b.country_id = c.country_id
            AND c.country_name = 'Italy'
          GROUP BY SUBSTR(a.sales_month, 1, 4), a.employee_id
       ) emp,
       ( SELECT years,
                MAX(amount_sold) AS max_sold,
                MIN(amount_sold) AS min_sold
           FROM ( SELECT SUBSTR(a.sales_month, 1, 4) AS years,
                         a.employee_id,
                         SUM(a.amount_sold) AS amount_sold
                    FROM sales a,
                         customers b,
                         countries c
                   WHERE a.cust_id = b.cust_id
                     AND b.country_id = c.country_id
                     AND c.country_name = 'Italy'
                   GROUP BY SUBSTR(a.sales_month, 1, 4), a.employee_id
                ) k
          GROUP BY years
       ) sale,
       employees emp2
 WHERE emp.years = sale.years
   AND (emp.amount_sold = sale.max_sold OR emp.amount_sold = sale.min_sold)
   AND emp.employee_id = emp2.employee_id
 ORDER BY years;
