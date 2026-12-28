-- Учебная БД для уроков SQL (PostgreSQL).
-- Как запустить: см. lessons/00_setup_guide.md, раздел «Первый контейнер».
-- Выполняется один раз; можно перезапускать сколько угодно (таблицы пересоздаются).

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
    id   integer PRIMARY KEY,
    name text NOT NULL
);

CREATE TABLE employees (
    id            integer PRIMARY KEY,
    name          text NOT NULL,
    department_id integer REFERENCES departments(id),
    salary        integer NOT NULL,
    hire_date     date NOT NULL
);

INSERT INTO departments (id, name) VALUES
    (1, 'IT'),
    (2, 'Sales'),
    (3, 'Analytics'),
    (4, 'HR'),
    (5, 'Finance');

INSERT INTO employees (id, name, department_id, salary, hire_date) VALUES
    (1,  'Иван Петров',       1, 180000, '2022-03-14'),
    (2,  'Мария Смирнова',    1, 180000, '2021-11-01'),
    (3,  'Алексей Ковалёв',   1, 150000, '2023-05-20'),
    (4,  'Ольга Кузнецова',   1, 120000, '2020-01-15'),
    (5,  'Дмитрий Соколов',   2,  95000, '2022-07-01'),
    (6,  'Анна Попова',       2, 110000, '2021-02-10'),
    (7,  'Сергей Лебедев',    2, 110000, '2024-02-01'),
    (8,  'Екатерина Новикова',2,  70000, '2023-09-12'),
    (9,  'Андрей Морозов',    3, 140000, '2022-01-09'),
    (10, 'Наталья Волкова',   3, 160000, '2020-06-30'),
    (11, 'Игорь Алексеев',    3, 125000, '2021-08-17'),
    (12, 'Татьяна Фёдорова',  4,  60000, '2022-04-04'),
    (13, 'Павел Гусев',       4,  75000, '2023-01-23'),
    (14, 'Юлия Орлова',       5, 130000, '2019-10-10'),
    (15, 'Роман Белов',       5, 145000, '2020-12-01'),
    (16, 'Виктория Козлова',  5, 145000, '2024-03-03'),
    (17, 'Максим Тарасов',    1, 105000, '2024-06-01'),
    (18, 'Елена Захарова',    3, 140000, '2023-11-11'),
    (19, 'Кирилл Соловьёв',   2,  85000, '2020-03-08'),
    (20, 'Светлана Михайлова',4,  62000, '2024-07-07');

-- Проверка: должно быть 20 и 5
SELECT (SELECT COUNT(*) FROM employees)   AS employees_cnt,
       (SELECT COUNT(*) FROM departments) AS departments_cnt;
