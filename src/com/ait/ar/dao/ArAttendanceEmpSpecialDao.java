package com.ait.ar.dao;

import java.util.List;
import java.util.Map;

/**
 * Quản lý phép thêm cho nhân viên (Nghỉ bổ sung đặc biệt - APPLY_TYPE_CODE = 29)
 * Bảng: AR_ATTENDANCE_EMP_SPECIAL
 */
@SuppressWarnings("rawtypes")
public interface ArAttendanceEmpSpecialDao {

	/** Danh sách (không phân trang) */
	public List getEmpSpecialList(Object obj);

	/** Danh sách (phân trang) */
	public List getEmpSpecialList(Object obj, int currentPage, int pageSize);

	/** Chi tiết 1 bản ghi theo ID */
	public Object getEmpSpecialInfo(Object obj);

	/** Đếm số bản ghi */
	public int getEmpSpecialListCn(Object obj);

	/** Đếm nhân viên theo EMPID trong HR_EMPLOYEE */
	public int getEmpCnt(Object obj);

	/** Đếm bản ghi trùng khoảng thời gian của cùng nhân viên */
	public int getEmpSpecialOverlapCnt(Object obj);

	/** Đếm bản ghi còn hiệu lực của nhân viên (PERSON_ID, LEAVE_DATE) */
	public int getEmpSpecialValidCnt(Object obj);

	/** Hạn mức còn hiệu lực (ID, ALLOW_DAYS, USED_DAYS) của nhân viên tại ngày LEAVE_DATE; null nếu không có */
	public Map getEmpSpecialQuota(Object obj);

	/** Số ngày (chuỗi số) của 1 lần xin phép code 29 */
	public String getSpecialLeaveDays(Object obj);

	/** Thêm mới */
	public void insertEmpSpecial(Object obj) throws Exception;

	/** Cập nhật */
	public void updateEmpSpecial(Object obj) throws Exception;

	/** Xóa nhiều bản ghi */
	public void deleteEmpSpecial(List list) throws Exception;
}
