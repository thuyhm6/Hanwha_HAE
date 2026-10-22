package com.ait.ar.service;

import java.util.List;

import javax.servlet.http.HttpServletRequest;

/**
 * Quản lý phép thêm cho nhân viên (Nghỉ bổ sung đặc biệt - APPLY_TYPE_CODE = 29)
 */
@SuppressWarnings("rawtypes")
public interface ArAttendanceEmpSpecialSer {

	/** Mã loại phép "Nghỉ bổ sung đặc biệt" */
	public static final String SPECIAL_LEAVE_CODE = "29";

	/** Kết quả lưu */
	public static final int SAVE_OK = 1;
	public static final int SAVE_FAIL = 0;
	public static final int SAVE_EMP_NOT_FOUND = -1;
	public static final int SAVE_DATE_INVALID = -2;
	public static final int SAVE_OVERLAP = -3;

	public List getEmpSpecialList(HttpServletRequest request);

	public int getEmpSpecialListCn(HttpServletRequest request);

	/** Chi tiết 1 bản ghi theo tham số ID */
	public Object getEmpSpecialInfo(HttpServletRequest request);

	/** Thêm mới (ID rỗng) hoặc cập nhật (ID có giá trị) */
	public int saveEmpSpecial(HttpServletRequest request);

	public int deleteEmpSpecial(HttpServletRequest request);

	/** Nhân viên (PERSON_ID) có được dùng phép Nghỉ bổ sung đặc biệt tại ngày leaveDate (dd/MM/yyyy, rỗng = hôm nay) */
	public boolean isEmpSpecialAllowed(String personId, String leaveDate);
}
