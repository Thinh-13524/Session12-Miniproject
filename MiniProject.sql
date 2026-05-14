CREATE VIEW view_user_info AS
SELECT 
    user_id,
    username,
    email,
    created_at
FROM users
WHERE is_deleted = FALSE;

CREATE VIEW view_post_statistics AS
SELECT 
    p.post_id,
    p.user_id,
    u.username,
    p.content,
    p.created_at,
    COUNT(DISTINCT l.like_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments
FROM posts p
LEFT JOIN users u ON p.user_id = u.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
WHERE p.is_deleted= FALSE
GROUP BY p.post_id, p.user_id, u.username, p.content, p.created_at;

DELIMITER //
CREATE PROCEDURE sp_add_user (
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    IF EXISTS (SELECT 1 FROM users WHERE email= p_email) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT= 'Email đã được sử dụng';
    ELSE
        INSERT INTO users (username,password, email, created_at)
        VALUES(p_username, p_password,p_email, NOW());
    END IF;
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_create_post (
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_new_post_id INT
)
BEGIN
    INSERT INTO posts (user_id,content,created_at,is_deleted)
    VALUES (p_user_id,p_content, NOW(),FALSE);

    SET p_new_post_id = LAST_INSERT_ID();
END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_get_friends (
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT u.user_id, u.username, u.email, u.created_at
    FROM friends f
    JOIN users u ON f.friend_id = u.user_id
    WHERE f.user_id =p_user_id AND f.status ='accepted'
    LIMIT p_limit OFFSET p_offset;
END//
DELIMITER ;

CREATE INDEX idx_posts_created_at ON posts(created_at);

ALTER TABLE posts 
ADD FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE;


INSERT INTO users VALUES
('alice', '123456', 'alice@gmail.com'),
('bob', '123456', 'bob@gmail.com'),
('charlie', '123456', 'charlie@gmail.com');

INSERT INTO posts VALUES
(1, 'Xin chào mọi người'),
(2, 'Hôm nay trời đẹp'),
(3, 'Đang học SQL');

INSERT INTO likes VALUES
(2, 1),
(3, 1),
(1, 2);

INSERT INTO comments VALUES
(2, 1, 'Bài viết hay'),
(3, 1, 'Tôi thích bài này'),
(1, 2, 'Đúng vậy');

INSERT INTO friends VALUES
(1, 2, 'accepted'),
(1, 3, 'accepted'),
(2, 3, 'pending');