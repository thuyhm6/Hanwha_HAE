-- =====================================================================
-- Quản lý phép thêm cho nhân viên (Nghỉ bổ sung đặc biệt - APPLY_TYPE_CODE = 29)
-- Màn hình: /ar/attendanceSettings/viewAttendanceEmpSpecial
-- =====================================================================

-- 1. Bảng danh sách nhân viên được dùng phép "Nghỉ bổ sung đặc biệt"
CREATE TABLE AR_ATTENDANCE_EMP_SPECIAL
(
  ID           VARCHAR2(20)  NOT NULL,          -- Khóa chính (sequence) - 1 nhân viên có thể có nhiều khoảng thời gian
  EMPID        VARCHAR2(50)  NOT NULL,          -- Mã nhân viên (HR_EMPLOYEE.EMPID)
  START_DATE   DATE          NOT NULL,          -- Ngày bắt đầu hiệu lực
  END_DATE     DATE,                            -- Ngày kết thúc hiệu lực (NULL = không giới hạn)
  ALLOW_DAYS   NUMBER(7,2),                     -- Số ngày phép được sử dụng trong khoảng START_DATE ~ END_DATE
  CREATE_BY    VARCHAR2(50),
  CREATE_DATE  DATE          DEFAULT SYSDATE,
  UPDATE_BY    VARCHAR2(50),
  UPDATE_DATE  DATE,
  CONSTRAINT PK_AR_ATTENDANCE_EMP_SPECIAL PRIMARY KEY (ID)
);

COMMENT ON TABLE  AR_ATTENDANCE_EMP_SPECIAL             IS 'Nhân viên được sử dụng phép Nghỉ bổ sung đặc biệt (APPLY_TYPE_CODE = 29)';
COMMENT ON COLUMN AR_ATTENDANCE_EMP_SPECIAL.ID          IS 'Khóa chính (AR_ATTENDANCE_EMP_SPECIAL_SEQ)';
COMMENT ON COLUMN AR_ATTENDANCE_EMP_SPECIAL.EMPID       IS 'Mã nhân viên';
COMMENT ON COLUMN AR_ATTENDANCE_EMP_SPECIAL.START_DATE  IS 'Ngày bắt đầu';
COMMENT ON COLUMN AR_ATTENDANCE_EMP_SPECIAL.END_DATE    IS 'Ngày kết thúc (NULL = không giới hạn)';
COMMENT ON COLUMN AR_ATTENDANCE_EMP_SPECIAL.ALLOW_DAYS  IS 'Số ngày phép được sử dụng trong khoảng START_DATE ~ END_DATE';
COMMENT ON COLUMN AR_ATTENDANCE_EMP_SPECIAL.CREATE_BY   IS 'Người tạo (PERSON_ID)';
COMMENT ON COLUMN AR_ATTENDANCE_EMP_SPECIAL.CREATE_DATE IS 'Ngày tạo';
COMMENT ON COLUMN AR_ATTENDANCE_EMP_SPECIAL.UPDATE_BY   IS 'Người cập nhật (PERSON_ID)';
COMMENT ON COLUMN AR_ATTENDANCE_EMP_SPECIAL.UPDATE_DATE IS 'Ngày cập nhật';

CREATE INDEX IDX_AR_ATT_EMP_SPECIAL_EMPID ON AR_ATTENDANCE_EMP_SPECIAL (EMPID);

-- 2. Sequence sinh ID
CREATE SEQUENCE AR_ATTENDANCE_EMP_SPECIAL_SEQ
  START WITH 1
  INCREMENT BY 1
  NOCACHE;

-- 2b. NẾU BẢNG ĐÃ ĐƯỢC TẠO TRƯỚC ĐÓ (chưa có cột ALLOW_DAYS) thì chỉ chạy 2 lệnh sau thay cho bước 1:
-- ALTER TABLE AR_ATTENDANCE_EMP_SPECIAL ADD (ALLOW_DAYS NUMBER(7,2));
-- COMMENT ON COLUMN AR_ATTENDANCE_EMP_SPECIAL.ALLOW_DAYS IS 'Số ngày phép được sử dụng trong khoảng START_DATE ~ END_DATE';
--    Lưu ý: bản ghi cũ có ALLOW_DAYS = NULL được coi là 0 ngày -> cần nhập lại số ngày trên màn hình.

-- 3. Menu & phân quyền:
--    Thêm menu qua màn hình quản lý menu của hệ thống với
--      MENU_URL = /ar/attendanceSettings/viewAttendanceEmpSpecial
--    rồi cấp quyền SELECTR/INSERTR/UPDATER/DELETER cho role tương ứng (SY_ROLE_RELATION).
