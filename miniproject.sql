create database SocialNetwork ;
use SocialNetwork ;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) 
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ,
    FOREIGN KEY (user_id) REFERENCES users(user_id) 
);


CREATE TABLE friends (
    user_id INT NOT NULL,
    friend_id INT NOT NULL,
    status ENUM('pending','accepted','rejected') DEFAULT 'pending',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ,
    FOREIGN KEY (friend_id) REFERENCES users(user_id) ,
    CHECK (user_id != friend_id)
);


CREATE TABLE likes (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) 
);


INSERT INTO users(username, password, email)
VALUES 
('DuongSo', 'pass123', 'Gnoudmal@example.com'),
('AnhTC', 'pass123', 'anhtc@example.com'),
('carol', 'pass123', 'carol@example.com');

INSERT INTO posts(user_id, content)
VALUES
(1, 'Nộp bài đi các em!'),
(2, 'Nhớ meeting nhé!'),
(3, 'Hôm nay chúng ta học bài 12!');

INSERT INTO likes(user_id, post_id)
VALUES
(2, 1),
(3, 1),
(1, 2);

INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Thầy Dương chất quá!'),
(2, 3, 'Thầy ơi còn cứu được không ạ!'),
(3, 1, 'Thầy ơi, meeting nhưng quên gửi link ạ :(((.');

INSERT INTO friends(user_id, friend_id, status)
VALUES
(1, 2, 'accepted'),
(1, 3, 'pending'),
(2, 3, 'accepted');

-- REQ-01
create view vw_UserInfo as (
	select  user_id, username, email, created_at
    from users
);
select * from vw_UserInfo;

-- REQ-02
create view vw_PostStatistics as (
	select p.post_id, count(c.content) as 'Số Bình Luận', count(l.user_id) as 'Số người thích', count(c.comment_id) as 'Số comment'
    from comments c
    join posts p on c.post_id = p.post_id
    join users u on c.user_id = u.user_id
    join likes l on p.post_id = l.post_id
    group by p.post_id
);
select * from vw_PostStatistics;

-- REQ-03 
DELIMITER //
create procedure p_register (
	IN p_username VARCHAR(50),
    IN p_password VARCHAR(255), 
    IN p_email varchar(100)
)
begin 
	if exists (select 1 from users where email = p_email) then 
		SIGNAL SQLSTATE '45000'
		set message_text = 'Email đã được sử dụng';
	else
		insert into users(username, password, email)
        value (p_username, p_password, p_email);
	end if;
end //
DELIMITER ;

call p_register('DuongSo', 'pass123', 'Gnoudmal@example.com');

-- REQ-04

DELIMITER //
	create procedure p_post (
		IN  p_user_id INT,
        IN  p_content TEXT,
        OUT p_post_id INT
    )
    begin
		INSERT INTO posts(user_id, content)
		VALUES (p_user_id, p_content);
		set p_post_id = last_insert_id();
    end //
DELIMITER ;

set @currentID = 0;

call p_post (1, 'Nộp bài đi các em!', @currentID);

select  @currentID ;


-- REQ-05
DELIMITER //
	create procedure p_page (
		IN  p_user_id INT,
        IN  p_limit  INT,
        IN p_offset  INT
    )
    begin
		select username , email  
        from Friends f
        join users u on f.user_id = u.user_id
        where status = 'accepted'
        limit p_limit
        offset p_offset;
    end //
DELIMITER ;


call p_page(1, 3,0);

-- REQ-06
create index idx_post_created_at on Posts (created_at);

-- REQ-07
-- Ví dụ 
alter table posts 
add constraint fk_posts_users 
foreign key (user_id) references users(user_id) 
on delete cascade;

show create table posts


