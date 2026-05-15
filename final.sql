-- PHẦN 1: DDL – THIẾT KẾ CSDL
-- Tạo database
create database PatientManagement;

-- Sử dụng database để làm việc
use PatientManagement ;

-- Tạo bảng patients
create table patients(
	patient_id int primary key auto_increment,
    full_name varchar(100) not null,
    phone_number varchar(15) unique not null,
    gender enum ('Male','Female') not null,
    date_of_birth date 
);

-- Tạo bảng doctors
create table doctors(
	doctor_id int primary key auto_increment,
    full_name varchar(100) not null,
    specialty varchar(50) not null,
    phone_number varchar(15) unique not null,
    rating decimal(3,1) default 5.0 check(rating between 0 and 5)
);

-- Tạo bảng appointments
create table appointments(
	appointment_id varchar(5) primary key,
	patient_id int not null, 
    foreign key (patient_id) references patients(patient_id),
    doctor_id int not null,
    foreign key (doctor_id) references doctors(doctor_id),
    appointment_time datetime not null,
    fee decimal(10,2) check(fee > 0),
    status enum ('Booked', 'Completed', 'Cancelled')
);

-- Tạo bảng medical_records
create table medical_records(
	record_id varchar(5) primary key,
    appointment_id varchar(5) not null,
    foreign key (appointment_id) references appointments(appointment_id),
    symptoms varchar(255) not null,
    diagnosis varchar(255) not null,
    prescription text not null,
    record_date datetime default(current_timestamp())
);

-- Tạo bảng visit_log
create table visit_log(
	log_id int primary key auto_increment,
    record_id varchar(5) not null,
    foreign key (record_id) references medical_records(record_id),
    doctor_id int not null,
    foreign key (doctor_id) references doctors(doctor_id),
    log_time datetime not null,
    note text
);

-- PHẦN 2: DML – INSERT, UPDATE, DELETE (25 ĐIỂM)
--   Câu 1 – INSERT (15 điểm)
--   Viết câu lệnh chèn dữ liệu cho tất cả các bảng, sử dụng chính xác dữ liệu mẫu sau:

-- Thêm dữ liệu cho bảng patients
insert into patients(full_name, phone_number, gender, date_of_birth)
values	('Nguyen Thi Lan', '0901234567', 'Female', '1999/12/3'),
		('Tran Van Minh', '0902345678', 'Male', '1996/12/25'),
        ('Le Hoai Phuong', '0913456789', 'Female', '2001/7/8'),
        ('Pham Duc Anh', '0984567890', 'Male', '1998/1/19'),
        ('Hoang Ngoc Mai', '0975678901', 'Female', '2000/9/30');

-- Thêm dữ liệu cho bảng doctors        
insert into doctors(full_name, specialty, phone_number, rating)
values	('BS. Nguyen Van Hai', 'Noi', '0931112223', 4.8),
		('BS. Tran Thu Ha', 'Nhi', '0932223334', 5),
        ('BS. Le Quoc Tuan', 'Ngoai', '0933334445', 4.6),
        ('BS. Pham Minh Chau', 'Da lieu', '0934445556', 4.9),
        ('BS. Hoang Gia Bao', 'Tim mach', '0935556667', 4.7);

-- Thêm dữ liệu cho bảng appointments        
insert into appointments(appointment_id, patient_id, doctor_id, appointment_time, fee, status)
values	('7001', 1, 1, '2024/5/20 8:00', 200000, 'Booked'),
		('7002', 2, 2, '2024/5/20  9:30', 250000, 'Completed'),
        ('7003', 3, 3, '2024/5/20  10:15', 300000, 'Booked'),
        ('7004', 4, 5, '2024/5/21  7:00', 350000, 'Completed'),
        ('7005', 5, 4, '2024/5/21  8:45', 220000, 'Cancelled');
        
-- Thêm dữ liệu cho bảng medical_records
insert into medical_records(record_id, appointment_id, symptoms, diagnosis, prescription, record_date)
values	('8001', '7002', 'Sốt cao, ho', 'Viêm họng', 'Paracetamol + siro ho', '2024/5/20 10:00'),
		('8002', '7004', 'Đau ngực nhẹ', 'Theo dõi tim mạch', 'Vitamin + tái khám', '2024/5/21 8:00'),
        ('8003', '7001', 'Đau bụng', 'Rối loạn tiêu hóa', 'Men tiêu hóa', '2024/5/20 9:00'),
        ('8004', '7003', 'Đau vai gáy', 'Căng cơ', 'Giảm đau + nghỉ ngơi', '2024/5/20 11:00'),
        ('8005', '7005', 'Ngứa da', 'Dị ứng', 'Thuốc bôi ngoài da', '2024/5/21 9:00');
  
