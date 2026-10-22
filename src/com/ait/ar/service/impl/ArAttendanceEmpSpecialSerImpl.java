package com.ait.ar.service.impl;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;

import org.apache.commons.lang.StringUtils;
import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.ait.ar.dao.ArAttendanceEmpSpecialDao;
import com.ait.ar.service.ArAttendanceEmpSpecialSer;
import com.ait.web.util.ObjectBindUtil;
import com.ait.web.util.UiUtil;

/**
 * Quản lý phép thêm cho nhân viên (Nghỉ bổ sung đặc biệt - APPLY_TYPE_CODE = 29)
 */
@Service
@SuppressWarnings({ "rawtypes", "unchecked" })
public class ArAttendanceEmpSpecialSerImpl implements ArAttendanceEmpSpecialSer {
	Logger logger = Logger.getLogger(ArAttendanceEmpSpecialSerImpl.class);

	@Autowired
	private ArAttendanceEmpSpecialDao arAttendanceEmpSpecialDao;

	public List getEmpSpecialList(HttpServletRequest request) {
		Map paramMap = ObjectBindUtil.getRequestParamData(request, "seach_");
		if (UiUtil.getPageNum(request) > 0) {
			return arAttendanceEmpSpecialDao.getEmpSpecialList(paramMap,
					UiUtil.getPageNum(request), UiUtil.getNumPerPage(request));
		}
		return arAttendanceEmpSpecialDao.getEmpSpecialList(paramMap);
	}

	public int getEmpSpecialListCn(HttpServletRequest request) {
		Map paramMap = ObjectBindUtil.getRequestParamData(request, "seach_");
		return arAttendanceEmpSpecialDao.getEmpSpecialListCn(paramMap);
	}

	public Object getEmpSpecialInfo(HttpServletRequest request) {
		LinkedHashMap paramMap = ObjectBindUtil.getRequestParamData(request);
		if (StringUtils.isEmpty((String) paramMap.get("ID"))) {
			return new LinkedHashMap();
		}
		return arAttendanceEmpSpecialDao.getEmpSpecialInfo(paramMap);
	}

	public int saveEmpSpecial(HttpServletRequest request) {
		LinkedHashMap paramMap = ObjectBindUtil.getRequestParamData(request);
		String empId = StringUtils.trimToEmpty((String) paramMap.get("EMPID"));
		String startDate = StringUtils.trimToEmpty((String) paramMap.get("START_DATE"));
		String endDate = StringUtils.trimToEmpty((String) paramMap.get("END_DATE"));
		paramMap.put("EMPID", empId);
		paramMap.put("START_DATE", startDate);
		paramMap.put("END_DATE", endDate);

		// Kiểm tra dữ liệu bắt buộc + ngày hợp lệ
		if ("".equals(empId) || "".equals(startDate)) {
			return SAVE_DATE_INVALID;
		}
		try {
			SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
			sdf.setLenient(false);
			if (!"".equals(endDate) && sdf.parse(endDate).before(sdf.parse(startDate))) {
				return SAVE_DATE_INVALID;
			}
		} catch (ParseException e) {
			return SAVE_DATE_INVALID;
		}
		// Nhân viên phải tồn tại
		if (arAttendanceEmpSpecialDao.getEmpCnt(paramMap) == 0) {
			return SAVE_EMP_NOT_FOUND;
		}
		// Không cho trùng khoảng thời gian của cùng 1 nhân viên
		if (arAttendanceEmpSpecialDao.getEmpSpecialOverlapCnt(paramMap) > 0) {
			return SAVE_OVERLAP;
		}

		try {
			if (StringUtils.isEmpty((String) paramMap.get("ID"))) {
				arAttendanceEmpSpecialDao.insertEmpSpecial(paramMap);
			} else {
				arAttendanceEmpSpecialDao.updateEmpSpecial(paramMap);
			}
		} catch (Exception e) {
			logger.error("saveEmpSpecial error", e);
			return SAVE_FAIL;
		}
		return SAVE_OK;
	}

	public int deleteEmpSpecial(HttpServletRequest request) {
		List<LinkedHashMap<String, Object>> list = ObjectBindUtil.getRequestJsonData(request.getParameter("jsonData"));
		if (list == null || list.isEmpty()) {
			return 0;
		}
		try {
			arAttendanceEmpSpecialDao.deleteEmpSpecial(list);
		} catch (Exception e) {
			logger.error("deleteEmpSpecial error", e);
			return 0;
		}
		return 1;
	}

	public boolean isEmpSpecialAllowed(String personId, String leaveDate) {
		if (StringUtils.isEmpty(personId)) {
			return false;
		}
		LinkedHashMap paramMap = new LinkedHashMap();
		paramMap.put("PERSON_ID", personId);
		// Chuẩn hóa ngày về dd/MM/yyyy (màn hình batch dùng dấu '-')
		String date = StringUtils.trimToEmpty(leaveDate).replace('-', '/');
		if (date.length() >= 10) {
			date = date.substring(0, 10);
		}
		paramMap.put("LEAVE_DATE", date.matches("\\d{2}/\\d{2}/\\d{4}") ? date : "");
		return arAttendanceEmpSpecialDao.getEmpSpecialValidCnt(paramMap) > 0;
	}
}
