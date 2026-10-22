<%@ page contentType="text/html; charset=UTF-8" language="java" errorPage=""%>
<%@ include file="/WEB-INF/view/inc/initTaglibs.jsp"%>
<%-- Quản lý phép thêm cho nhân viên (Nghỉ bổ sung đặc biệt - APPLY_TYPE_CODE = 29) - bảng AR_ATTENDANCE_EMP_SPECIAL --%>
<script type="text/javascript">
//Xóa các dòng đã chọn
function f_delete_empSpecial(callback){
	var jsonData = '[';
	$.each($("input[name='c_empSpecial']:checked", navTab.getCurrentPanel()), function(i, obj){
		if(jsonData.length > 1){
			jsonData += ',';
		}
		jsonData += '{ "ID": "' + obj.value + '" }';
	});
	jsonData += ']';
	if(jsonData.length == 2){
		alertMsg.error("<spring:message code='ar.attendanceEmpSpecial.alert.chooseDelete'/>");//Vui lòng chọn dữ liệu cần xóa
		return false;
	}
	alertMsg.confirm("<spring:message code='button.delete.sure'/>", {//Đồng ý xóa không?
		okCall: function(){
			$.ajax({
				type: 'POST',
				url: '/ar/attendanceSettings/deleteAttendanceEmpSpecial',
				data: [{ name: 'jsonData', value: jsonData }],
				dataType: "json",
				cache: false,
				success: callback || navTabAjaxDone,
				error: DWZ.ajaxError
			});
		}
	});
	return false;
}

//Double-click 1 dòng -> mở dialog chỉnh sửa
function f_edit_empSpecial(id){
	<c:if test="${toolbarInfo.UPDATER == '1'}">
	$.pdialog.open("/ar/attendanceSettings/updateAttendanceEmpSpecialView?ID=" + id, "updateAttendanceEmpSpecialView",
		"<spring:message code='ar.attendanceEmpSpecial.detail.edit'/>", {width:650, height:340, mask:true});
	</c:if>
}
</script>

<div class="pageHeader">
	<form id="empSpecial_searchForm" onsubmit="return navTabSearch(this);" action="/ar/attendanceSettings/viewAttendanceEmpSpecial" rel="pagerForm" method="post">
		<input type="hidden" name="menuNo" value="${param.menuNo}"/>
		<div class="searchBar">
			<table class="searchContent">
				<tr>
					<!-- Mã nhân viên -->
					<td><spring:message code="ar.attendanceEmpSpecial.col.empId"/>:</td>
					<td><input type="text" name="seach_EMPID" value="${EMPID}" size="15"/></td>
					<!-- Họ và tên -->
					<td><spring:message code="ar.attendanceEmpSpecial.col.name"/>:</td>
					<td><input type="text" name="seach_LOCAL_NAME" value="${LOCAL_NAME}" size="20"/></td>
					<!-- Chức vụ -->
					<td><spring:message code="ar.attendanceEmpSpecial.col.postGrade"/>:</td>
					<td>
						<ait:SelectSyCodeCombinByCpnyID name="seach_POST_GRADE_NO" combinParentNo="14015814,14015815"
							cnpyID="${LoginUser.cpnyId}" limit="all" selected="${POST_GRADE_NO}"/>
					</td>
				</tr>
			</table>
			<div class="subBar">
				<ul>
					<li><div class="buttonActive"><div class="buttonContent"><button type="submit"><!-- Tra cứu --><spring:message code="public.title.search"/></button></div></div></li>
				</ul>
			</div>
		</div>
	</form>
</div>

