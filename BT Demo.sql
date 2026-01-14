use social_network_pro;
-- Bài tập áp dụng
-- Tạo các trigger sau:
-- 1. Tạo 1 trigger kiểm tra các thông tin về user trước khi thêm vào bảng
-- UserName ko đc để trống : null, '' // trim()
-- password có ít nhất 6 ký tự
-- birthdate phải là ngày trong quá khứ
-- Nếu k hợp lệ thì thông báo lỗi tương ứng và dừng thao tác chèn bản ghi
delimiter //
create trigger trigger_before_insert_users
before insert on users -- trước khi thêm bản ghi vào users
for each row
begin
	if new.username is null or trim(new.username) = '' then	-- nếu usernam null hoặc để trống
	 		signal sqlstate '45000' set message_text = 'Username không được để trống';
            end if;
	if length(new.password) < 6 then	-- nếu password ko đủ 6 kí tự
	 		signal sqlstate '45000' set message_text = 'Password phải có ít nhất 6 kí tự';
            end if;
	if new.birthdate > curdate() then	-- nếu birthdate lớn hơn ngày hiện tại
	 		signal sqlstate '45000' set message_text = 'BirthDate phải là ngày trong quá khứ';
	 	end if;
end // 

-- 2. Tạo Trigger sau khi thêm mới 1 bài đăng thành công thì tự động tạo thêm 1 bản ghi vào bản thông báo với các nội dung
-- user_id: mã user đăng bài 
-- type: post
-- content: user_id + 'vừa đăng 1 bài viết mới'
-- is_read: 0
-- create_at: time hiện tại 

delimiter //
create trigger trigger_after_insert_posts
after insert on posts -- sau khi thêm bản ghi vào posts
for each row
begin
	insert into notifications (user_id, type, content, is_read, created_at) -- thêm bản ghi mới vào notifi
    value (new.user_id, -- Lấy mã user vừa đăng bài
			'post', -- Loại thông báo
        concat(new.user_id, ' vừa đăng 1 bài viết mới'), -- Nội dung thông báo
        0, -- Trạng thái chưa đọc
        NOW() -- Thời gian hiện tại
    );
end //

-- TC câu 1
--  Username không hợp lệ
INSERT INTO users (username, password, birthdate, email) 
VALUES ('   ', 'password123', '1995-01-01', 'test_user1@gmail.com');

-- Password không hợp lệ 
INSERT INTO users (username, password, birthdate, email) 
VALUES ('minh_quan', '12345', '1998-05-10', 'test_user2@gmail.com');

-- BirthDate không hợp lệ
INSERT INTO users (username, password, birthdate, email) 
VALUES ('thu_ha', 'ha123456', '2027-10-20', 'test_user3@gmail.com');

-- Dữ liệu hợp lệ
INSERT INTO users (username, password, birthdate, email, full_name, gender, hometown) 
VALUES ('ducloi', 'loi654321', '2000-01-01', 'ducloi_test@gmail.com', 'Bùi Đức Lợi', 'Nam', 'Hà Nội');

-- TC Câu 2
-- Lấy một user_id đang tồn tại
SET @current_user_id = (SELECT user_id FROM users WHERE username = 'ducloi');

-- Thực hiện đăng bài viết mới
INSERT INTO posts (user_id, content) 
VALUES (@current_user_id, 'Đây là bài viết test cho Trigger tự động thông báo');

-- Kiểm tra kết quả tại bảng notifications
SELECT * FROM notifications 
WHERE user_id = @current_user_id 
ORDER BY created_at DESC;