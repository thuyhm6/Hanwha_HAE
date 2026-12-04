package com.ait.web.util;

import java.sql.SQLException;

/**
 * Lỗi nghiệp vụ: đơn Nghỉ phép / Tăng ca bị trùng thời gian với đơn khác của cùng nhân viên.
 * Kế thừa SQLException để ném được từ SqlMapClientSupport.insert/update (khai báo throws SQLException)
 * -> transaction DAO rollback; message đã được dịch theo ngôn ngữ người dùng, hiển thị trực tiếp.
 */
public class ApplyClashException extends SQLException {

	private static final long serialVersionUID = 1L;

	public ApplyClashException(String message) {
		super(message);
	}

	/** Tìm ApplyClashException trong chuỗi cause (exception có thể bị bọc bởi service/Spring) */
	public static ApplyClashException find(Throwable e) {
		int depth = 0;
		while (e != null && depth++ < 20) {
			if (e instanceof ApplyClashException) {
				return (ApplyClashException) e;
			}
			Throwable next = e.getCause();
			if (next == null && e instanceof SQLException) {
				next = ((SQLException) e).getNextException();
			}
			if (next == e) {
				break;
			}
			e = next;
		}
		return null;
	}
}
