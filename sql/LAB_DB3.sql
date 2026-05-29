DROP DATABASE IF EXISTS Lab_DB3;
CREATE DATABASE Lab_DB3;
GO
DROP TABLE IF EXISTS Employees;
-- 建表
USE Lab_DB3;
GO

CREATE TABLE Employees (
    emp_no     INT PRIMARY KEY,
    birth_date DATE,
    first_name VARCHAR(30),
    last_name  VARCHAR(30),
    gender     VARCHAR(1),
    hire_date  DATE
);
GO

-- 插入数据
INSERT INTO Employees VALUES (10001, '1983-09-02', 'Georgi',  'Facello',  'M', '2016-06-26');
INSERT INTO Employees VALUES (10002, '1984-06-02', 'Bezalel', 'Simmel',   'F', '2005-11-21');
INSERT INTO Employees VALUES (10005, '1985-01-21', 'Kyoichi', 'Maliniak', 'M', '2019-09-12');
INSERT INTO Employees VALUES (10006, '1983-04-20', 'Anneke',  'Preusig',  'F', '2019-06-02');

GO

--查询 first_name 排名为奇数的记录
SELECT first_name
FROM (
    SELECT
        first_name,
        ROW_NUMBER() OVER (ORDER BY first_name ASC) AS row_num
    FROM Employees
) AS ranked
WHERE row_num % 2 = 1;