-- Thêm dữ liệu cho bảng visit_log
insert into visit_log(record_id, doctor_id, log_time, note)
values	('8003', 1, '2024/5/20 9:05', 'Đã khám lần đầu'),
		('8001', 2, '2024/5/20 10:05', 'Hoàn tất khám'),
        ('8004', 3, '2024/5/20 11:10', 'Tư vấn vật lý trị liệu'),
        ('8002', 5, '2024/5/21 8:10', 'Hướng dẫn tái khám'),
        ('8005', 4, '2024/5/21 9:05', 'Bệnh nhân hủy hẹn');

-- Câu 2 – UPDATE & DELETE
-- Bỏ thao tác an toàn
set sql_safe_updates = 0;

-- Viết câu lệnh tăng 10% phí khám cho các phiếu hẹn thỏa mãn đồng thời:
-- Có trạng thái Completed
-- Thuộc bệnh nhân có năm sinh < 2000
update appointments
set fee = fee * (1 + 0.1)
where status = 'Completed' and (patient_id in (	select patient_id 
												from patients 
												where year(date_of_birth) < 2000));

-- Viết câu lệnh xóa các bản ghi trong visit_log thỏa mãn:
-- Có log_time trước ngày 20/05/2024
delete from visit_log 
where log_time < '2024/5/20';

-- PHẦN 3: TRUY VẤN CƠ BẢN
-- Câu 1 (5 điểm): Liệt kê các thông tin bác sĩ gồm full_name, specialty và rating
-- của những bác sĩ có rating lớn hơn 4.7 hoặc thuộc chuyên khoa “Nhi”.
select 	full_name, 
		specialty, 
        rating
from doctors
where rating > 4.7 or specialty = 'Nhi';

-- Câu 2 (5 điểm): Liệt kê các thông tin bệnh nhân gồm full_name và phone_number của những bệnh nhân 
-- có ngày sinh trong khoảng từ 1998-01-01 đến 2001-12-31 và số điện thoại bắt đầu bằng “090”.
select 	full_name,
		phone_number
from patients
where (date_of_birth between '1998-01-01' and '2001-12-31') and phone_number like '090%';

-- Câu 3 (5 điểm): Liệt kê các phiếu hẹn gồm appointment_id, appointment_time và fee, 
-- trong đó danh sách được sắp xếp theo fee giảm dần và chỉ hiển thị 2 phiếu ở trang thứ hai.
select 	appointment_id, 
		appointment_time,
        fee
from appointments
order by fee desc
limit 2
offset 2;

-- PHẦN 4: TRUY VẤN NÂNG CAO
-- Câu 1 (5 điểm): Liệt kê các thông tin khám gồm họ tên bệnh nhân, họ tên bác sĩ, chuyên khoa,
-- phí khám và thời điểm hẹn khám, với dữ liệu được lấy từ các bảng liên quan trong hệ thống.
select 	p.full_name, 
		d.full_name, 
        d.specialty, 
        a.fee, 
        a.appointment_time
from patients p
join appointments a
on p.patient_id = a.patient_id
join doctors d
on a.doctor_id = d.doctor_id;

-- Câu 2 (5 điểm): Liệt kê các thông tin bác sĩ gồm họ tên bác sĩ và 
-- tổng phí khám mà bác sĩ đó đã thực hiện (chỉ tính phiếu Completed), 
-- chỉ hiển thị những bác sĩ có tổng phí lớn hơn 500.000.
select 	d.full_name, 
		sum(a.fee) as total_fee
from doctors d
join appointments a
on d.doctor_id = a.doctor_id
group by a.doctor_id
having total_fee > 500000;

-- Câu 3 (5 điểm): Liệt kê các thông tin bác sĩ gồm doctor_id,
-- full_name và rating của những bác sĩ có điểm đánh giá cao nhất.
select distinct(doctor_id), full_name, rating
from doctors
where rating = (	
	select max(rating) 
	from doctors
);

-- PHẦN 5: INDEX & VIEW
-- Câu 1 (5 điểm): Tạo một chỉ mục trên bảng appointments dựa trên hai thông tin
-- là trạng thái hẹn khám và phí khám nhằm phục vụ việc tối ưu truy vấn.
create index idx_status_and_fee on appointments(status,fee);

