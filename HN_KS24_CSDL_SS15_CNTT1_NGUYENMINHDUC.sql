create database a;
use a;
create table students (
student_id VARCHAR(5) PRIMARY KEY,
full_name VARCHAR(50) NOT NULL,
total_debt DECIMAL(10,2) DEFAULT 0
);
create table subjects (
subject_id VARCHAR(5) PRIMARY KEY,
subject_name VARCHAR(50) NOT NULL,
credits INT CHECK (credits > 0)
);
create table grades  (
student_id VARCHAR(5),
subject_id VARCHAR(5),
score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
primary key (student_id,subject_id),
foreign key (student_id) references students(student_id),
foreign key (subject_id) references subjects(subject_id)
);
create table grade_log (
log_id INT PRIMARY KEY AUTO_INCREMENT,
student_id VARCHAR(5),
old_score DECIMAL(4,2),
new_score DECIMAL(4,2),
change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
foreign key (student_id) references students(student_id)
);
insert into students
values
('SV01','nguyen van a','2000000'),
('SV02','nguyen minh duc','300000'),
('SV03','Luong Quoc Tuan','0'),
('SV04','nghiem dinh binh','4000000'),
('SV05','hoang tuan long','200000');
insert into subjects
values
('SJ01','js','3'),
('SJ02','lap trinh c','4'),
('SJ03','CSDL','2'),
('SJ04','AI','1'),
('SJ05','PYTHON','5');
insert into grades
values 
('SV01','SJ01')
-- 1 
delimiter //
	create trigger tg_check_score
	before insert on grades
	for each row
	begin
		if new.score < 0 then
			set new.score = 0;
		elseif new.score > 10 then
			set new.score = 10;
		end if ;
	end;
// delimiter ;
-- 2 
delimiter //
	start transaction;
	insert into students (student_id, full_name)
		values ('SV06', 'Ha Bich Ngoc');
	update students
		set total_debt = 5000000
		where student_id = 'SV02';
	commit;
// delimiter ;
-- 3
delimiter //
create trigger tg_log_grade_update
after update on grades
for each row
begin
    insert into grade_log (student_id, new_score, old_score, change_date)
    values (old.student_id, new.score, old.score, now());
end;
// delimiter ;
 -- 4
 delimiter //
 create procedure sp_pay_tuition (
 in p_student_id VARCHAR(5)
 )
	begin
    declare v_total_debt DECIMAL(10,2);
    start transaction;
    update students
    set total_debt = total_debt - 2000000
    where student_id = p_student_id;
     select total_debt into v_total_debt
    from students
    where student_id = p_student_id;
		if total_debt < 0 then
			rollback;
		else 
			commit;
     end if;
	end
 // delimiter ;
 
 

