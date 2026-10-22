package com.ait.ar.service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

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
	public static final int SAVE_DAYS_INVALID = -4;

	public List getEmpSpecialList(HttpServletRequest request);

	public int getEmpSpecialListCn(HttpServletRequest request);

	/** Chi tiết 1 bản ghi theo tham số ID */
	public Object getEmpSpecialInfo(HttpServletRequest request);

	/** Thêm mới (ID rỗng) hoặc cập nhật (ID có giá trị) */
	public int saveEmpSpecial(HttpServletRequest request);

	public int deleteEmpSpecial(HttpServletRequest request);

	/** Nhân viên (PERSON_ID) có được dùng phép Nghỉ bổ sung đặc biệt tại ngày leaveDate (dd/MM/yyyy, rỗng = hôm nay) */
	public boolean isEmpSpecialAllowed(String personId, String leaveDate);

	/**
	 * Kiểm tra quyền + hạn mức phép Nghỉ bổ sung đặc biệt cho 1 lần xin phép.
	 * Tổng số ngày đã dùng (đơn có ngày bắt đầu trong START_DATE ~ END_DATE) + số ngày xin lần này không được vượt ALLOW_DAYS.
	 * @param leaveFrom / leaveTo  thời gian nghỉ dạng dd/MM/yyyy HH:mi (hoặc dd-MM-yyyy HH:mi)
	 * @param excludeApplyNo       đơn đang được sửa (không tính vào số ngày đã dùng), null nếu thêm mới
	 * @param pendingDays          số ngày đã cộng dồn theo ID hạn mức trong cùng lần lưu (batch), null nếu lưu 1 đơn
	 * @return null nếu hợp lệ, ngược lại là thông báo lỗi
	 */
	public String checkSpecialLeaveQuota(HttpServletRequest request, String personId, String cpnyId,
			String leaveFrom, String leaveTo, String excludeApplyNo, Map<String, BigDecimal> pendingDays);
}