<div class="pageContent">
	<c:set value="dialog" var="add_tab"/>
	<c:set value="650" var="add_width"/>
	<c:set value="340" var="add_height"/>
	<c:set value="/ar/attendanceSettings/addAttendanceEmpSpecialView" var="add_Url"/>
	<%-- rel riêng: tránh trùng id "_blank" với dialog lookup nhân viên (nếu trùng, chọn NV xong sẽ đóng luôn dialog thêm) --%>
	<c:set value="addAttendanceEmpSpecialView" var="add_rel"/>
	<c:set value="0" var="delete_target_exit"/>
	<c:set value="javascript:f_delete_empSpecial(navTabAjaxDone);" var="delete_Url"/>
	<c:set value="dialog" var="edit_tab"/>
	<c:set value="650" var="edit_width"/>
	<c:set value="340" var="edit_height"/>
	<c:set value="/ar/attendanceSettings/updateAttendanceEmpSpecialView?ID={empSpecialId}" var="edit_Url"/>
	<c:set value="updateAttendanceEmpSpecialView" var="edit_rel"/>
	<%@ include file="/WEB-INF/view/inc/includeButton.jsp"%>

	<c:set var="startNo" value="${((empty pageNum ? 1 : pageNum) - 1) * (empty numPerPage ? 0 : numPerPage)}"/>
	<table class="table" width="100%" layoutH="140">
		<thead>
			<tr>
				<th width="30" align="center"><input type="checkbox" class="checkboxCtrl" group="c_empSpecial"></th>
				<th width="40"><!-- STT --><spring:message code="ar.attendanceEmpSpecial.col.no"/></th>
				<th width="100"><!-- Mã nhân viên --><spring:message code="ar.attendanceEmpSpecial.col.empId"/></th>
				<th width="160"><!-- Họ và tên --><spring:message code="ar.attendanceEmpSpecial.col.name"/></th>
				<th width="120"><!-- Chức vụ --><spring:message code="ar.attendanceEmpSpecial.col.postGrade"/></th>
				<th width="140"><!-- Team --><spring:message code="ar.attendanceEmpSpecial.col.team"/></th>
				<th width="140"><!-- Part --><spring:message code="ar.attendanceEmpSpecial.col.part"/></th>
				<th width="140"><!-- Cell --><spring:message code="ar.attendanceEmpSpecial.col.cell"/></th>
				<th width="100"><!-- Ngày bắt đầu --><spring:message code="ar.attendanceEmpSpecial.col.startDate"/></th>
				<th width="100"><!-- Ngày kết thúc --><spring:message code="ar.attendanceEmpSpecial.col.endDate"/></th>
				<th width="110"><!-- Số ngày phép được sử dụng --><spring:message code="ar.attendanceEmpSpecial.col.allowDays"/></th>
				<th width="110"><!-- Số ngày phép đã sử dụng --><spring:message code="ar.attendanceEmpSpecial.col.usedDays"/></th>
			</tr>
		</thead>
		<tbody>
			<c:forEach items="${empSpecialList}" var="item" varStatus="i">
				<tr target="empSpecialId" rel="${item.ID}" style="cursor:pointer;" ondblclick="f_edit_empSpecial('${item.ID}');">
					<td><input type="checkbox" name="c_empSpecial" value="${item.ID}"></td>
					<td>${startNo + i.count}</td>
					<td>${fn:escapeXml(item.EMPID)}</td>
					<td>${fn:escapeXml(item.LOCAL_NAME)}</td>
					<td>${fn:escapeXml(item.POST_GRADE_NAME)}</td>
					<td>${fn:escapeXml(item.TEAM_NAME)}</td>
					<td>${fn:escapeXml(item.PART_NAME)}</td>
					<td>${fn:escapeXml(item.CELL_NAME)}</td>
					<td>${item.START_DATE}</td>
					<td>${item.END_DATE}</td>
					<td align="right"><fmt:formatNumber value="${empty item.ALLOW_DAYS ? 0 : item.ALLOW_DAYS}" maxFractionDigits="2"/></td>
					<%-- Đã dùng vượt số ngày được phép -> tô đỏ để quản lý dễ phát hiện --%>
					<td align="right" <c:if test="${item.USED_DAYS > (empty item.ALLOW_DAYS ? 0 : item.ALLOW_DAYS)}">style="color:red;font-weight:bold;"</c:if>>
						<fmt:formatNumber value="${empty item.USED_DAYS ? 0 : item.USED_DAYS}" maxFractionDigits="2"/>
					</td>
				</tr>
			</c:forEach>
		</tbody>
	</table>
	<%-- Giữ menuNo (quyền toolbar) + điều kiện tìm kiếm khi chuyển trang --%>
	<c:url value="/ar/attendanceSettings/viewAttendanceEmpSpecial" var="pageUrl">
		<c:param name="menuNo" value="${param.menuNo}"/>
		<c:param name="seach_EMPID" value="${EMPID}"/>
		<c:param name="seach_LOCAL_NAME" value="${LOCAL_NAME}"/>
		<c:param name="seach_POST_GRADE_NO" value="${POST_GRADE_NO}"/>
	</c:url>
	<%@ include file="/WEB-INF/view/inc/initPagination.jsp"%>
</div>
