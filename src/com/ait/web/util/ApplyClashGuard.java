package com.ait.web.util;

import java.sql.SQLException;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;

import org.apache.log4j.Logger;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.context.request.RequestAttributes;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import com.ait.web.i18n.TipMessage;
import com.ibatis.sqlmap.client.SqlMapClient;

/**
 * Chặn trùng thời gian đơn Nghỉ phép / Tăng ca cho MỌI màn hình tạo/sửa/phê duyệt đơn.
 *
 * Cách hoạt động: SqlMapClientSupport gọi {@link #afterWrite} ngay sau khi chạy một statement
 * insert/update đã đăng ký trong RULES bên dưới. Guard lấy APPLY_NO của đơn vừa ghi, khóa nhân viên
 * (HR_EMPLOYEE ... FOR UPDATE) rồi đọc lại DB để tìm đơn khác trùng thời gian. Nếu trùng -> ném
 * {@link ApplyClashException} => transaction DAO rollback, người dùng nhận thông báo.
 *
 * Thêm statement ghi đơn mới: đăng ký vào RULES (namespace.id, loại đơn, key chứa APPLY_NO, mode).
 */
public final class ApplyClashGuard {

	private static final Logger log = Logger.getLogger(ApplyClashGuard.class);

	static final String LEAVE = "LEAVE";
	static final String OT = "OT";
	/** Tạo/sửa đơn: so với mọi đơn còn hiệu lực */
	static final String CREATE = "CREATE";
	/** Phê duyệt: chỉ check khi đơn đã Duyệt, so với các đơn đã Duyệt khác */
	static final String APPROVE = "APPROVE";

	/** statement -> {loại đơn, key APPLY_NO trong parameter, mode} */
	private static final Map<String, String[]> RULES;

	static {
		Map<String, String[]> m = new HashMap<String, String[]>();
		// ===== Nghỉ phép: tạo / sửa đơn =====
		m.put("ess.infoApplyLeave.insertApplyLeave", rule(LEAVE, "APPLY_NO_SEQ", CREATE));
		m.put("ess.infoApplyLeave.updateApplyLeave", rule(LEAVE, "APPLY_NO", CREATE));
		m.put("ess.infoApplyLeave.insertApplyLeaveSST", rule(LEAVE, "APPLY_NO_SEQ", CREATE));
		m.put("ess.infoApplyLeave.insertLeaveApply", rule(LEAVE, "APPLY_NO_SEQ", CREATE));
		m.put("ess.infoApplyLeave.updateLeaveApplyInfoForBatch", rule(LEAVE, "APPLY_NO", CREATE));
		m.put("ess.infoApplyLeave.updateLeaveApplyInfoForBatchSameTime", rule(LEAVE, "APPLY_NO", CREATE));
		m.put("ess.infoApply.insertLeaveApply", rule(LEAVE, "APPLY_NO_SEQ", CREATE));
		m.put("ar.detail.insertApplyLeave", rule(LEAVE, "APPLY_NO_SEQ", CREATE));
		m.put("ar.detail.updateLeaveApplyInArDetailBatchForManagent", rule(LEAVE, "APPLY_NO", CREATE));
		// ===== Tăng ca: tạo / sửa đơn =====
		m.put("ess.infoApply.insertOvertimeApply", rule(OT, "APPLY_NO_SEQ", CREATE));
		m.put("ess.infoApply.insertOvertimeApplySST", rule(OT, "APPLY_NO_SEQ", CREATE));
		m.put("ess.infoApply.modifyOvertimeApplySST", rule(OT, "APPLY_NO_SEQ", CREATE));
		m.put("ess.infoApply.insertOvertimeApplyAdjust", rule(OT, "APPLY_NO_SEQ", CREATE));
		m.put("ess.infoApply.updateOvertimeApply", rule(OT, "APPLY_NO", CREATE));
		m.put("ess.infoApply.updateOtApplyAffirmForSpc", rule(OT, "APPLY_NO", CREATE));
		m.put("ess.infoApply.updateOtApplyInArDetailBatchApply", rule(OT, "APPLY_NO", CREATE));
		m.put("ess.infoApply.submitTempOtApply", rule(OT, "APPLY_NO", CREATE));
		m.put("ess.infoApplyLeave.insertOvertimeApply", rule(OT, "APPLY_NO_SEQ", CREATE));
		m.put("ar.detail.insertOvertimeApply", rule(OT, "APPLY_NO_SEQ", CREATE));
		m.put("ar.detail.updateOtApplyInArDetailBatchApply", rule(OT, "APPLY_NO", CREATE));
		m.put("ar.detail.updateArDetailApplyInfoByNo", rule(OT, "APPLY_NO_SEQ", CREATE)); // sửa giờ OT từ AR detail
		m.put("ess.infoApply.updateAdjustHolidayApplyForBatch", rule(OT, "APPLY_NO", CREATE)); // nghỉ bù / OT theo lô
		// ===== Phê duyệt =====
		m.put("ess.affirmLeaveApply.updateEssApplyLeaveByApplyNo", rule(LEAVE, "PK_NO", APPROVE));
		m.put("ess.affirmLeaveApply.updateEssLeaveApplyTbByApplyNo", rule(LEAVE, "APPLY_NO", APPROVE));
		m.put("ess.affirmApply.updateEssLeaveApplyTbByApplyNo", rule(LEAVE, "APPLY_NO", APPROVE));
		m.put("ess.affirmApply.updateEssApplyOtByApplyNo", rule(OT, "APPLY_NO", APPROVE));
		m.put("ess.affirmLeaveApply.updateEssApplyOtByApplyNo", rule(OT, "APPLY_NO", APPROVE));
		RULES = Collections.unmodifiableMap(m);
	}

