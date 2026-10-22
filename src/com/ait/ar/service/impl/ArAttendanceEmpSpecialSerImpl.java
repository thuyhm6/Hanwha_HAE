package com.ait.ar.service.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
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
import com.ait.web.i18n.TipMessage;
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
		// Số ngày phép được sử dụng: bắt buộc, 0 ~ 99999.99, tối đa 2 chữ số thập phân
		try {
			BigDecimal allowDays = new BigDecimal(StringUtils.trimToEmpty((String) paramMap.get("ALLOW_DAYS")));
			if (allowDays.signum() < 0 || allowDays.compareTo(new BigDecimal("99999.99")) > 0 || allowDays.scale() > 2) {
				return SAVE_DAYS_INVALID;
			}
			paramMap.put("ALLOW_DAYS", allowDays.toPlainString());
		} catch (NumberFormatException e) {
			return SAVE_DAYS_INVALID;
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
		paramMap.put("LEAVE_DATE", toLeaveDate(leaveDate));
		return arAttendanceEmpSpecialDao.getEmpSpecialValidCnt(paramMap) > 0;
	}

	public String checkSpecialLeaveQuota(HttpServletRequest request, String personId, String cpnyId,
			String leaveFrom, String leaveTo, String excludeApplyNo, Map<String, BigDecimal> pendingDays) {
		if (StringUtils.isEmpty(personId)) {
			return TipMessage.getTipMessage("alert.message.ess.infoApply.notAllowSpecialLeave", request);
		}
		String from = toLeaveDateTime(leaveFrom);
		String to = toLeaveDateTime(leaveTo);

		// Bản ghi hạn mức còn hiệu lực tại ngày bắt đầu nghỉ
		LinkedHashMap paramMap = new LinkedHashMap();
		paramMap.put("PERSON_ID", personId);
		paramMap.put("LEAVE_DATE", toLeaveDate(from));
		paramMap.put("EXCLUDE_APPLY_NO", StringUtils.trimToEmpty(excludeApplyNo));
		Map quota = arAttendanceEmpSpecialDao.getEmpSpecialQuota(paramMap);
		if (quota == null) {
			return TipMessage.getTipMessage("alert.message.ess.infoApply.notAllowSpecialLeave", request);//Bạn không được sử dụng loại phép này
		}

		// Số ngày của lần xin phép này
		LinkedHashMap daysMap = new LinkedHashMap();
		daysMap.put("PERSON_ID", personId);
		daysMap.put("CPNY_ID", cpnyId);
		daysMap.put("LEAVE_FROM", from);
		daysMap.put("LEAVE_TO", to);
		BigDecimal requestDays = toDecimal(arAttendanceEmpSpecialDao.getSpecialLeaveDays(daysMap));

		String quotaId = String.valueOf(quota.get("ID"));
		BigDecimal allowDays = toDecimal(quota.get("ALLOW_DAYS"));
		BigDecimal usedDays = toDecimal(quota.get("USED_DAYS"));
		// Cộng thêm các dòng cùng hạn mức đã kiểm tra trong cùng lần lưu (màn hình batch)
		if (pendingDays != null && pendingDays.get(quotaId) != null) {
			usedDays = usedDays.add(pendingDays.get(quotaId));
		}
		// So sánh làm tròn 2 chữ số để tránh sai số chia giờ/ngày
		if (usedDays.add(requestDays).setScale(2, RoundingMode.HALF_UP).compareTo(allowDays.setScale(2, RoundingMode.HALF_UP)) > 0) {
			return TipMessage.getTipMessage("alert.message.ess.infoApply.specialLeaveExceeded", request)
					.replace("{0}", fmt(allowDays))
					.replace("{1}", fmt(usedDays))
					.replace("{2}", fmt(requestDays));
		}
		if (pendingDays != null) {
			BigDecimal pend = pendingDays.get(quotaId);
			pendingDays.put(quotaId, (pend == null ? BigDecimal.ZERO : pend).add(requestDays));
		}
		return null;
	}

	// Chuẩn hóa ngày về dd/MM/yyyy (màn hình batch dùng dấu '-'); không hợp lệ -> rỗng (SQL dùng ngày hiện tại)
	private String toLeaveDate(String leaveDate) {
		String date = StringUtils.trimToEmpty(leaveDate).replace('-', '/');
		if (date.length() >= 10) {
			date = date.substring(0, 10);
		}
		return date.matches("\\d{2}/\\d{2}/\\d{4}") ? date : "";
	}

	// Chuẩn hóa ngày giờ về dd/MM/yyyy HH:mi[:ss]
	private String toLeaveDateTime(String leaveDateTime) {
		return StringUtils.trimToEmpty(leaveDateTime).replace('-', '/').replaceAll("\\s+", " ");
	}

	private BigDecimal toDecimal(Object value) {
		String s = value == null ? "" : value.toString().trim();
		if ("".equals(s)) {
			return BigDecimal.ZERO;
		}
		try {
			return new BigDecimal(s);
		} catch (NumberFormatException e) {
			return BigDecimal.ZERO;
		}
	}

	// Hiển thị số ngày: tối đa 2 chữ số thập phân, bỏ số 0 thừa
	private String fmt(BigDecimal value) {
		BigDecimal v = value.setScale(2, RoundingMode.HALF_UP).stripTrailingZeros();
		return v.signum() == 0 ? "0" : v.toPlainString();
	}
}
