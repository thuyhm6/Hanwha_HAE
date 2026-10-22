package com.ait.ar.dao.impl;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang.ObjectUtils;
import org.springframework.stereotype.Repository;

import com.ait.ar.dao.ArAttendanceEmpSpecialDao;
import com.ait.web.util.SqlMapClientSupport;

/**
 * Quản lý phép thêm cho nhân viên (Nghỉ bổ sung đặc biệt - APPLY_TYPE_CODE = 29)
 * Bảng: AR_ATTENDANCE_EMP_SPECIAL
 */
@Repository
@SuppressWarnings("rawtypes")
public class ArAttendanceEmpSpecialDaoImpl extends SqlMapClientSupport implements ArAttendanceEmpSpecialDao {

	public List getEmpSpecialList(Object obj) {
		return this.getEmpSpecialList(obj, -1, -1);
	}

	public List getEmpSpecialList(Object obj, int currentPage, int pageSize) {
		List returnList = new ArrayList();
		try {
			if (currentPage > -1 && pageSize > -1) {
				returnList = this.queryForList("ar.attendanceEmpSpecial.getEmpSpecialList", obj, currentPage, pageSize);
			} else {
				returnList = this.queryForList("ar.attendanceEmpSpecial.getEmpSpecialList", obj);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return returnList;
	}

	public Object getEmpSpecialInfo(Object obj) {
		Object info = null;
		try {
			info = this.queryForObject("ar.attendanceEmpSpecial.getEmpSpecialInfo", obj);
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return info != null ? info : new LinkedHashMap();
	}

	public int getEmpSpecialListCn(Object obj) {
		return this.getCount("ar.attendanceEmpSpecial.getEmpSpecialListCn", obj);
	}

	public int getEmpCnt(Object obj) {
		return this.getCount("ar.attendanceEmpSpecial.getEmpCnt", obj);
	}

	public int getEmpSpecialOverlapCnt(Object obj) {
		return this.getCount("ar.attendanceEmpSpecial.getEmpSpecialOverlapCnt", obj);
	}

	public int getEmpSpecialValidCnt(Object obj) {
		return this.getCount("ar.attendanceEmpSpecial.getEmpSpecialValidCnt", obj);
	}

	public Map getEmpSpecialQuota(Object obj) {
		try {
			List list = this.queryForList("ar.attendanceEmpSpecial.getEmpSpecialQuota", obj);
			if (list != null && list.size() > 0) {
				return (Map) list.get(0);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return null;
	}

	public String getSpecialLeaveDays(Object obj) {
		try {
			return (String) this.queryForObject("ar.attendanceEmpSpecial.getSpecialLeaveDays", obj);
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return "0";
	}

	public void insertEmpSpecial(Object obj) throws Exception {
		this.insert("ar.attendanceEmpSpecial.insertEmpSpecial", obj);
	}

	public void updateEmpSpecial(Object obj) throws Exception {
		this.update("ar.attendanceEmpSpecial.updateEmpSpecial", obj);
	}

	public void deleteEmpSpecial(List list) throws Exception {
		this.deleteForList("ar.attendanceEmpSpecial.deleteEmpSpecial", list);
	}

	// Thực thi câu lệnh COUNT và trả về số nguyên
	private int getCount(String statement, Object obj) {
		try {
			return Integer.parseInt(ObjectUtils.toString(this.queryForObject(statement, obj), "0"));
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return 0;
	}
}
