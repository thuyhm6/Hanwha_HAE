package com.ait.ar.action.attendanceSettings;

import java.util.HashMap;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.portlet.ModelAndView;

import com.ait.ar.service.ArAttendanceEmpSpecialSer;
import com.ait.sys.bean.AdminBean;
import com.ait.sys.service.ToolMenuSer;
import com.ait.web.i18n.TipMessage;
import com.ait.web.util.AuthorityUtil;
import com.ait.web.util.SessionUtil;
import com.ait.web.util.UiUtil;

/**
 * Quản lý phép thêm cho nhân viên (Nghỉ bổ sung đặc biệt - APPLY_TYPE_CODE = 29)
 * Bảng: AR_ATTENDANCE_EMP_SPECIAL
 */
@Controller
@RequestMapping(value = "/ar/attendanceSettings")
public class ArAttendanceEmpSpecialCtroller {

	@Autowired
	private ArAttendanceEmpSpecialSer arAttendanceEmpSpecialSer;
	@Autowired
	private ToolMenuSer toolMenuSer;
	@Autowired
	private AuthorityUtil authorityUtil;

	/**
	 * Màn hình danh sách nhân viên được phép thêm (tên method view*List để PageInterceptor hoạt động)
	 */
	@SuppressWarnings("unchecked")
	@RequestMapping(value = "/viewAttendanceEmpSpecial")
	public ModelAndView viewAttendanceEmpSpecialList(HttpServletRequest request,
			HttpServletResponse response, ModelMap modelMap) throws Exception {

		modelMap.put("empSpecialList", arAttendanceEmpSpecialSer.getEmpSpecialList(request));
		modelMap.put(UiUtil.TOTAL_COUNT_NAME, arAttendanceEmpSpecialSer.getEmpSpecialListCn(request));

		// Quyền toolbar: theo menuNo; super user có toàn quyền
		Object toolbarInfo = request.getParameter("menuNo") != null ? toolMenuSer.getToolMenu(request) : null;
		AdminBean admin = SessionUtil.getLoginUserFromSession(request);
		if (admin != null && authorityUtil.isSuperUser(admin.getPersonId()) > 0) {
			Map<String, String> superInfo = new HashMap<String, String>();
			superInfo.put("SELECTR", "1");
			superInfo.put("INSERTR", "1");
			superInfo.put("UPDATER", "1");
			superInfo.put("DELETER", "1");
			toolbarInfo = superInfo;
		}
		modelMap.put("toolbarInfo", toolbarInfo);

		return new ModelAndView("/ar/attendanceSettings/viewAttendanceEmpSpecial", modelMap);
	}

	/**
	 * Dialog thêm mới
	 */
	@RequestMapping(value = "/addAttendanceEmpSpecialView")
	public ModelAndView addAttendanceEmpSpecialView(HttpServletRequest request,
			HttpServletResponse response, ModelMap modelMap) throws Exception {
		return new ModelAndView("/ar/attendanceSettings/addAttendanceEmpSpecialView", modelMap);
	}

	/**
	 * Dialog chỉnh sửa (tham số ID)
	 */
	@RequestMapping(value = "/updateAttendanceEmpSpecialView")
	public ModelAndView updateAttendanceEmpSpecialView(HttpServletRequest request,
			HttpServletResponse response, ModelMap modelMap) throws Exception {
		modelMap.put("empSpecialInfo", arAttendanceEmpSpecialSer.getEmpSpecialInfo(request));
		return new ModelAndView("/ar/attendanceSettings/updateAttendanceEmpSpecialView", modelMap);
	}

	/**
	 * Lưu (thêm mới khi ID rỗng, cập nhật khi có ID) - gọi từ dialog, thành công thì tải lại danh sách theo form tìm kiếm
	 */
	@RequestMapping(value = "/saveAttendanceEmpSpecial", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> saveAttendanceEmpSpecial(HttpServletRequest request) throws Exception {
		Map<String, Object> map = new HashMap<String, Object>();
		boolean isAdd = request.getParameter("ID") == null || "".equals(request.getParameter("ID"));

		int result = arAttendanceEmpSpecialSer.saveEmpSpecial(request);
		if (result == ArAttendanceEmpSpecialSer.SAVE_OK) {
			map.put("statusCode", "200");
			map.put("message", TipMessage.getTipMessage(isAdd ? "alert.message.add_success" : "alert.message.update_success", request));
			map.put("formId", "empSpecial_searchForm");//dialogAjaxDoneWithForm: tải lại danh sách + đóng dialog
		} else {
			String key;
			switch (result) {
			case ArAttendanceEmpSpecialSer.SAVE_EMP_NOT_FOUND:
				key = "ar.attendanceEmpSpecial.alert.empNotFound";
				break;
			case ArAttendanceEmpSpecialSer.SAVE_DATE_INVALID:
				key = "ar.attendanceEmpSpecial.alert.dateInvalid";
				break;
			case ArAttendanceEmpSpecialSer.SAVE_OVERLAP:
				key = "ar.attendanceEmpSpecial.alert.overlap";
				break;
			case ArAttendanceEmpSpecialSer.SAVE_DAYS_INVALID:
				key = "ar.attendanceEmpSpecial.alert.daysInvalid";
				break;
			default:
				key = isAdd ? "alert.message.add_fail" : "alert.message.update_fail";
			}
			map.put("statusCode", "300");
			map.put("message", TipMessage.getTipMessage(key, request));
		}
		return map;
	}

	/**
	 * Xóa các bản ghi đã chọn (jsonData: [{"ID":"..."}])
	 */
	@RequestMapping(value = "/deleteAttendanceEmpSpecial", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> deleteAttendanceEmpSpecial(HttpServletRequest request) throws Exception {
		Map<String, Object> map = new HashMap<String, Object>();
		if (arAttendanceEmpSpecialSer.deleteEmpSpecial(request) == 1) {
			map.put("statusCode", "200");
			map.put("message", TipMessage.getTipMessage("alert.message.delete_success", request));
		} else {
			map.put("statusCode", "300");
			map.put("message", TipMessage.getTipMessage("alert.message.delete_fail", request));
		}
		return map;
	}
}
