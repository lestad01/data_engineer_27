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





-- A3. Сотрудники, зарплата которых выше средней по их отделу.
SELECT e.id, e.name, e.salary
FROM employees e
WHERE e.salary > (SELECT AVG(e2.salary) FROM employees e2
                  WHERE e2.department_id = e.department_id)
order by 3 desc, 1;

--A4. Для каждого сотрудника: имя, отдел, зарплата 
-- и ранг зарплаты внутри отдела по убыванию (одинаковые зарплаты → одинаковый ранг).
select 
	    e."name",
	    d."name"   as department_name,
	    e.salary,
	    rank() over(partition by e.department_id order by e.salary desc) as salary_rank
   from study.public.employees e 
   join study.public.departments d 
     on e.department_id = d.id
  order 
     by department_name, salary_rank
 ;

-- A5. Для каждого отдела — сотрудник(и) с максимальной зарплатой + дата найма. 
-- Плюс: отделы, где таких сотрудников несколько.
WITH ranked AS (
    SELECT e.*, RANK() OVER (PARTITION BY e.department_id ORDER BY e.salary DESC) AS rnk
    FROM employees e
)
SELECT d.name AS department, r.name, r.salary, r.hire_date
  FROM ranked r
  JOIN departments d 
    ON d.id = r.department_id
 WHERE r.rnk = 1
 ORDER 
    BY d.name, r.name;
-------------------------------

with ranked as (
select e.*, d.name as departmnet_name,
	   rank() over (partition by e.department_id order by e.salary desc) as salary_rank
  from study.public.employees e
  join study.public.departments d 
    on e.department_id = d.id 
)
select 
	   department_id,departmnet_name,  count(*) as CNT
  from ranked r 
 where r.salary_rank = 1
 group 
    by department_id, departmnet_name
 having count(*) > 1;

SELECT name, hire_date, salary,
       SUM(salary) OVER (
           PARTITION BY department_id
           ORDER BY hire_date, id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total
FROM employees;


SELECT name, hire_date,
       LAG(hire_date) OVER (PARTITION BY department_id ORDER BY hire_date) AS prev_hire,
       LEAD(name)     OVER (PARTITION BY department_id ORDER BY hire_date) AS next_person
FROM employees;


/* 1. Отклонение от средней. 
Для каждого сотрудника: имя, отдел, зарплата, средняя по отделу (округли до 2 знаков) и salary − средняя как diff.
*/
select
        e."name"		     as employee_name,
        d.name   		     as department_name,
        ROUND(AVG(e.salary) over (partition by e.department_id), 2)  as avg_salary_department,
        e.salary - AVG(e.salary) over (partition by e.department_id) as diff
   from study.public.employees e 
   join study.public.departments d 
     on e.department_id = d.id
  order 
     by e.department_id, diff desc;

/*2. Топ-2 в отделе. 
 Выведи сотрудников из топ-2 по зарплате в своём отделе двумя способами: через ROW_NUMBER() ≤ 2 и через RANK() ≤ 2. 
 Если результаты различаются — объясни, почему (посмотри на дубли зарплат).
*/
with ranked as (
select
       e.name,
       e.department_id,
       e.salary,
       RANK() over (partition by e.department_id order by e.salary desc, e.id) as rnk
  from study.public.employees e
)
select
	   name,
	   department_id,
	   salary,
	   rnk
  from ranked
 where rnk <= 2
 order 
    by department_id, salary desc;


with ranked as (
select
       e.name,
       e.department_id,
       e.salary,
       ROW_NUMBER() over (partition by e.department_id order by e.salary desc) as rank
  from study.public.employees e
)
select
	   name,
	   department_id,
	   salary,
	   rank
  from ranked
 where rank <= 2
 order 
    by department_id, salary desc;


-- Результаты различаются потому что у оператора RANK() присваивается одинаковый ранг у всех совпадающих зарплат у ROW_NUMBER() дубликаты получают разные номера

/*3. Нарастающий итог. 
  В каждом отделе посчитай сумму зарплат сотрудников, нанятых до текущего включительно. Порядок: hire_date, при равенстве — id. Выведи имя, hire_date, running_total.
*/
select
       e.name,
       e.hire_date,
	   sum(e.salary) over (partition by e.department_id
                    order by e.hire_date, e.id
                    rows between unbounded preceding and current row)   
   from study.public.employees e
  order by hire_date, id;

/*4. LAG/LEAD. 
 Для каждого сотрудника — дата найма предыдущего сотрудника в его отделе (по hire_date; у первого — NULL) и имя следующего сотрудника.
*/
select
       e.name,
       e.hire_date,
       e.department_id,
	   LAG(e.hire_date) OVER (PARTITION BY e.department_id ORDER BY hire_date) AS prev_hire,
	   LEAD(e.name)     OVER (PARTITION BY e.department_id ORDER BY hire_date) AS next_name 
  from study.public.employees e
  order
     by e.department_id,e.hire_date;


/*5. Размах зарплат. 
Отделы, где MAX(salary) − MIN(salary) > 100 000: название, размах. Можно окнами, можно GROUP BY — выбери сам(а) и объясни выбор.
*/
SELECT d.name AS department_name,
       MAX(e.salary) - MIN(e.salary) AS salary_range
FROM employees e
JOIN departments d ON d.id = e.department_id
GROUP BY d.id, d.name
HAVING MAX(e.salary) - MIN(e.salary) > 30000   -- 100000 на наших данных не проходит
ORDER BY salary_range DESC;



/*6. Дубли в отделе. 
  Найди сотрудников, чья зарплата встречается в отделе больше одного раза (COUNT(*) OVER (PARTITION BY department_id, salary) > 1). Помни: фильтр после окна — только через CTE/подзапрос.
*/

WITH counted_salaries AS (
    SELECT 
        id,
        name,
        department_id,
        salary,
        COUNT(*) OVER (PARTITION BY department_id, salary) AS salary_count
    FROM employees
)
SELECT 
    id,
    name,
    department_id,
    salary,
    salary_count
FROM counted_salaries
WHERE salary_count > 1
ORDER BY department_id, salary, id;


/*7. Отделы с несколькими максимумами. 
 Для каждого отдела посчитай, сколько сотрудников делят максимальную зарплату (отделы, где максимум один, тоже включи). Выведи department_id и число.
 */
with ranked as (
select 
	   e.department_id,
	   e.salary,
	   d.name,
	   rank() over (partition by e.department_id order by e.salary desc) as rnk
  from employees e
  join departments d
    on e.department_id = d.id
)
select 
      department_id, 
      name,
      count(*) filter (where RNK = 1) as employees_with_max_salary
  from ranked
  group by department_id, name
  order by department_id;

  