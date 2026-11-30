SET SERVEROUTPUT ON

-- 9-1
DECLARE
   vn_base_num NUMBER := 3;
BEGIN
   FOR i IN REVERSE 9..1
   LOOP
      DBMS_OUTPUT.PUT_LINE (vn_base_num || '*' || i || '= ' || vn_base_num * i);
   END LOOP;
END;
/


-- 9-2
CREATE OR REPLACE FUNCTION my_initcap ( ps_string VARCHAR2 )
   RETURN VARCHAR2
IS
   vn_pos1   NUMBER := 1;
   vs_temp   VARCHAR2(100) := ps_string;
   vs_return VARCHAR2(80);
   vn_len    NUMBER;
BEGIN

   WHILE vn_pos1 <> 0
   LOOP
       vn_pos1 := INSTR(vs_temp, ' ');
       vn_len  := LENGTH(vs_temp);

       IF vn_pos1 = 0 THEN
          vs_return := vs_return || UPPER(SUBSTR(vs_temp, 1, 1)) || LOWER(SUBSTR(vs_temp, 2, vn_len - 1));
       ELSE
          vs_return := vs_return || UPPER(SUBSTR(vs_temp, 1, 1)) || LOWER(SUBSTR(vs_temp, 2, vn_pos1 - 2)) || ' ';
       END IF;

       vs_temp := SUBSTR(vs_temp, vn_pos1 + 1, vn_len - vn_pos1);

   END LOOP;

   RETURN vs_return;
END;
/

SELECT my_initcap('hello oracle WORLD') AS my_initcap,
       INITCAP('hello oracle WORLD') AS initcap
  FROM DUAL;


-- 9-3
CREATE OR REPLACE FUNCTION my_last_day ( p_input_date VARCHAR2 )
   RETURN VARCHAR2
IS
   vs_input_date  VARCHAR2(10) := p_input_date;
   vs_temp_year   VARCHAR2(4);
   vs_temp_month  VARCHAR2(2);
   vs_return_date VARCHAR2(50);
BEGIN

   vs_input_date := REPLACE(vs_input_date, '-', '');

   IF LENGTH(vs_input_date) <> 8 THEN
      vs_return_date := '입력일자 오류';
   ELSE
      vs_temp_year  := SUBSTR(vs_input_date, 1, 4);
      vs_temp_month := SUBSTR(vs_input_date, 5, 2);

      IF vs_temp_month = '12' THEN
         vs_temp_year  := TO_CHAR(TO_NUMBER(vs_temp_year) + 1);
         vs_temp_month := '01';
      ELSE
         vs_temp_month := TRIM(TO_CHAR(TO_NUMBER(vs_temp_month) + 1, '00'));
      END IF;

      vs_return_date := TO_CHAR(TO_DATE(vs_temp_year || vs_temp_month || '01', 'YYYY-MM-DD') - 1, 'YYYYMMDD');
   END IF;

   RETURN vs_return_date;

END;
/

SELECT my_last_day('20240210') AS day1,
       my_last_day('2026-11-30') AS day2,
       my_last_day('2026-12-05') AS day3
  FROM DUAL;


-- 9-4
CREATE TABLE ch09_dept (
       DEPARTMENT_ID    NUMBER,
       DEPARTMENT_NAME  VARCHAR2(100),
       LEVELS           NUMBER );

CREATE OR REPLACE PROCEDURE my_hier_dept_proc
IS
BEGIN

   DELETE ch09_dept;

   INSERT INTO ch09_dept
   SELECT department_id, LPAD(' ', 3 * (LEVEL-1)) || department_name, LEVEL
     FROM departments
    START WITH parent_id IS NULL
  CONNECT BY PRIOR department_id = parent_id;

   COMMIT;

END;
/

EXEC my_hier_dept_proc;

SELECT *
  FROM ch09_dept;


