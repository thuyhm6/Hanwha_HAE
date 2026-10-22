<%@ page contentType="text/html; charset=UTF-8" language="java" errorPage=""%>
<%@ include file="/WEB-INF/view/inc/initTaglibs.jsp"%>
<%-- Chỉnh sửa nhân viên được phép thêm (Nghỉ bổ sung đặc biệt) --%>
<script type="text/javascript">
function f_save_updateEmpSpecial(form){
	var $box = $.pdialog.getCurrent();
	var startDate = $("#updateEmpSpecial_START_DATE", $box).val();
	var endDate = $("#updateEmpSpecial_END_DATE", $box).val();
	if(endDate != '' && endDate.substring(6,10) + endDate.substring(3,5) + endDate.substring(0,2)
			< startDate.substring(6,10) + startDate.substring(3,5) + startDate.substring(0,2)){
		alertMsg.error("<spring:message code='ar.attendanceEmpSpecial.alert.dateInvalid'/>");//Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu
		return false;
	}
	return validateCallback(form, dialogAjaxDoneWithForm);
}
</script>
<div class="pageContent">
	<form method="post" action="/ar/attendanceSettings/saveAttendanceEmpSpecial" class="pageForm required-validate" onsubmit="return f_save_updateEmpSpecial(this);">
		<input type="hidden" name="ID" value="${empSpecialInfo.ID}"/>
		<input type="hidden" name="EMPID" value="${fn:escapeXml(empSpecialInfo.EMPID)}"/>
		<div class="pageFormContent nowrap" layoutH="56">
			<dl>
				<dt><!-- Mã nhân viên --><spring:message code="ar.attendanceEmpSpecial.col.empId"/>:</dt>
				<dd><input type="text" readonly size="20" value="${fn:escapeXml(empSpecialInfo.EMPID)}"/></dd>
			</dl>
			<dl>
				<dt><!-- Họ và tên --><spring:message code="ar.attendanceEmpSpecial.col.name"/>:</dt>
				<dd><input type="text" readonly size="30" value="${fn:escapeXml(empSpecialInfo.LOCAL_NAME)}"/></dd>
			</dl>
			<dl>
				<dt><!-- Chức vụ --><spring:message code="ar.attendanceEmpSpecial.col.postGrade"/>:</dt>
				<dd><input type="text" readonly size="30" value="${fn:escapeXml(empSpecialInfo.POST_GRADE_NAME)}"/></dd>
			</dl>
			<dl>
				<dt><!-- Bộ phận (Team / Part / Cell) --><spring:message code="ar.attendanceEmpSpecial.detail.dept"/>:</dt>
				<dd><input type="text" readonly size="40" value="${fn:escapeXml(empSpecialInfo.TEAM_NAME)}<c:if test='${not empty empSpecialInfo.PART_NAME}'> / ${fn:escapeXml(empSpecialInfo.PART_NAME)}</c:if><c:if test='${not empty empSpecialInfo.CELL_NAME}'> / ${fn:escapeXml(empSpecialInfo.CELL_NAME)}</c:if>"/></dd>
			</dl>
			<dl>
				<dt><!-- Ngày bắt đầu --><spring:message code="ar.attendanceEmpSpecial.col.startDate"/>:</dt>
				<dd><input id="updateEmpSpecial_START_DATE" name="START_DATE" type="text" class="Wdate required" readonly size="20" value="${empSpecialInfo.START_DATE}" onClick="WdatePicker({dateFmt:'dd/MM/yyyy',lang:'en'})"/></dd>
			</dl>
			<dl>
				<dt><!-- Ngày kết thúc --><spring:message code="ar.attendanceEmpSpecial.col.endDate"/>:</dt>
				<dd><input id="updateEmpSpecial_END_DATE" name="END_DATE" type="text" class="Wdate" readonly size="20" value="${empSpecialInfo.END_DATE}" onClick="WdatePicker({dateFmt:'dd/MM/yyyy',lang:'en'})"/></dd>
			</dl>
			<dl>
				<dt><!-- Số ngày phép được sử dụng --><spring:message code="ar.attendanceEmpSpecial.col.allowDays"/>:</dt>
				<dd><input name="ALLOW_DAYS" type="text" class="number required" min="0" max="99999.99" size="20" value="${empSpecialInfo.ALLOW_DAYS}"/></dd>
			</dl>
			<dl>
				<dt><!-- Số ngày phép đã sử dụng --><spring:message code="ar.attendanceEmpSpecial.col.usedDays"/>:</dt>
				<dd><input type="text" readonly size="20" value="<fmt:formatNumber value='${empty empSpecialInfo.USED_DAYS ? 0 : empSpecialInfo.USED_DAYS}' maxFractionDigits='2' groupingUsed='false'/>"/></dd>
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
