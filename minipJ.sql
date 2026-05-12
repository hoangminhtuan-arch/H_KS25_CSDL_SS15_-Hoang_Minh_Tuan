create database studentmanagement;
use studentmanagement;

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
    score decimal(4,2) check (score between 0 and 10),
    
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
 -- c1
 delimiter //
 create trigger tg_check_score 
 before insert on grades
 for each row
 begin
	if new.score < 0 then 
    set new.score = 0;
	end if ;
    
     if new.score > 10 then
     set new.score = 10;
     end if;
    
 end //
 
 delimiter ;
 -- c2
 delimiter //
 create procedure addstudent (
	in s_student_id varchar(5),
    in s_full_name varchar(50),
    in s_total_debt decimal(10,2)
 )
 begin
 
	start transaction;
	insert into students
    values(s_student_id,s_full_name,s_total_debt)
    commit
    
 end $$
 delimiter ;
 
 call addstudent( 'sv02',  'ha bich ngoc', 5000000);
 
 -- c3
 delimiter //
	create trigger tg_log_grade_update 
    after update on grades
    for each row
    begin
    if old.score <> new.score then
    insert into grade_log (student_id, old_score , new_score, change_date )
    values(old.student_id, old.score, new.score, now());
    end if;
    end //
 delimiter ;
 
 -- c4
delimiter //

create procedure sp_pay_tuition (
    in p_student_id varchar(5),
    in p_amount decimal(10,2)
)
begin
    declare current_debt decimal(10,2);

    start transaction;

    update students
    set total_debt = total_debt - p_amount
    where student_id = p_student_id;

    select total_debt
    into current_debt
    from students
    where student_id = p_student_id;

    if current_debt < 0 then
        rollback;
    else
        commit;
    end if;
end //
delimiter ;
 
 -- c5
 delimiter //
 create trigger tg_prevent_pass_update
 before update on grades
 for each row
 begin
	if old.score >= 4.0 then 
    signal sqlstate '45000' set message_text = 'khong duoc phep sua diem';
    end if ;
 end$$
 delimiter ;
