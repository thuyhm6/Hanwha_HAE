<%@ page contentType="text/html; charset=UTF-8" language="java" errorPage=""%>
<%@ include file="/WEB-INF/view/inc/initTaglibs.jsp"%>
<%-- Thêm mới nhân viên được phép thêm (Nghỉ bổ sung đặc biệt) --%>
<script type="text/javascript">
function f_save_addEmpSpecial(form){
	var $box = $.pdialog.getCurrent();
	//Mã nhân viên lấy từ ô tìm kiếm (lookup)
	$("#addEmpSpecial_EMPID", $box).val($("input[name='dwz.person.empId']", $box).val());
	var startDate = $("#addEmpSpecial_START_DATE", $box).val();
	var endDate = $("#addEmpSpecial_END_DATE", $box).val();
	if(endDate != '' && endDate.substring(6,10) + endDate.substring(3,5) + endDate.substring(0,2)
			< startDate.substring(6,10) + startDate.substring(3,5) + startDate.substring(0,2)){
		alertMsg.error("<spring:message code='ar.attendanceEmpSpecial.alert.dateInvalid'/>");//Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu
		return false;
	}
	return validateCallback(form, dialogAjaxDoneWithForm);
}
</script>
<div class="pageContent">
	<form method="post" action="/ar/attendanceSettings/saveAttendanceEmpSpecial" class="pageForm required-validate" onsubmit="return f_save_addEmpSpecial(this);">
		<div class="pageFormContent nowrap" layoutH="56">
			<dl>
				<dt><!-- Mã nhân viên --><spring:message code="ar.attendanceEmpSpecial.col.empId"/>:</dt>
				<dd>
					<input name="dwz.person.personId" type="hidden" lookupGroup="person"/>
					<input name="EMPID" id="addEmpSpecial_EMPID" type="hidden"/>
					<input name="dwz.person.empId" type="text" class="required" readonly size="20" lookupGroup="person"/>
					<a class="btnLook" href="/ar/attendanceMintenance/viewEmpCalendarList?isEmployeement=1&firstFlag=1&limit=hr&pageNum=1" lookupGroup="person"><!-- Tìm --><spring:message code="ar.alert.message.viewattendencekeeper.chazhaodaihui"/></a>
				</dd>
			</dl>
			<dl>
				<dt><!-- Họ và tên --><spring:message code="ar.attendanceEmpSpecial.col.name"/>:</dt>
				<dd><input name="dwz.person.empName" type="text" readonly size="30" lookupGroup="person"/></dd>
			</dl>
			<dl>
				<dt><!-- Bộ phận --><spring:message code="ar.attendanceEmpSpecial.detail.dept"/>:</dt>
				<dd><input name="dwz.person.empDept" type="text" readonly size="40" lookupGroup="person"/></dd>
			</dl>
			<dl>
				<dt><!-- Ngày bắt đầu --><spring:message code="ar.attendanceEmpSpecial.col.startDate"/>:</dt>
				<dd><input id="addEmpSpecial_START_DATE" name="START_DATE" type="text" class="Wdate required" readonly size="20" onClick="WdatePicker({dateFmt:'dd/MM/yyyy',lang:'en'})"/></dd>
			</dl>
			<dl>
				<dt><!-- Ngày kết thúc --><spring:message code="ar.attendanceEmpSpecial.col.endDate"/>:</dt>
				<dd><input id="addEmpSpecial_END_DATE" name="END_DATE" type="text" class="Wdate" readonly size="20" onClick="WdatePicker({dateFmt:'dd/MM/yyyy',lang:'en'})"/></dd>
			</dl>
			<dl>
				<dt><!-- Số ngày phép được sử dụng --><spring:message code="ar.attendanceEmpSpecial.col.allowDays"/>:</dt>
				<dd><input name="ALLOW_DAYS" type="text" class="number required" min="0" max="99999.99" size="20"/></dd>
			</dl>
		</div>
		<div class="formBar">
			<ul>
				<li><div class="buttonActive"><div class="buttonContent"><button type="submit"><!-- Lưu --><spring:message code="public.title.submit"/></button></div></div></li>
				<li><div class="button"><div class="buttonContent"><button type="button" class="close"><!-- Hủy bỏ --><spring:message code="public.title.cancle"/></button></div></div></li>
			</ul>
		</div>
	</form>
</div>
