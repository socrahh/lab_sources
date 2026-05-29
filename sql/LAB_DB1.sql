DROP DATABASE IF EXISTS Lab_DB1;
CREATE DATABASE Lab_DB1;
GO

USE Lab_DB1;
GO

DROP TABLE IF EXISTS Employee; 
DROP TABLE IF EXISTS Department;

--建表
CREATE TABLE Department (
    id   INT PRIMARY KEY,
    name VARCHAR(50)
);

CREATE TABLE Employee (
    id           INT PRIMARY KEY,
    name         VARCHAR(50),
    salary       INT,
    departmentId INT,

);
--插入数据
USE Lab_DB1;
GO

INSERT INTO Department (id, name) VALUES (1, 'IT');
INSERT INTO Department (id, name) VALUES (2, 'Sales');

INSERT INTO Employee (id, name, salary, departmentId) VALUES (1, 'Joe',   70000, 1);
INSERT INTO Employee (id, name, salary, departmentId) VALUES (2, 'Jim',   90000, 1);
INSERT INTO Employee (id, name, salary, departmentId) VALUES (3, 'Henry', 80000, 2);
INSERT INTO Employee (id, name, salary, departmentId) VALUES (4, 'Sam',   60000, 2);
INSERT INTO Employee (id, name, salary, departmentId) VALUES (5, 'Max',   90000, 1);




--查询薪资最高的员工
USE Lab_DB1;
GO

SELECT
    d.name   AS Department,
    e.name   AS Employee,
    e.salary AS Salary
FROM Employee e
INNER JOIN Department d ON e.departmentId = d.id
WHERE e.salary = (
    SELECT MAX(salary)
    FROM Employee e2
    WHERE e2.departmentId = e.departmentId
);