-- 9-5
CREATE OR REPLACE PROCEDURE my_new_job_proc2
          ( p_job_id    IN JOBS.JOB_ID%TYPE,
            p_job_title IN JOBS.JOB_TITLE%TYPE,
            p_min_sal   IN JOBS.MIN_SALARY%TYPE,
            p_max_sal   IN JOBS.MAX_SALARY%TYPE )
IS
BEGIN

   MERGE INTO jobs a
   USING ( SELECT p_job_id AS job_id
             FROM DUAL ) b
      ON ( a.job_id = b.job_id )
    WHEN MATCHED THEN
      UPDATE SET a.job_title   = p_job_title,
                 a.min_salary  = p_min_sal,
                 a.max_salary  = p_max_sal,
                 a.update_date = SYSDATE
    WHEN NOT MATCHED THEN
      INSERT ( a.job_id, a.job_title, a.min_salary, a.max_salary, a.create_date, a.update_date )
      VALUES ( p_job_id, p_job_title, p_min_sal, p_max_sal, SYSDATE, SYSDATE );

   COMMIT;

END;
/

EXEC my_new_job_proc2('SM_JOB1', 'Sample JOB1', 1000, 5000);

EXEC my_new_job_proc2('SM_JOB1', 'Sample JOB1', 2000, 6000);

SELECT job_id, job_title, min_salary, max_salary, create_date, update_date
  FROM jobs
 WHERE job_id = 'SM_JOB1';


-- 9-6
CREATE TABLE ch09_departments AS
SELECT DEPARTMENT_ID, DEPARTMENT_NAME, PARENT_ID
  FROM DEPARTMENTS;

CREATE OR REPLACE PROCEDURE my_dept_manage_proc
          ( p_department_id    IN ch09_departments.DEPARTMENT_ID%TYPE,
            p_department_name  IN ch09_departments.DEPARTMENT_NAME%TYPE,
            p_parent_id        IN ch09_departments.PARENT_ID%TYPE,
            p_flag             IN VARCHAR2 )
IS
  vn_cnt1 NUMBER := 0;
  vn_cnt2 NUMBER := 0;
BEGIN

   IF UPPER(p_flag) = 'UPSERT' THEN

      MERGE INTO ch09_departments a
      USING ( SELECT p_department_id AS department_id
                FROM DUAL ) b
         ON ( a.department_id = b.department_id )
       WHEN MATCHED THEN
         UPDATE SET a.department_name = p_department_name,
                    a.parent_id       = p_parent_id
       WHEN NOT MATCHED THEN
         INSERT ( a.department_id, a.department_name, a.parent_id )
         VALUES ( p_department_id, p_department_name, p_parent_id );

   ELSIF UPPER(p_flag) = 'DELETE' THEN

      SELECT COUNT(*)
        INTO vn_cnt1
        FROM ch09_departments
       WHERE department_id = p_department_id;

      IF vn_cnt1 = 0 THEN
         DBMS_OUTPUT.PUT_LINE('해당 부서가 없어 삭제할 수 없습니다');
         RETURN;
      END IF;

      SELECT COUNT(*)
        INTO vn_cnt2
        FROM employees
       WHERE department_id = p_department_id;

      IF vn_cnt2 > 0 THEN
         DBMS_OUTPUT.PUT_LINE('해당 부서에 속한 사원이 존재하므로 삭제할 수 없습니다');
         RETURN;
      END IF;

      DELETE ch09_departments
       WHERE department_id = p_department_id;

   END IF;

   COMMIT;

END;
/

EXEC my_dept_manage_proc(280, '신규부서', 10, 'upsert');

SELECT *
  FROM ch09_departments
 WHERE department_id IN (50, 280);

EXEC my_dept_manage_proc(280, NULL, NULL, 'delete');

EXEC my_dept_manage_proc(50, NULL, NULL, 'delete');

SELECT *
  FROM ch09_departments
 WHERE department_id IN (50, 280);
