create database StudentManagement;
use StudentManagement;

create table students(
	student_id varchar(5) primary key,
	full_name varchar(50) not null,
	total_debt decimal(10,2) not null default 0
);

create table subjects (
	subject_id varchar(5) primary key,
    subject_name varchar(50) not null,
    credits int check (credits > 0)
);
 
 create table grades (
	student_id varchar(5),
    subject_id varchar(5),
    score decimal(4,2) CHECK (score BETWEEN 0 AND 10),
    
    foreign key (student_id) references students(student_id),
    foreign key (subject_id) references subjects(subject_id)
 );
 
 create table grade_log (
	log_id int primary key auto_increment,
	student_id varchar(5) ,
    old_score decimal(4,2) ,
	new_score	decimal(4,2),
    change_date datetime default current_timestamp
 );
 delimiter //
 create trigger tg_check_score 
 before insert on grades
 for each row
 begin
	if new.score < 0 then 
    set new.score = 0
	end if ;
    
     if new.score > 10 then
     set new.score = 10
     end if
    
 end $$
 
 delimiter ;
 -- c2
 delimiter //
 create procedure addStudent (
	in student_id varchar(5)
    in full_name varchar(5)
    in total_debt decimal(10,2)
 )
 begin
 
	start transaction
	insert into students
    values(student_id,full_name,total_debt)
    commit
    
 end $$
 delimiter ;
 
 call addStudents( 'SV02',  'Ha Bich Ngoc', 5,000,000);
 
 -- c3
 delimiter //
	create trigger tg_log_grade_update 
    after update on grades
    for each row
    begin
    if old.score <> new.score then
    insert into grade_log (student_id, old_score , new_score, change_date )
    values(old.student_id, old.old_score, new.new_score, now(change_date))
    
    end $$
 delimiter ;
 
 -- c4
DELIMITER //

CREATE PROCEDURE sp_pay_tuition (
    IN p_student_id VARCHAR(5),
    IN p_amount DECIMAL(10,2)
)
BEGIN
    DECLARE current_debt DECIMAL(10,2);

    START TRANSACTION;

    UPDATE students
    SET total_debt = total_debt - p_amount
    WHERE student_id = p_student_id;

    SELECT total_debt
    INTO current_debt
    FROM students
    WHERE student_id = p_student_id;

    IF current_debt < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END //
DELIMITER ;
 
 -- c5
 delimiter //
 create trigger tg_prevent_pass_update
 before update on grades
 for each row
 begin
	if OLD.score >= 4.0 then 
    signal sqlstate '450000' set message_text = 'Khong duoc phep sua diem'
    end if 
 end$$
 delimiter ;