	private ApplyClashGuard() {
	}

	private static String[] rule(String type, String applyNoKey, String mode) {
		return new String[] { type, applyNoKey, mode };
	}

	/** Statement có cần check trùng không */
	public static boolean isGuarded(String statementName) {
		return statementName != null && RULES.containsKey(statementName);
	}

	/**
	 * Gọi ngay sau khi statement đã thực thi (cùng connection/transaction).
	 * @throws ApplyClashException khi phát hiện trùng thời gian
	 */
	@SuppressWarnings("unchecked")
	public static void afterWrite(SqlMapClient client, String statementName, Object param) throws SQLException {
		String[] r = RULES.get(statementName);
		if (r == null || !(param instanceof Map)) {
			return;
		}
		// Không có transaction thật (method DAO không theo prefix save/add/update...) -> không rollback được, bỏ qua
		if (!TransactionSynchronizationManager.isActualTransactionActive()) {
			log.warn("ApplyClashGuard: bỏ qua check trùng vì không có transaction - " + statementName);
			return;
		}
		Map paramMap = (Map) param;
		String applyNo = StringUtil.checkNull(paramMap.get(r[1])).trim();
		if (applyNo.length() == 0) {
			return;
		}
		String type = r[0];
		String language = getLanguage(paramMap);

		Map<String, Object> p = new LinkedHashMap<String, Object>();
		p.put("APPLY_NO", applyNo);
		p.put("MODE", r[2]);
		p.put("language", language);

		// Khóa nhân viên: phiên lưu/duyệt song song cho cùng nhân viên phải chờ phiên này commit
		try {
			client.queryForObject(LEAVE.equals(type) ? "ess.applyClash.lockPersonByLeaveApplyNo"
					: "ess.applyClash.lockPersonByOtApplyNo", p);
		} catch (SQLException e) {
			// Không khóa được (timeout/deadlock): vẫn check trùng với dữ liệu đã commit
			log.warn("ApplyClashGuard: không khóa được nhân viên của đơn " + applyNo + " - " + e.getMessage());
		}

		Map clash = (Map) client.queryForObject(LEAVE.equals(type) ? "ess.applyClash.getLeaveClash"
				: "ess.applyClash.getOtClash", p);
		if (clash == null || clash.isEmpty()) {
			return;
		}
		String key = LEAVE.equals(type) ? "alert.message.ess.applyClash.leave" : "alert.message.ess.applyClash.ot";
		if (APPROVE.equals(r[2])) {
			key += ".approve";
		}
		String msg = getMessage(key, language);
		if (msg == null || msg.length() == 0) {
			msg = "Duplicate application time: {0} ({1} ~ {2})";
		}
		String[] args = new String[] {
				StringUtil.checkNull(clash.get("EMPID")) + " - " + StringUtil.checkNull(clash.get("LOCAL_NAME")),
				StringUtil.checkNull(clash.get("FROM_TIME")),
				StringUtil.checkNull(clash.get("TO_TIME")),
				StringUtil.checkNull(clash.get("TYPE_NAME")),
				StringUtil.checkNull(clash.get("AFFIRM_FLAG_NAME")),
				StringUtil.checkNull(clash.get("APPLY_NO")) };
		for (int i = 0; i < args.length; i++) {
			msg = msg.replace("{" + i + "}", args[i]);
		}
		log.info("ApplyClashGuard: " + statementName + " APPLY_NO=" + applyNo + " trùng với APPLY_NO=" + args[5]);
		throw new ApplyClashException(msg);
	}

	/** Check cho batch (insertForList/updateForList) sau khi executeBatch */
	public static void afterWriteList(SqlMapClient client, String statementName, List list) throws SQLException {
		if (list == null || !isGuarded(statementName)) {
			return;
		}
		for (Object o : list) {
			afterWrite(client, statementName, o);
		}
	}

	private static HttpServletRequest currentRequest() {
		RequestAttributes attrs = RequestContextHolder.getRequestAttributes();
		if (attrs instanceof ServletRequestAttributes) {
			return ((ServletRequestAttributes) attrs).getRequest();
		}
		return null;
	}

	/** Ngôn ngữ cho tên mã (GET_GLOBAL_NAME) */
	private static String getLanguage(Map paramMap) {
		String lang = StringUtil.checkNull(paramMap.get("interLanguage"));
		if (lang.length() == 0) {
			lang = StringUtil.checkNull(paramMap.get("language"));
		}
		if (lang.length() == 0) {
			try {
				HttpServletRequest request = currentRequest();
				if (request != null && SessionUtil.getLoginUserFromSession(request) != null) {
					lang = StringUtil.checkNull(SessionUtil.getLoginUserFromSession(request).getLanguage());
				}
			} catch (Exception e) {
				// bỏ qua
			}
		}
		return lang.length() == 0 ? "vi" : lang;
	}

	private static String getMessage(String key, String language) {
		try {
			HttpServletRequest request = currentRequest();
			if (request != null && SessionUtil.getLoginUserFromSession(request) != null) {
				return TipMessage.getTipMessage(key, request);
			}
		} catch (Exception e) {
			// fallback theo language bên dưới
		}
		try {
			return TipMessage.getTipMessage(key, language);
		} catch (Exception e) {
			return null;
		}
	}
}
