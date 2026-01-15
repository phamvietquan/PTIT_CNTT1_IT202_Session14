
-- 1. database & table setup

create database demo_transaction;
use demo_transaction;

create table users (
    user_id int auto_increment primary key,
    username varchar(50) not null,
    total_posts int default 0
);

create table posts (
    post_id int auto_increment primary key,
    user_id int,
    content text,
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(user_id)
);

insert into users (username, total_posts) values 
('nguyen_van_a', 0),
('le_thi_b', 0);

-- 2. stored procedure sp_create_post

drop procedure if exists sp_create_post;
delimiter $$

create procedure sp_create_post (
    in p_user_id int,
    in p_content text
)
begin
    declare v_error int default 0;
    
-- handler bắt mọi lỗi sql 
    declare continue handler for sqlexception
    begin
        set v_error = 1;
        rollback;
    end;
    
-- validation 
    if p_content is null or trim(p_content) = '' then
        signal sqlstate '45000'
        set message_text = 'noi dung bai viet khong duoc rong';
    end if;

-- transaction 
    start transaction;

        insert into posts (user_id, content)
        values (p_user_id, p_content);

        update users
        set total_posts = total_posts + 1
        where user_id = p_user_id;

-- nếu có lỗi thì rollback, không thì commit 
    if v_error = 1 then
        signal sqlstate '45000'
        set message_text = 'loi xay ra, giao dich da duoc rollback';
    else
        commit;
    end if;

end$$
delimiter ;

-- 3. testing

-- case 1: happy case 
call sp_create_post(1, 'bai viet dau tien cua nguyen van a');

-- kiểm tra kết quả
select * from posts;
select * from users;

-- case 2: error case (user_id khong ton tai)
call sp_create_post(9999, 'bai viet loi');

-- kiểm tra xem co du lieu rac hay khong
select * from posts;
select * from users;