-- Câu 2 (5 điểm): Tạo một khung nhìn dữ liệu hiển thị họ tên bác sĩ, 
-- tổng số phiếu hẹn mà bác sĩ đã nhận và tổng doanh thu phí khám mà bác sĩ đó mang lại, 
-- trong đó không tính các phiếu bị hủy.
create view view_appointments_of_doctor 
as
select 	d.full_name,
		count(a.appointment_id) as total_appointments,
        sum(a.fee) as total_fee
from doctors d
join appointments a
on d.doctor_id = a.doctor_id
where a.status <> 'Cancelled'
group by a.doctor_id;

-- PHẦN 6: TRIGGER
-- Câu 1 (5 điểm): Viết một trigger sao cho khi trạng thái của một phiếu hẹn 
-- trong bảng appointments được cập nhật sang giá trị Completed thì hệ thống 
-- tự động thêm một bản ghi mới vào bảng visit_log với các thông tin sau:
-- appointment_id/record_id: hồ sơ tương ứng của phiếu vừa cập nhật
-- doctor_id: bác sĩ của phiếu hẹn
-- note: Visit completed
-- log_time: thời gian hiện tại của hệ thống
DELIMITER $$

create trigger after_appointments_update
after update on appointments
for each row
begin
	if new.status = 'Completed' then
		insert into visit_log(record_id, doctor_id, log_time, note)
        values (appointments.record_id, old.doctor_id, current_timestamp(), 'Visit completed');
	end if;
end $$
DELIMITER ;

-- Câu 2 (5 điểm): Viết một trigger sao cho khi thêm mới một bản ghi vào bảng appointments 
-- có trạng thái Completed thì hệ thống tự động tăng điểm đánh giá của bác sĩ tương ứng 
-- trong bảng doctors thêm 0.1, nhưng đảm bảo điểm đánh giá không vượt quá 5.0.
DELIMITER $$
create trigger before_appointments_insert
before insert on appointments
for each row
begin
	if new.status = 'Completed' and new.rating + 0.1 < 5 then 
		set new.rating = new.rating + 0.1 ;
		commit;
	else
		rollback;
	end if;
end $$
DELIMITER ;

-- PHẦN 7: STORED PROCEDURE 
-- Câu 1 (5 điểm): Viết một stored procedure nhận vào mã bác sĩ và trả về một thông báo kết quả, trong đó:
-- Nếu tổng phí khám Completed của bác sĩ > 1,000,000 thì trả về High revenue.
-- Nếu bằng nhau thì trả về Target met.
-- Nếu nhỏ hơn thì trả về Normal.
DELIMITER $$
create procedure revenue_of_doctor(
	in v_doctor_id int,
    out message varchar(255)
)
begin
	declare v_total_revenue decimal(10,2);
    
    select sum(fee) into v_total_revenue
    from appointments
    where doctor_id = v_doctor_id
    group by doctor_id;
    
    if v_total_revenue > 1000000 then 
		set message = 'High revenue';
	elseif v_total_revenue = 1000000 then 
		set message = 'Target met';
	else 
		set message = 'Normal';
	end if;
end $$
DELIMITER ;

-- Câu 2 (5 điểm): Viết một stored procedure để thực hiện việc đổi bác sĩ cho một phiếu hẹn khám, gồm các bước sau:
-- Bước 1: Bắt đầu quá trình xử lý.
-- Bước 2: Cập nhật mã bác sĩ mới cho phiếu hẹn trong bảng appointments
-- Bước 3: Ghi một bản ghi mới vào bảng visit_log với ghi chú Doctor reassigned.
-- Bước 4: Nếu toàn bộ quá trình thành công thì hoàn tất, nếu xảy ra lỗi ở bất kỳ bước nào thì hủy toàn bộ thao tác.
DELIMITER $$
create procedure update_doctor_for_appointment(
	in v_old_doctor_id int,
    in v_new_doctor_id int
)
begin
	start transaction;
    update appointments
    set doctor_id = v_new_doctor_id
    where doctor_id = v_old_doctor_id;
    
    if v_old_doctor_id = v_new_doctor_id then
		rollback;
	else 
		insert into visit_log(record_id, doctor_id, log_time, note)
		values (old.record_id, v_new_doctor_id, current_timestamp(), 'Doctor reassigned');
		commit;
    end if;
end $$
DELIMITER ;