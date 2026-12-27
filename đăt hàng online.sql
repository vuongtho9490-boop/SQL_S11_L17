create database DatHangOnline;
use DatHangOnline;
create table products(
product_id int primary key auto_increment,
product_name varchar(100) not null,
price decimal(15,2) not null,
stock int not null default 0
);
create table orders(
order_id int primary key auto_increment,
product_id int not null,
quantity int not null,
total_price decimal(15,2) not null,
order_date datetime default current_timestamp,
foreign key (product_id) references products(product_id)
);
insert into products(product_name,price,stock) values
            ('laptop Gaming',20000000.00,10);
delimiter //
create procedure place_order(
in p_product_id int,
in p_quantity int
)
begin
declare v_price decimal(15,2);
declare v_stock int;
declare v_total_price decimal(15,2);
declare exit handler for sqlexception
begin
rollback;
select 'đặt hàng thất bại'as message;
end ;
start transaction;
select price,stock into v_price,v_stock from products
where product_id = p_product_id for update;
if v_stock is null then 
rollback;
select 'đặt hàng thất bại' as message;
elseif v_stock < p_quantity or p_quantity <= 0 then 
rollback;
else 
set v_total_price = v_price*p_quantity;
update products
set stock = stock - p_quantity where product_id = p_product_id;
insert into orders(product_id,quantity,total_price)
values(p_product_id,p_quantity,v_total_price);
commit;
select 'đặt hàng thành công' as message;
end if ;
end //
delimiter ;
call place_order(1,15);
select*from products;
select*from orders;

alter table orders
add column status enum('Pending', 'Completed', 'Cancelled') default 'Completed';
set sql_safe_updates = 0;
update orders
set status = 'Completed' where status is null or status <> 'Completed';
delimiter //
create procedure cancel_order(
in p_order_id int
)
begin 
declare v_product_id int;
declare v_quantity int;
declare v_status varchar(20);
declare exit handler for sqlexception
begin
rollback;
select 'hủy đơn hàng thất bại'as message;
end ;
start transaction;
select product_id,quantity,status into v_product_id,v_quantity,v_status from orders
where order_id = p_order_id for update;
if v_status is null then
rollback;
select 'đơn hàng không tồn tại' as message;
elseif v_status ='Cancelled' then
rollback;
select 'đơn hàng đã hủy trước đó' as message;
else
update orders
set status = 'Cancelled'
where order_id = p_order_id;
update products
set stock = stock + v_quantity
where product_id = v_product_id;
commit;
select 'hủy đơn hàng thành công'as message;
end if;
end //
delimiter ;
call place_order(1,2);
select*from products;
select*from orders;
call cancel_order(1);
select*from products;
select*from orders;
call cancel_order(999);






