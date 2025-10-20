-- setup
use role sysadmin;
create database frostyfriday;
create schema week74;

-- data
create or replace table demo_1 (
    BIRTHDATE varchar
    )
as select * from values
      ('22/09/1968')
      , ('1968-09-22')
      , ('27/08/1985')
      , ('30/07/1967')
      , ('1985-08-27')
;

create or replace table demo_2 (
  USER varchar
  ,BIRTHDATE varchar
  ,CITY varchar
  )
  as select * from values
      ('John','08/09/1968','Utah')
      , ('Jane','09-22-1968','NY')
      , ('George','03/08/1985','Goettingen')
      , ('Sabrina','01/07/1967','Paris')
      , ('Rebekah','08.27.1985','Richmond')
      , ('Connie','07/01/2024','Sydney')
      , ('みこと', 'H9.2.11','東京')
  ;


-- answer for table demo_1
select
    BIRTHDATE
    ,coalesce(
        try_to_date(BIRTHDATE,'dd/mm/yyyy') --> cast出来ない場合はnullになる
        ,try_to_date(BIRTHDATE,'yyyy-mm-dd')
    ) as BIRTHDATE_CONVERTED
from demo_1;




-- additional challenge for demo_2
select
        *
        ,AI_COMPLETE(
            'claude-4-sonnet',
            CONCAT('<location>', city ,'</location>でよく使われている日付フォーマットで、<date>', birthdate ,'</date>をYYYY-MM-DD形式に変換してください。出力は変換後の日付のみにしてください。')
        ) as BIRTHDATE_CONVERTED
    from demo_2;
