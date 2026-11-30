-- 14-1
-- 트랜잭션 GTT는 COMMIT을 하면 넣어 둔 데이터가 모두 사라진다.
-- 세션 GTT는 COMMIT을 해도 데이터가 남아 있고, 세션이 끝나면 사라진다.


-- 14-2
-- 여러 단계로 데이터를 가공할 때 중간 결과를 잠깐 담아 두고, 작업이 끝나 COMMIT하면 필요 없어지는 경우에 쓰면 좋다.
-- COMMIT하면 알아서 비워지므로 따로 지우지 않아도 되고, 다른 세션의 데이터와 섞이지도 않는다.


-- 14-3
-- 일반 테이블 함수는 데이터를 컬렉션에 모두 담은 다음 한 번에 반환하지만,
-- 파이프라인 테이블 함수는 PIPE ROW로 한 건씩 바로 반환하므로 응답이 빠르고 메모리도 적게 쓴다.
-- 그래서 처리할 데이터가 많을 때나, 전체 처리가 끝나기 전에 앞부분 결과부터 빨리 보여 줘야 할 때 쓰면 좋다.


-- 14-4
SELECT *
  FROM ( SELECT region, gubun, loan_jan_amt
           FROM kor_loan_status
          WHERE period LIKE '2013%'
            AND region IN ('서울', '부산', '인천', '광주', '대전', '대구', '울산')
       )
 PIVOT ( SUM(loan_jan_amt)
         FOR region IN ('서울' AS 서울, '부산' AS 부산, '인천' AS 인천, '광주' AS 광주,
                        '대전' AS 대전, '대구' AS 대구, '울산' AS 울산)
       )
 ORDER BY gubun DESC;
