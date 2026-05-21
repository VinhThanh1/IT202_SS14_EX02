create database rikkeiclinicdb02;
use rikkeiclinicdb02;

create table patients (
    patient_id int primary key,
    full_name varchar(100)
);

create table departments (
    dept_id int primary key,
    dept_name varchar(100)
);

create table beds (
    bed_id int primary key,
    dept_id int,
    patient_id int default null,
    foreign key (dept_id) references departments(dept_id),
    foreign key (patient_id) references patients(patient_id)
);

insert into patients values(1, 'nguyen van an');

insert into departments values
(1, 'khoa ngoai'),
(2, 'khoa noi');

insert into beds values
(101, 1, 1),
(201, 2, null);



-- tạo procedure lỗi ban đầu
delimiter //

create procedure transferbed(
    in p_patient_id int,
    in p_new_bed_id int
)
begin
    -- bước 1: giải phóng giường cũ
    update beds
    set patient_id = null
    where patient_id = p_patient_id;

    -- giả lập lỗi hệ thống
    signal sqlstate '45000'
    set message_text = 'lỗi hệ thống giả lập';

    -- bước 2: gán giường mới
    update beds
    set patient_id = p_patient_id
    where bed_id = p_new_bed_id;

end //
delimiter ;



-- phần a: phân tích lỗi

-- gọi procedure để tái hiện lỗi
call transferbed(1, 201);

-- kiểm tra dữ liệu sau lỗi
select * from beds;

-- giải thích:
-- sự cố này vi phạm tính atomicity trong acid.
-- quá trình chuyển giường phải hoàn thành toàn bộ hoặc hủy toàn bộ.
-- vì giường cũ đã bị giải phóng nhưng giường mới chưa được gán nên dữ liệu bị sai lệch.



-- phần b: sửa stored procedure

-- xóa procedure cũ
drop procedure if exists transferbed;

delimiter //

create procedure transferbed(
    in p_patient_id int,
    in p_new_bed_id int
)
begin

    start transaction;

    -- bước 1: giải phóng giường cũ
    update beds
    set patient_id = null
    where patient_id = p_patient_id;

    -- giả lập lỗi hệ thống
    signal sqlstate '45000'
    set message_text = 'lỗi hệ thống giả lập';

    -- bước 2: gán giường mới
    update beds
    set patient_id = p_patient_id
    where bed_id = p_new_bed_id;

    commit;

end //

delimiter ;

-- test lại sau khi sửa
call transferbed(1, 201);

select * from beds;