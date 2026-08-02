CREATE DATABASE pizzasales_project;
USE pizzasales_project;
select * from pizzas;
select * from pizza_types;
create table orders(
order_id int not null,
order_date date not null,
order_time time not null,
primary key(order_id ));
select * from orders;

create table order_details(
order_details_id int not null,
order_id int not null,
pizza_id text not null,
quantity int not null,
primary key(order_details_id));
select * from order_details;

-- Basic(Count and DISTINCT Questions)
-- 1.Retrieve the total number of orders placed.
SELECT COUNT(order_id)
as total_orders
FROM orders;

-- 2.Display all pizza categories
SELECT DISTINCT category
FROM pizza_types;

-- Aggregate Functions
-- 3.Find total quantity of pizzas sold.
SELECT SUM(quantity) 
AS total_pizzas_sold
FROM order_details;

-- 4. Find average pizza price.
SELECT AVG(price) 
AS average_price
FROM pizzas;

-- 5. Join relevant tables to find 
-- the category-wise distribution of pizzas.
SELECT 
    category, COUNT(name)
FROM
    pizza_types
GROUP BY category;


--  Basic JOIN QUESTIONS
-- 6.Calculate the total revenue generated from pizza sales.
SELECT 
    ROUND(SUM(order_details.quantity * pizzas.price),
            2) AS total_revenue
FROM
    order_details
        JOIN
    pizzas ON pizzas.pizza_id = order_details.pizza_id;
    
-- 7.Identify the highest-priced pizza.
SELECT 
    pizza_types.name, pizzas.price
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
ORDER BY pizzas.price DESC
LIMIT 1;

-- 8.Identify the most common pizza size ordered.
SELECT 
    pizzas.size, COUNT(order_details.order_details_id) AS order_count
FROM
    pizzas
        JOIN
    order_details ON pizzas.pizza_id = order_details.pizza_id
GROUP BY pizzas.size 
ORDER BY order_count DESC;

-- 9.List the top 5 most ordered pizza types 
-- along with their quantities.
SELECT 
    pizza_types.name, SUM(order_details.quantity) AS quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY quantity DESC
LIMIT 5;

-- INTERMEDIATES QUESTIONS:
-- 10.Join the necessary tables to find 
-- the total quantity of each pizza category ordered.
SELECT 
    pizza_types.category,
    SUM(order_details.quantity) AS quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category
ORDER BY quantity DESC;

-- 11.Determine the distribution of orders by hour of the day.
SELECT 
    HOUR(order_time) AS hour, COUNT(order_id) AS order_count
FROM
    orders
GROUP BY HOUR(order_time);

-- 12.Group the orders by date and 
-- calculate the average number of pizzas ordered per day.
SELECT 
    ROUND(AVG(quantity), 0) as average_pizza_ordered_per_day
FROM
    (SELECT 
        orders.order_date, SUM(order_details.quantity) AS quantity
    FROM
        orders
    JOIN order_details ON orders.order_id = order_details.order_id
    GROUP BY orders.order_date) AS order_quantity;
    -- 13.Determine the top 3 most ordered pizza types based on revenue.
SELECT 
    pizza_types.name,
    SUM(order_details.quantity * pizzas.price) AS revenue
FROM
    pizza_types
        JOIN
    pizzas ON pizzas.pizza_type_id = pizza_types.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY revenue DESC
LIMIT 3;

-- Advanced Questions:
-- 15.Calculate the percentage contribution 
-- of each pizza type to total revenue.
select pizza_types.category,
(sum(order_details.quantity * pizzas.price)  / ( SELECT 
    ROUND(SUM(order_details.quantity * pizzas.price),
            2) AS total_revenue FROM order_details
    JOIN
    pizzas ON pizzas.pizza_id = order_details.pizza_id))*100 as revenue
    from pizza_types join pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id
join order_details
on order_details.pizza_id = pizzas.pizza_id
group by pizza_types.category order by revenue desc;

-- 16. Analyze the cumulative revenue generated over time.

select order_date,
sum(revenue) over (order by order_date) as cumalitive_revenue
from
(select orders.order_date,
sum(order_details.quantity * pizzas.price) as revenue
from order_details join pizzas
on order_details.pizza_id = pizzas.pizza_id
join orders
on orders.order_id = order_details.order_id
group by orders.order_date) as sales;

-- 17. Determine the top 3 most ordered pizza types based on revenue for each pizza category.

select name, revenue from
(select category,name,revenue,
rank() over(partition by category order by revenue desc) as rn
from
(select pizza_types.category,pizza_types.name,
sum((order_details.quantity) * pizzas.price) as revenue
from pizza_types join pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id
join order_details
on order_details.pizza_id = pizzas.pizza_id
group by pizza_types.category, pizza_types.name) as a) as b
where rn < 3;













    



