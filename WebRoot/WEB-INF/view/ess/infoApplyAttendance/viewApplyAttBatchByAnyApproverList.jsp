<%@ page contentType="text/html; charset=UTF-8" language="java"  errorPage="" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/view/inc/initTaglibs.jsp"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<script>
$(document).ready(function(){
     $("#viewApplyAttBatchByAnyApproverList_Serch",navTab.getCurrentPanel()).click(function(){
			$("#viewApplyAttBatchByAnyApproverList",navTab.getCurrentPanel()).submit();
	   });
     $('#LeaveApplyAffirmTable',navTab.getCurrentPanel()).on( 'draw.dt', function () {
			initEditFun_ess3469();
			getLeaveTypeCode_ess3469();
		} );
	$(".orderList",navTab.getCurrentPanel()).dataTable({
		"bPaginate": true,    //分页
	    "bAutoWidth":false,//表格宽度自动变化
	    "bProcessing":true,
	    "lengthMenu": [[50,100,200, 500], [50,100,200, 500]],
		"bLengthChange": true,  //按多少条记录显示下拉框
		"iDisplayLength": 50, //默认每页显示的记录数
		"bFilter": true,   //开启快速过滤功能（过滤整个表，可以指定那些列过滤，或者不过滤），本功能默认是开启的，
     	"searching": true,//本地搜索
		"bSort": true,   //排序功能
		"bInfo": true,   //显示datatables的信息（底部的页数，条目数信息）
		"bScrollInfinite":true,
	     "orderClasses": false,
	     "order":[],//初始化不用自动排序
	     "scrollY": $(document.body).height() - 390,
	     "scrollX": $(document.body).width(),
	     "scrollCollapse": false,
	     "deferRender":true,
	        "columnDefs": [//自定义排序类型
		                     { "orderable": false, "targets": [1] }
	                     ],
	    "fixedColumns":{leftColumns: 3},
        "oLanguage": {//多语言配置
		//正在加载中......
    	"sProcessing": "<spring:message code='ess.message.loading' />",
        //查询不到相关数据！
        "sZeroRecords": "<spring:message code='ess.message.NOT_FOUND_DATA' />",
        //表中无数据存在！
        "sEmptyTable": "<spring:message code='ess.message.NOT_FOUND_DATA_FROM_TABLE' />",
        //快速筛选
        "sSearch": "<spring:message code='ess.message.rapid_screening' />",
        //每页 _MENU_ 条记录
        "sLengthMenu": "<spring:message code='ess.message.page_of_lines' />",
        //从 _START_ 到 _END_ /共 _TOTAL_ 条数据
        "sInfo": "<spring:message code='ess.message.sum_begin_to_end' />",
        //(从 _MAX_ 条记录过滤)
        "sInfoFiltered": "<spring:message code='ess.message.filter_from_max' />",
        "oPaginate": {
            //上一页
            "sPrevious": "<spring:message code='ess.message.previous_page' />",
            //下一页
            "sNext": "<spring:message code='ess.message.next_page' />"
            }
        },
        "sDom":'<"top"r<"clear">fBl>t<"bottom"ip<"clear">>',
        "buttons": [] 
		});
	init_ess3469();
});
function init_ess3469(){
	var ids= document.getElementsByName("BATCH_LEAVE");
	for(var i=0;i<ids.length;i++){
			var index = ids[i].id.substring(12);
			callength(index, true);
	}
}
function getLeaveTypeCode_ess3469(){
	$.ajax({
		type:'post',
		url:'/ess/infoApplyAttendance/getLeaveTypeCode' ,
		data:null,
		dataType:"json",
		cache: false,
		success: function(res){
			$.each($("input[name='BATCH_LEAVE']"),function(i, obj) {
				var index = obj.id.substring(12);
				$("#LEAVE_TYPE_CODE_NAME_"+index).attr("sysValue",res.LEAVE_TYPE_CODE);
			});
		},
		error: DWZ.ajaxError
		});
}
function initEditFun_ess3469(){
	$('.orderList tbody tr td:[sysLog="text"]',navTab.getCurrentPanel()).editable({type:'text',
		onblur:function(val,settings){
			var index = $(this).attr("sysIndex");
			$("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).attr("checked",true); 
			$(this).html(val);
			$("#modifyFlag_" + index,navTab.getCurrentPanel()).html("modify");
			this.editing = false;
		}
	});
	$('.orderList tbody tr td:[sysLog="date"]',navTab.getCurrentPanel()).editable({type:'date1',
		onblur:function(val,settings){
			var index = $(this).attr("sysIndex");
			$("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).attr("checked",true); 
			$("#modifyFlag_" + index,navTab.getCurrentPanel()).html("modify");
			this.editing = false;
		}
	});
	$('.orderList tbody tr td:[sysLog="select"]').editable({type:'select',
		onblur:function(val,settings){
		    var leaveTypeCode = $('select', this).val();
			$(this).html(val);
			var index = $(this).attr("sysIndex");

			//如果是休假类型，则取出code放入隐藏域
			if($(this).attr("id").substring(0,20) == 'LEAVE_TYPE_CODE_NAME'){
				$("#LEAVE_TYPE_CODE_" + index,navTab.getCurrentPanel()).val(leaveTypeCode);
		    }
			
			callength(index);
			 $("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).attr("checked",true); 
			$("#modifyFlag_" + index,navTab.getCurrentPanel()).html("modify");
			this.editing = false;
		}
	});
	$('.orderList tbody tr td:[sysLog="lookUp"]').editable({type:'lookUp',
		onblur:function(val,settings){
			var index = $(this).attr("sysIndex");
			$(this).html(val);
			submitKeyClick_applyAttenance(val,index);
			 $("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).attr("checked",true); 
			$("#modifyFlag_" + index,navTab.getCurrentPanel()).html("modify");
			this.editing = false;
		}
	});
	var ids= document.getElementsByName("BATCH_LEAVE");
	for(var i=0;i<ids.length;i++){
			var index = ids[i].id.substring(12);
			callength(index, true);
	}
}
function saveApplyAttenanceBatchInfo(){
	var flag = true;
	var jsonData = '[';
		$.each($("input[name='BATCH_LEAVE']"),function(i, obj) {
			if (obj.checked) {
				if (jsonData.length > 1) {
					jsonData += ',{';
				} else {
					jsonData += '{';
				}
				var index = obj.id.substring(12);
				var business = $("#BUSINESS_YN_"+index,navTab.getCurrentPanel()).attr("checked");
				if(business=='checked'){
					$("#BUSINESS_YN_"+index,navTab.getCurrentPanel()).val("1");
				}else{
					$("#BUSINESS_YN_"+index,navTab.getCurrentPanel()).val("0");
				}
				jsonData += ' "APPLY_NO": "' + obj.value + '" ,';
				jsonData += ' "PERSON_ID": "' + $("#EMPID_"+index,navTab.getCurrentPanel()).attr('sysPersonId') + '" ,';
				jsonData += ' "LOCAL_NAME": "' + $("#LOCAL_NAME_"+index,navTab.getCurrentPanel()).html()+ '" ,';
				jsonData += ' "LEAVE_TYPE_CODE":"'+ $("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val() +'" ,';
				jsonData += ' "LEAVE_FROM_DATE":"'+ $("#FROM_DATE_"+index,navTab.getCurrentPanel()).html() +'" ,';
				jsonData += ' "LEAVE_TO_DATE":"'+ $("#TO_DATE_"+index,navTab.getCurrentPanel()).html() +'" ,';
				jsonData += ' "LEAVE_FROM_TIME":"'+ $("#FROM_DATE_"+index,navTab.getCurrentPanel()).html() +" "+ $("#FROM_TIME_"+index,navTab.getCurrentPanel()).html() +'" ,';
				jsonData += ' "LEAVE_TO_TIME":"'+ $("#TO_DATE_"+index,navTab.getCurrentPanel()).html() +" "+ $("#TO_TIME_"+index,navTab.getCurrentPanel()).html()+'" ,';
				jsonData += ' "APPLY_LENGTH":"'+ $("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val() +'" ,';
				jsonData += ' "BUSINESS_YN":"'+ $("#BUSINESS_YN_"+index,navTab.getCurrentPanel()).val() +'" ,';
				jsonData += ' "BUSINESS_ADDRESS":"'+ $("#BUSINESS_ADDRESS_"+index,navTab.getCurrentPanel()).html() +'" ,';
				jsonData += ' "LEAVE_REASON":"'+ $("#LEAVE_REASON_"+index,navTab.getCurrentPanel()).html() +'" ,';

				var affirmJsonData = '[';
				var tb2 = document.getElementById("addApplyLeaveAffirm_list_"+index);
				if(tb2.rows.length > 0){
                    for(var i=0;i<tb2.rows.length;i++){
                    	var temp = tb2.rows[i].id.substring(15);
                    	if($("[id='dwz.person.AFFIRMOR_IDApplyLeave" + temp +"']",navTab.getCurrentPanel()).val() != null 
                            	&& $("[id='dwz.person.AFFIRMOR_IDApplyLeave" + temp +"']",navTab.getCurrentPanel()).val() != ''){
	                    	if (affirmJsonData.length > 1) {
	                    		affirmJsonData += ',{';
	        				} else {
	        					affirmJsonData += '{';
	        				}
	                    	affirmJsonData += ' "AFFIRM_LEVEL": "' + $("#rowIndex_"+temp,navTab.getCurrentPanel()).html() + '" ,';
	                    	affirmJsonData += ' "AFFIRM_TYPE": "' + $("#approvType"+temp,navTab.getCurrentPanel()).val() + '" ,';
	                    	affirmJsonData += ' "AFFIRMOR_ID": "' + $("[id='dwz.person.AFFIRMOR_IDApplyLeave" + temp +"']",navTab.getCurrentPanel()).val() + '"';
	                    	affirmJsonData += '}';
                        	}
                    	}
			    }
			    affirmJsonData += ']';
			    if(affirmJsonData.length == 2){
			    	flag = false;
			     	return false;
				}
			    jsonData += ' "affirmJsonData": '+affirmJsonData+'';
				jsonData += '}';
			}
		});
		jsonData += ']';
		var ids= document.getElementsByName("BATCH_LEAVE");
		for(var i=0;i<ids.length;i++){
			if(ids[i].checked){
				checked=true;
				var index = ids[i].id.substring(12);
				var sysPersonId = $("#EMPID_"+index,navTab.getCurrentPanel()).attr('sysPersonId');
				//判定可优化 直接调用 CHECK_LEAVE_TIME_SPC_法人  函数，或者去后台调函数，像个人考勤申请那样
				if(sysPersonId == null||sysPersonId==''){
					alertMsg.error("<spring:message code='ar.viewarcardrecord.title.empidnotnull' />");//社号不能为空
					return false;
				}
				//Nghỉ bổ sung đặc biệt: kiểm tra lại trước khi lưu
				if(!checkSpecialLeave_ess3469(index)){
					return false;
				}
				if($("#AFFIRM_FLAG_"+index,navTab.getCurrentPanel()).val()!='14014308' && $("#AFFIRM_FLAG_"+index,navTab.getCurrentPanel()).val()!=''){
					alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.SHENPIZHUANGTAIWEITONGGUO.b' />");//审批状态为通过才能保存
					return false;
				}
				 if($("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val()=='0' || $("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val()==''){
					alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.SHICHANGBUNENGDENGYULING.b' />");//时长不能等于0
					return false;
				} 
				leaveFromDate=$("#FROM_DATE_"+index,navTab.getCurrentPanel()).html() +" "+ $("#FROM_TIME_"+index,navTab.getCurrentPanel()).html();
				leaveToDate=$("#TO_DATE_"+index,navTab.getCurrentPanel()).html() +" "+ $("#TO_TIME_"+index,navTab.getCurrentPanel()).html();
				var applyNo = $("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).val();
				if(leaveFromDate.substring(0,1)=="<"){
					alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.QINGQUEDINGKAISHIRIQI.b' />");//请确定开始日期
					return false;
				}
				if(leaveToDate.substring(0,1)=="<"){
					alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.QINGQUEDINGJIESHURIQI.b' />");//请确定结束日期
					return false;
				}
				var tb2 = document.getElementById("addApplyLeaveAffirm_list_"+index);
			   	if(tb2.rows.length == 0 || flag == false){
			   		alertMsg.error("<spring:message code='alert.message.pleaseFirstSetRuler.b' />");//请先设置决裁者
					return false;
			   	}
				$.ajax({
					 cache: false,
					 type: 'post',
					 url: '/hrm/recruitManage/doSql',
					 data:{sql:"select AR_GET_LEAVE_CLASH('"+applyNo+"','"+sysPersonId+"',to_char(to_date('" + leaveFromDate + "','DD-MM-YYYY HH24:MI'),'YYYY-MM-DD HH24:MI'),to_char(to_date('" + leaveToDate + "','DD-MM-YYYY HH24:MI'),'YYYY-MM-DD HH24:MI')) FLAG from dual"},
					 dataType:"json",
					 success: function(data) {
						var flag = data.result[0].FLAG;
						if(flag>0){
							alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.KAOQINCHONGTUJIANCHASHIJIAN.b' />");//与已有考勤冲突，请检查该时间内是否已经申请
							return false;
						}else if(flag == -1){
							alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.BAOHANKAOQINGUANBIDESHIJIAN.b' />");//包含考勤关闭的时间
							return false;
						}else if(flag == -2){
							alertMsg.error("<spring:message code='ar.viewArOvertimeManaget_fast.Include_apply_closed.b' />");//包含申请关闭的日期
							return false;
						}else if(flag == -3){
							alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.NIANJIATIANSHUBUZU.b' />");//年假天数不足
							return false;
						}
					 },
					 error:DWZ.ajaxError
				}); 
				var leaveTypeCode = $("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val();
				if($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val()==''){
					alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.KAOQINBUNENGWEIKONG.b' />");//考勤状态不能为空
					return false;
				}
				if($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val()=='26'){//年假
					var dayHours = 0;
					$.ajax({
						 cache: false,
						 type: 'post',
						 url: '/hrm/recruitManage/doSql',
						 async:false, 
						 data:{sql:"select AR_GET_DAY_HOURS('" + sysPersonId + "',to_char(to_date('" + leaveFromDate + "','DD-MM-YYYY HH24:MI:SS'),'YYYY-MM-DD HH24:MI:SS')) DAY_HOURS from dual"},
						 dataType:"json",
						 success: function(data) {
							dayHours = data.result[0].DAY_HOURS;
						 },
						 error:DWZ.ajaxError
					});
					let left = parseFloat($("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val());

					let right = parseFloat($("#SHENGYU_VAC_CNT_"+index,navTab.getCurrentPanel()).html()) * dayHours;
					right = Math.round(right * 100) / 100;
					
					

					/*if (left > right) {
						alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.NIANJIATIANSHUBUZU.b' />");//年假天数不足
						return false;
					}
					 	if(parseFloat($("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val()) > parseFloat($("#SHENGYU_VAC_CNT_"+index,navTab.getCurrentPanel()).html())* dayHours){
						alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.NIANJIATIANSHUBUZU.b' />");//年假天数不足
						return false;
					} 
					 if(parseFloat($("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val()) % 4 != 0){
						alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.FANGJIAZUIXIAOBANTIAN.b' />");//休假最小指是半天
						return false;
					}  */
				}
				
				var leaveReson = $("#LEAVE_REASON_"+index,navTab.getCurrentPanel()).html();
				if (leaveReson == '' || leaveReson == ' ') {
	            	alertMsg.info("<spring:message code='ga.viewApplyCard.APPLY_REASON_NOT_NULL.d' />");
	    			return false;
	            }
				if($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val()=='124851' ){
				var business_addr = $("#BUSINESS_ADDRESS_"+index,navTab.getCurrentPanel()).html();
				if($("#BUSINESS_YN_"+index,navTab.getCurrentPanel()).val()=='1' ){
				if (business_addr == '' || business_addr == ' ') {
	            	alertMsg.info("<spring:message code='ga.affirmApplyGeneralAffairs.dizhibunengweikong' />");
	    			return false;
	            }
				}
				}
				if($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val()=='18135' ){//事假
					/* if(parseFloat($("#SHENGYU_VAC_CNT_"+index,navTab.getCurrentPanel()).html()) >= 0.5){
						alertMsg.error("<spring:message code='alert.message.ess.infoApply.haveAnnualCannotApplyPersonalLeave' />");//已有年假
						return false;
					} */
					/* if(parseFloat($("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val()) % 4 != 0){
						alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.FANGJIAZUIXIAOBANTIAN.b' />");//休假最小指是半天
						return false;
					}*/
				}
				/* if (leaveTypeCode == '14015956' || leaveTypeCode == '15821' || leaveTypeCode == '14013816') {
					if(parseFloat($("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val()) % 8 != 0 && parseFloat($("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val()) % 7 != 0){
						alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.FANGJIAZUIXIAOYITIAN.b' />");//休假最小指是1天
						return false;
					}
				} */
				/* if($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val()=='28'){
					var leaveFromDate=$("#FROM_DATE_"+index,navTab.getCurrentPanel()).html() ;
					var leave_from_date_format = leaveFromDate.substring(0,2)+ '/' + leaveFromDate.substring(3,5) + '/' + leaveFromDate.substring(6,10); 
					var compareLeaveFromDate = leave_from_date_format + " 00:00:00";
					var compareProbDate = $("#END_PROBATION_DATE_"+index,navTab.getCurrentPanel()).val() + " 00:00:00" ;
					if (comptime(compareProbDate,compareLeaveFromDate)!=1) {
						alertMsg.error('<spring:message code="alert.message.ess.infoApply.paternityNotLaterThanStartDate"/>');//转正时候才能使用陪产假
						return false;
					}
				} */
				if ($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val() == '141474') {
					if (parseFloat($("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val()) > 180) {
						alertMsg.error('<spring:message code="alert.message.ess.infoApply.womenDayCanNotExceedThreeHours"/>');//妇女节假不能超过3小时
						return false;
					}
				}
				if ($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val() == '80000229') {
					if (parseFloat($("#APPLY_LENGTH_DAY_"+index,navTab.getCurrentPanel()).val()) > 1) {
						alertMsg.error('<spring:message code="ess.infoApplyAttendance.ATTENDANCE_DAY_CAN_NOT_GREATER_THAN" /> 1');//超过1
						return false;
					}
				}
				if ($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val() == '23') {
					if (parseFloat($("#APPLY_LENGTH_DAY_"+index,navTab.getCurrentPanel()).val()) > 5) {
						alertMsg.error('<spring:message code="alert.message.YOUXINSANGJIAZUIDUOSANTIAN.b" />');//不能超过3
						return false;
					}
				}
				if ($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val() == '16415') {
					if (parseFloat($("#APPLY_LENGTH_DAY_"+index,navTab.getCurrentPanel()).val()) < 1) {
						alertMsg.error('<spring:message code="ar.viewApplyAttenanceManagentInfoList.FANGJIAZUIXIAOYITIAN.b" />');//不能超过3
						return false;
					}
				}
				if ($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val() == '22') {
					if (parseFloat($("#APPLY_LENGTH_DAY_"+index,navTab.getCurrentPanel()).val()) > 5) {
						alertMsg.error('<spring:message code="alert.message.GERENHUNJIAZUIDUOSANTIAN.b" />');//.超过5
						return false;
					}
				}
				/*if($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).html()=='<spring:message code="ar.viewArAnnualStandard.title.tiaoxiu" />'){//调休
					if(parseFloat($("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val()) > parseFloat($("#TOT_SHENGYU_CNT_"+index,navTab.getCurrentPanel()).html())){
						alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.TIAOXIUSHISHUBUZU.b' />");//调休时数不足
						return false;
					}
				}                                                                                 //哺乳假(集中)
				
				//南京医疗期天数判断
				<c:if test="${LoginUser.cpnyId eq 'SPC_NJ'}">
				if($("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).html()=='<spring:message code="ar.menu.title.bingjia" />'){//病假
					$.ajax({
						 cache: false,
						 type: 'post',
						 url: '/hrm/recruitManage/doSql',
						 data:{sql:"select CHECK_LEAVE_TIME_SPC_NJ('','"+leaveFromDate+"','"+leaveToDate+"','"+sysPersonId+"','15821') RETURN_FLAG from dual"},
						 dataType:"json",
						 success: function(data) {
							var returnFlag = data.result[0].RETURN_FLAG;
							if(returnFlag != 'OK'){
								alertMsg.error(returnFlag);
								return false;
							}
						 },
						 error:DWZ.ajaxError
					});
				}
				</c:if>*/
			}
		}
		if (jsonData.length == 2) {
			//请选择要添加的数据
			alertMsg.error("<spring:message code='ar.alert.message.viewardetail.choosetoadd'/>");
			return false;
		}
		alertMsg.confirm("<spring:message code='ar.alert.message.viewArAnnualStandard.consubmit'/>",{
	 		okCall:function(){
		 		$.ajax({
		 			type:'post',
		 			url:'/ess/infoApplyAttendance/saveAttApplyInfoByAnyApproverForBatch' ,
		 			data:[{ name: 'jsonData', value: jsonData }],
		 			dataType:"json",
					cache: false,
					success: function(data){ //请求成功后处理函数。
						if(data.statusCode=="200"){
							navTabSearch($("#viewApplyAttBatchByAnyApproverList"));
							alertMsg.correct(data.message);
						}else{
							if(data.result=="2"){
								alertMsg.info(data.message);
							}else{
								alertMsg.error(data.message);
							}
						}   
			   	 	}  ,
					error: DWZ.ajaxError
		 		});
	 		}
		});
	 	return false;
}
 function addApplyAttenanceBatchInfo(){
	 $.ajax({
			type:'post',
			url:'/ess/infoApplyAttendance/addAttendanceApplyInfoForBatch',
			dataType:null,
			success: function(data){ //请求成功后处理函数。
				navTab.reload('/ess/infoApplyAttendance/viewApplyAttBatchByAnyApproverList?type=add&firstFlag=N&seach_START_DATE=${START_DATE}&seach_END_DATE=${END_DATE}');
	   	 	}  ,
			error: DWZ.ajaxError});
} 
 
//比较时间 格式 dd-mm-yyyy hh:mi:ss 
 function comptime(beginTime,endTime){
 	var beginTimes=beginTime.substring(0,10).split('/');
 	var endTimes=endTime.substring(0,10).split('/');
 	
 	beginTime=beginTimes[2]+'/'+beginTimes[1]+'/'+beginTimes[0]+' '+beginTime.substring(10,19);
 	endTime=endTimes[2]+'/'+endTimes[1]+'/'+endTimes[0]+' '+endTime.substring(10,19);

 	var a =(Date.parse(endTime)-Date.parse(beginTime))/3600/1000;
 	if(a<0){
 		return -1;
 	}else if (a>0){
 		return 1;
 	}else if (a==0){
 		return 0;
 	}else{
 		return 'exception';
 	}
 }
 
 function delLeaveApplyCallbackBatch(OP_FLAG,form,callback) {
		var $form=null;
		if($('#'+form).length>0)
			$form=$('#'+form);
		else
	 		$form = $(form);
		
		if (!$form.valid()) {
			return false;
		}
	    var checked=false;
		var ids= document.getElementsByName("BATCH_LEAVE");
		for(var i=0;i<ids.length;i++){
			if(ids[i].checked){
				checked=true;
				
				var index = ids[i].id.substring(12);
				var sysPersonId = $("#EMPID_"+index,navTab.getCurrentPanel()).attr('sysPersonId');
				leaveFromDate=$("#FROM_DATE_"+index,navTab.getCurrentPanel()).html() +" "+ $("#FROM_TIME_"+index,navTab.getCurrentPanel()).html();
				leaveToDate=$("#TO_DATE_"+index,navTab.getCurrentPanel()).html() +" "+ $("#TO_TIME_"+index,navTab.getCurrentPanel()).html();
				var applyNo = $("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).val();
				
				$.ajax({
					 cache: false,
					 type: 'post',
					 url: '/hrm/recruitManage/doSql',
					 data:{sql:"select AR_GET_LEAVE_CLASH('"+applyNo+"','"+sysPersonId+"',to_char(to_date('" + leaveFromDate + "','DD-MM-YYYY HH24:MI'),'YYYY-MM-DD HH24:MI'),to_char(to_date('" + leaveToDate + "','DD-MM-YYYY HH24:MI'),'YYYY-MM-DD HH24:MI')) FLAG from dual"},
					 dataType:"json",
					 success: function(data) {
						var flag = data.result[0].FLAG;
						if(flag == -1){
							alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.BAOHANKAOQINGUANBIDESHIJIAN.b' />");//包含考勤关闭的时间
							return false;
						}else if(flag == -2){
							alertMsg.error("<spring:message code='ar.viewArOvertimeManaget_fast.Include_apply_closed.b' />");//包含申请关闭的日期
							return false;
						}
					 },
					 error:DWZ.ajaxError
				}); 
			}
		}
		if(!checked){
			alertMsg.error('<spring:message code="alert.message.ess.affirmApply.chooseApplyRecordFirstForBatch"/>'); 
			return false;
		}
	    $form.attr("action","/ess/infoApplyAttendance/delAttendanceApplyInfoForBatch");
	    alertMsg.confirm ("<spring:message code='ar.viewApplyAttenanceManagentInfoList.QUEDINGPILIANGQUXIAOMA.b' />",{//确定要批量取消吗?
	        okCall:function(){
		    	$.ajax({
					type: form.method || 'POST',
					url:$form.attr("action"),
					data:$form.serializeArray(),
					dataType:"json",
					cache: false,
					success: function(data){ //请求成功后处理函数。
						if(data.statusCode=="200"){
							navTabSearch($("#viewApplyAttBatchByAnyApproverList"));
							alertMsg.correct(data.message);
						}else{
							if(data.result=="2"){
								alertMsg.info(data.message);
							}else{
								alertMsg.error(data.message);
							}
						}   
			   	 	}  ,
					error: DWZ.ajaxError
				});
	        }});
		return false;
}
function fillItem(){
	var leaveReason = $("#LEAVE_REASON",navTab.getCurrentPanel()).val();
	var leaveTypeCode = $("#LEAVE_TYPE_CODE",navTab.getCurrentPanel()).val();
	var fromDate = $("#FROM_DATE",navTab.getCurrentPanel()).val();
	var toDate =$("#TO_DATE",navTab.getCurrentPanel()).val();
	var fromTime = $("#FROM_TIME",navTab.getCurrentPanel()).val();
	var toTime = $("#TO_TIME",navTab.getCurrentPanel()).val();
	var ids= document.getElementsByName("BATCH_LEAVE");
	var checked=false;
	var leave_type_code_name = "";
	$.ajax({
		 cache: false,
		 type: 'post',
		 async:false,
		 url: '/hrm/recruitManage/doSql',
		 data:{sql:"select get_code_name('"+ leaveTypeCode +"','${LoginUser.language}') LEAVE_TYPE_CODE_NAME from dual" },
		 dataType:"json",
		 success: function(data) {
			length = data.result[0].LEAVE_LENGTH;
			leave_type_code_name = data.result[0].LEAVE_TYPE_CODE_NAME;
			for(var i=0;i<ids.length;i++){
				if(ids[i].checked){
					checked=true;
					var index = ids[i].id.substring(12);
					$("#LEAVE_TYPE_CODE_NAME_"+index).html(leave_type_code_name);
					$("#LEAVE_TYPE_CODE_"+index).val(leaveTypeCode);
					if(leaveReason!=""){
						$("#LEAVE_REASON_"+index).html(leaveReason);
					}
					if(fromDate!=""&&toDate!=""){
						$("#FROM_DATE_"+index,navTab.getCurrentPanel()).html(fromDate);
						$("#TO_DATE_"+index,navTab.getCurrentPanel()).html(toDate);
						$("#FROM_TIME_"+index,navTab.getCurrentPanel()).html(fromTime);
						$("#TO_TIME_"+index,navTab.getCurrentPanel()).html(toTime);
						callength(index);
					}
				}
			}
		 },
		 error:DWZ.ajaxError
	});	
	if(!checked){
		alertMsg.error('<spring:message code="ar.viewApplyAttenanceManagentInfoList.QINGXUANZEXIUGAINEIRONG.b" />'); //请选择要修改的内容
		return false;
	}
}
$('.orderList tbody tr td:[sysLog="text"]',navTab.getCurrentPanel()).editable({type:'text',
	onblur:function(val,settings){
		var index = $(this).attr("sysIndex");
		$("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).attr("checked",true); 
		$(this).html(val);
		$("#modifyFlag_" + index,navTab.getCurrentPanel()).html("modify");
		this.editing = false;
	}
});
$('.orderList tbody tr td:[sysLog="date"]',navTab.getCurrentPanel()).editable({type:'date1',
	onblur:function(val,settings){
		var index = $(this).attr("sysIndex");
		$("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).attr("checked",true); 
		$("#modifyFlag_" + index,navTab.getCurrentPanel()).html("modify");
		this.editing = false;
	}
});
$('.orderList tbody tr td:[sysLog="select"]').editable({type:'select',
	onblur:function(val,settings){
		$(this).html(val);
		var index = $(this).attr("sysIndex");
		callength(index);
		 $("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).attr("checked",true); 
		$("#modifyFlag_" + index,navTab.getCurrentPanel()).html("modify");
		this.editing = false;
	}
});
$('.orderList tbody tr td:[sysLog="lookUp"]').editable({type:'lookUp',
	onblur:function(val,settings){
		var index = $(this).attr("sysIndex");
		$(this).html(val);
		submitKeyClick_applyAttenance(val,index);
		 $("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).attr("checked",true); 
		$("#modifyFlag_" + index,navTab.getCurrentPanel()).html("modify");
		this.editing = false;
	}
});
function callength(index, isInit){
	var personId = $("#EMPID_" + index,navTab.getCurrentPanel()).attr('sysPersonId');
	var leaveTypeCode=$("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val();
	var leaveFromDate=$("#FROM_DATE_"+index,navTab.getCurrentPanel()).html() +" "+ $("#FROM_TIME_"+index,navTab.getCurrentPanel()).html();
	var leaveToDate=$("#TO_DATE_"+index,navTab.getCurrentPanel()).html() +" "+ $("#TO_TIME_"+index,navTab.getCurrentPanel()).html();
	if(leaveFromDate.substring(0,1)=="<"){
		alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.QINGQUEDINGKAISHIRIQI.b' />");//请确定开始日期
		return false;
	}
	if(leaveToDate.substring(0,1)=="<"){
		alertMsg.error("<spring:message code='ar.viewApplyAttenanceManagentInfoList.QINGQUEDINGJIESHURIQI.b' />");//请确定结束日期
		return false;
	}
	if(leaveTypeCode == '14015956'){
		alertMsg.info('<spring:message code="alert.message.ess.changQiBingJia" />');//休假最小指是1天
}
	//Nghỉ bổ sung đặc biệt: chỉ nhân viên trong danh sách AR_ATTENDANCE_EMP_SPECIAL mới được chọn
	if(!isInit && '29' == leaveTypeCode && personId != null && personId != ''){
		checkSpecialLeave_ess3469(index);
	}
	if('27' == leaveTypeCode || '16415' == leaveTypeCode || '28' == leaveTypeCode || '482' == leaveTypeCode || '141474' == leaveTypeCode){
		$.ajax({
			 cache: false,
			 type: 'post',
			 async:false,
			 url: "/ess/infoApplyAttendance/getLeaveDateSST",
			 data: [{ name: 'apply_type', value: leaveTypeCode },
			        { name: 'PERSON_ID', value: personId }],
			 dataType:"json",
			 success: function(data) {
				if(data.statusCode == 300){
					alertMsg.error(data.message);
					//$("select[name='LEAVE_TYPE_CODE_']").val('');
					$("#LEAVE_TYPE_CODE_" + index,navTab.getCurrentPanel()).val('');
					$("#LEAVE_TYPE_CODE_NAME_" + index,navTab.getCurrentPanel()).html('');
					//$("#MATERNITY_LEAVE_SPAN",navTab.getCurrentPanel()).css("display","none");
				}
			 }
		});
	}
	
	/* if(leaveTypeCode=='16415'){//哺乳假
		leaveFromDate = $("#FROM_DATE_"+index,navTab.getCurrentPanel()).html() + " 00:00:00";
		leaveToDate = $("#TO_DATE_"+index,navTab.getCurrentPanel()).html() +" 23:00:00";
		$.ajax({
			 cache: false,
			 type: 'post',
			 async:false,
			 url: '/hrm/recruitManage/doSql',
			 data:{sql:"select AR_GET_DAY_HOURS('"+ personId +"',to_char(to_date('" + leaveFromDate + "','DD-MM-YYYY HH24:MI:SS'),'YYYY-MM-DD HH24:MI:SS')) DAY_HOURS,GET_AR_LEAVE_LENGTH('" + personId + "','${LoginUser.cpnyId}',to_date('" + leaveFromDate + "','DD-MM-YYYY HH24:MI:SS'),to_date('" + leaveToDate+"','DD-MM-YYYY HH24:MI:SS'),'"+ leaveTypeCode + "') LEAVE_LENGTH from dual"},
			 dataType:"json",
			 success: function(data) {
				 $("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val(data.result[0].LEAVE_LENGTH);
				var lengthText = "";
				var length = Math.floor(data.result[0].LEAVE_LENGTH/data.result[0].DAY_HOURS) ;
				if( length > 0 ){
					lengthText += length + " <spring:message code='ar.viewitemparameter.title.dayofunit' /> ";//天
				}
				if(lengthText == ""){
					$("#APPLY_LENGTH_TEXT_"+index,navTab.getCurrentPanel()).html(" 0 <spring:message code='ar.viewitemparameter.title.xiaoshi' />");//小时
				}else{
					$("#APPLY_LENGTH_TEXT_"+index,navTab.getCurrentPanel()).html(lengthText);
				}
			 }
		});
	}else{ */
		$.ajax({
			 cache: false,
			 type: 'post',
			 async:false,
			 url: '/hrm/recruitManage/doSql',
			 data:{sql:"select AR_GET_DAY_HOURS('" + personId + "',to_char(to_date('" + leaveFromDate + "','DD-MM-YYYY HH24:MI:SS'),'YYYY-MM-DD HH24:MI:SS')) DAY_HOURS,GET_AR_LEAVE_LENGTH('" + personId + "','${LoginUser.cpnyId}',to_date('" + leaveFromDate + "','DD-MM-YYYY HH24:MI:SS'),to_date('" + leaveToDate+"','DD-MM-YYYY HH24:MI:SS'),'"+ leaveTypeCode + "') LEAVE_LENGTH from dual"},
			 dataType:"json",
			 success: function(data) {
				$("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val(data.result[0].LEAVE_LENGTH);
				$("#APPLY_LENGTH_DAY_"+index,navTab.getCurrentPanel()).val(data.result[0].LEAVE_LENGTH/data.result[0].DAY_HOURS);
				var lengthText = "";
				if (leaveTypeCode =='141474') {
					var length = data.result[0].LEAVE_LENGTH ;
					if(length > 0 ){
						lengthText += length + " <spring:message code='ar.viewitemparameter.title.fenzhong' />";//minutes
					}
				} else {
					var dayHours = data.result[0].DAY_HOURS;
					var length = Math.floor(data.result[0].LEAVE_LENGTH/dayHours) ;
					if( length > 0 ){
						lengthText += length + " <spring:message code='ar.viewitemparameter.title.dayofunit' /> ";//天
					}
					var length2 = data.result[0].LEAVE_LENGTH % dayHours ;
					if (leaveTypeCode=='90000803') {
						length2 = 0;
					}
					//var length2 = data.result[0].LEAVE_LENGTH % data.result[0].DAY_HOUR ;
					//Để tránh lỗi xấp xỉ, bạn có thể sử dụng một khoảng giá trị rất nhỏ (epsilon) để kiểm tra.
					var epsilon = 1e-10;
					if(Math.abs(length2) > epsilon){
						lengthText += length2.toFixed(1) + " <spring:message code='ar.viewitemparameter.title.xiaoshi' />";//小时
					}
				}
				if(lengthText == ""){
					$("#APPLY_LENGTH_TEXT_"+index,navTab.getCurrentPanel()).html(" 0 <spring:message code='ar.viewitemparameter.title.xiaoshi' />");//小时
				}else{
					$("#APPLY_LENGTH_TEXT_"+index,navTab.getCurrentPanel()).html(lengthText);
				}
			 },
			 error:DWZ.ajaxError
		});
	//}
	getAffirmor_ess3469(index);
	getAttendanceInformation(index);
}
//Kiểm tra quyền dùng phép Nghỉ bổ sung đặc biệt (code 29) của nhân viên dòng index; không hợp lệ -> báo lỗi + bỏ loại phép
function checkSpecialLeave_ess3469(index){
	var allowed = true;
	if($("#LEAVE_TYPE_CODE_" + index,navTab.getCurrentPanel()).val() != '29'){
		return allowed;
	}
	var leaveFromDate = $("#FROM_DATE_" + index,navTab.getCurrentPanel()).html();
	$.ajax({
		 cache: false,
		 type: 'post',
		 async:false,
		 url: "/ess/infoApplyAttendance/getLeaveDateSST",
		 data: [{ name: 'apply_type', value: '29' },
		        { name: 'PERSON_ID', value: $("#EMPID_" + index,navTab.getCurrentPanel()).attr('sysPersonId') },
		        { name: 'LEAVE_DATE', value: leaveFromDate.substring(0,1) == "<" ? '' : $.trim(leaveFromDate) }],
		 dataType:"json",
		 success: function(data) {
			if(data.statusCode == 300){
				allowed = false;
				alertMsg.error(data.message);
				$("#LEAVE_TYPE_CODE_" + index,navTab.getCurrentPanel()).val('');
				$("#LEAVE_TYPE_CODE_NAME_" + index,navTab.getCurrentPanel()).html('');
			}
		 },
		 error: DWZ.ajaxError
	});
	return allowed;
}
function submitKeyClick_applyAttenance(obj,index){
	var empid=obj;
	var personIdStr="applyAttendanceApprover";
	if(empid != ''){
	   	$.ajax({
			type: 'POST',
			url: encodeURI('/sys/affirm/getPersonCntByEmpid?EMPID='+empid ),
			dataType:"json",
			cache: false,
			success: function(jsonObject){
				 if(jsonObject.perCnt != 1 ){
					document.getElementById("onckSche").href=encodeURI(encodeURI("/ar/attendanceMintenance/viewAddAffirmEvsList?isEmployeement=0&limit=ar&pageNum=1"
							+'&seach_KEY='+empid+'&personidStr='+personIdStr + '&index=' + index));
					document.getElementById("onckSche").click();
				}
				if(jsonObject.perCnt==1){
					$("#EMPID_" + index,navTab.getCurrentPanel()).html(jsonObject.empId);
					$("#EMPID_" + index,navTab.getCurrentPanel()).attr('sysPersonId',jsonObject.personId);
					$("#DEPT_NAME_" +  index,navTab.getCurrentPanel()).html(jsonObject.deptName);
					$("#LOCAL_NAME_" + index,navTab.getCurrentPanel()).html(jsonObject.empName);
					$("#DUTY_NO_" + index,navTab.getCurrentPanel()).val(jsonObject.dutyNo);
					$("#SHIFT_NAME_" + index,navTab.getCurrentPanel()).html(jsonObject.shiftName);
					$("#SHIFT_NO_NAME_" + index,navTab.getCurrentPanel()).html(jsonObject.shiftNoName);
					$("#END_PROBATION_DATE_" + index,navTab.getCurrentPanel()).val(jsonObject.END_PROBATION_DATE);
					checkSpecialLeave_ess3469(index);//đổi nhân viên -> kiểm tra lại phép Nghỉ bổ sung đặc biệt
					getAffirmor_ess3469(index);
				} ;
				getAttendanceInformation(index);
			},
			error: DWZ.ajaxError
		});
	}else{
		$("#EMPID_" + index,navTab.getCurrentPanel()).html("");
		$("#DEPT_NAME_" +  index,navTab.getCurrentPanel()).html("");
		$("#LOCAL_NAME_" + index,navTab.getCurrentPanel()).html("");
	}
}
/**
 * 禁用textArea以及Input框的enter键的自动提交
 */
document.onkeydown = function(event) {  
	  var target, code, tag;  
	  if (!event) {  
	       event = window.event; //针对ie浏览器  
	       target = event.srcElement;  
	       code = event.keyCode;  
	       if (code == 13) {  
	           tag = target.tagName;  
	           if (tag == "TEXTAREA") {
		           return true;
		       }else{ 
			       return false;
			   }  
	       }  
	  }else {  
	       target = event.target; //针对遵循w3c标准的浏览器，如Firefox  
	       code = event.keyCode;  
	       if (code == 13) {  
	           tag = target.tagName;  
	           if (tag == "INPUT"){ 
	        	   $("#seach_KEY",navTab.getCurrentPanel())[0].focus();
		           return false; 
		       }else {
			        return true;
			   }   
	      }  
	 }  
};
function getAttendanceInformation(index){
	var PERSON_ID = $("#EMPID_"+index,navTab.getCurrentPanel()).attr('sysPersonId');
	var applyBatchdate = $("#FROM_DATE_"+index,navTab.getCurrentPanel()).html();

	var year = applyBatchdate.substring(6,10);
	var month = applyBatchdate.substring(3,5);
	var day = applyBatchdate.substring(0,2);
	applyBatchdate = year + '-' + month + '-' + day;
	
	if(PERSON_ID != ''){
	      $.ajax({
				cache: false,
			    type: 'post',
				async:false,
		        url: "/ess/infoApplyAttendance/getAttendanceInformation",
				data: [{ name: 'PERSON_ID', value: PERSON_ID },
				       { name: 'applyBatchdate',value: applyBatchdate }
				],
				dataType:"json",
				success: function(data) {
					var shengYu = parseFloat(data.SHENGYU_VAC_CNT);
		    	    $("#TOT_VAC_CNT_"+index).html(data.TOT_VAC_CNT);
					$("#SHENGYU_VAC_CNT_"+index).html(shengYu);
					/*$("#TOT_SHENGYU_CNT_"+index,navTab.getCurrentPanel()).html(data.THREE_TOTAL_TX-data.THREE_USE_TX);*/
				},
				error: DWZ.ajaxError
	      });
	 }
}
function getAffirmor_ess3469(index){
	var applyNo = $("#BATCH_LEAVE_"+index,navTab.getCurrentPanel()).val();
	var applyTypeCode = $("#LEAVE_TYPE_CODE_"+index,navTab.getCurrentPanel()).val(); 
	var applyLength = $("#APPLY_LENGTH_"+index,navTab.getCurrentPanel()).val(); 
	var htm = '';
	var personId = $("#EMPID_"+index,navTab.getCurrentPanel()).attr('sysPersonId');
	var dutyNo = $("#DUTY_NO_"+index,navTab.getCurrentPanel()).val();

	$.ajax({
		type: 'POST',
		url: '/ess/infoApplyAttendance/getAffirmorByApplyNoList',
		data:[{ name: 'APPLY_NO', value: applyNo }],
		dataType:"json",
		cache: false,
		async:false,
		success: function(data){
			if(data.affirmorList.length>0){
				for(var i=0;i<data.affirmorList.length;i++){
						var count = $("#applyLeaveCount"+index,navTab.getCurrentPanel()).val();
						htm +='<tr id="rowIdApplyLeave'+ index +'_'+ count +'"><td class="td_type" style="text-align: center" width="5%" id="rowIndex_'+ index +'_'+ count +'">'+(i+1)+'</td>';
						htm +='<td class="td_type" style="text-align: center" width="20%">';
						//htm +='<input type="hidden" id="approvType'+ index +'_'+ count +'" name="approvType" value="1" />';
						//htm +='<input type="hidden" name="approvTypeIndex" value="' + count + '" />';
						htm +='<input id="dwz.person.AFFIRMOR_IDApplyLeave'+ index +'_'+ count +'" name="AFFIRMOR_ID" value="'+ data.affirmorList[i].AFFIRM_PERSON_ID +'" type="hidden"/>';
						htm +='<input id="dwz.person.InfoEMPINFOApplyLeave'+ index +'_'+ count +'" value="'+data.affirmorList[i].LOCAL_NAME+'/'+data.affirmorList[i].POSITION_NAME+'/'+data.affirmorList[i].DEPTNAME+'"  type="text"  size="40" disabled="disabled"/>';
						htm +='</td>';
						htm +='<td class="td_type" style="text-align: center" width="20%">';
						htm +='<input id="dwz.person.EMPINFOApplyLeave'+ index +'_'+ count +'" name="empid" value="'+data.affirmorList[i].EMPID+'" type="text" title="<spring:message code="evs.affirm.please_input_enter.e"/>" size="10" class="required" lookupGroup="person" onkeydown="submitKeyClick_applyLeave(this,' + count + ',event)"/>';
						htm +='</td>';
						htm +='<td class="td_type" style="text-align: center" width="5%">';
						htm +='<select id="approvType'+ index +'_'+ count + '" name="approvType'+ index +'_'+ count + '">';
						htm +='<option value="1" ><!--审批 --><spring:message code="hr.contract.title.shenpi"/></option>';
						htm +='<option value="3" ><!--通知 --><spring:message code="ess.infoApply.gonggao"/></option> ';
						htm +='</td>';
						htm +='<td class="td_type" style="text-align: center" width="15%">';
						htm +='<img src="/resources/images/+.gif" title="<spring:message code="button.add"/>"';	
						htm +='border="0" align="absmiddle" style="cursor:hand" onclick="addRowByIDApplyLeave(' + index + ',' + count + ')"/>&nbsp;&nbsp;&nbsp;';
						htm +='<img src="/resources/images/-.gif" title="<spring:message code="button.delete"/>"';	
						htm +='border="0" align="absmiddle" style="cursor:hand" onclick="javaScript:document.all.addApplyLeaveAffirm_list_'+index+'.deleteRow(event.srcElement.parentElement.parentElement.rowIndex);changeApplyLeaveLevel('+index+');"/></td></tr>'; 

						$("#applyLeaveCount"+index,navTab.getCurrentPanel()).val(++count);
				}
				$("#addApplyLeaveAffirm_list_"+index,navTab.getCurrentPanel()).html(htm);
			}else{

				$.ajax({
					type: 'POST',
					url: '/ess/infoApplyAttendance/viewAffirmorByPersonIdListForCode',
					data:[{ name: 'applyTypeCode', value: applyTypeCode },/* 审批线相同，无所谓 */
					      { name: 'applyLength', value: applyLength },
					      { name: 'applyTypeNo', value: '21' },
					      { name: 'personId', value: personId }],
					dataType:"json",
					cache: false,
					async:false,
					success: function(data){
						if(data.affirmorList.length>0){
							for(var i=0;i<data.affirmorList.length;i++){
									var count = $("#applyLeaveCount"+index,navTab.getCurrentPanel()).val();
									htm +='<tr id="rowIdApplyLeave'+ index +'_'+ count +'"><td class="td_type" style="text-align: center" width="5%" id="rowIndex_'+ index +'_'+ count +'">'+(i+1)+'</td>';
									htm +='<td class="td_type" style="text-align: center" width="20%">';
									//htm +='<input type="hidden" id="approvType'+ index +'_'+ count +'" name="approvType" value="1" />';
									//htm +='<input type="hidden" name="approvTypeIndex" value="' + count + '" />';
									htm +='<input id="dwz.person.AFFIRMOR_IDApplyLeave'+ index +'_'+ count +'" name="AFFIRMOR_ID" value="'+ data.affirmorList[i].AFFIRMOR_ID +'" type="hidden"/>';
									htm +='<input id="dwz.person.InfoEMPINFOApplyLeave'+ index +'_'+ count +'" value="'+data.affirmorList[i].LOCAL_NAME+'/'+data.affirmorList[i].POSITION_NAME+'/'+data.affirmorList[i].DEPTNAME+'"  type="text"  size="40" disabled="disabled"/>';
									htm +='</td>';
									htm +='<td class="td_type" style="text-align: center" width="20%">';
									htm +='<input id="dwz.person.EMPINFOApplyLeave'+ index +'_'+ count +'" name="empid" value="'+data.affirmorList[i].EMPID+'" type="text" title="<spring:message code="evs.affirm.please_input_enter.e"/>" size="10" class="required" lookupGroup="person" onkeydown="submitKeyClick_applyLeave(this,' + count + ',event)"/>';
									htm +='</td>';
									htm +='<td class="td_type" style="text-align: center" width="5%">';
									htm +='<select id="approvType'+ index +'_'+ count + '" name="approvType'+ index +'_'+ count + '">';
									htm +='<option value="1" ><!--审批 --><spring:message code="hr.contract.title.shenpi"/></option>';
									htm +='<option value="3" ><!--通知 --><spring:message code="ess.infoApply.gonggao"/></option> ';
									htm +='</td>';
									htm +='<td class="td_type" style="text-align: center" width="15%">';
									htm +='<img src="/resources/images/+.gif" title="<spring:message code="button.add"/>"';	
									htm +='border="0" align="absmiddle" style="cursor:hand" onclick="addRowByIDApplyLeave(' + index + ',' + count + ')"/>&nbsp;&nbsp;&nbsp;';
									htm +='<img src="/resources/images/-.gif" title="<spring:message code="button.delete"/>"';	
									htm +='border="0" align="absmiddle" style="cursor:hand" onclick="javaScript:document.all.addApplyLeaveAffirm_list_'+index+'.deleteRow(event.srcElement.parentElement.parentElement.rowIndex);changeApplyLeaveLevel('+index+');"/></td></tr>'; 

									$("#applyLeaveCount"+index,navTab.getCurrentPanel()).val(++count);
							}
							$("#addApplyLeaveAffirm_list_"+index,navTab.getCurrentPanel()).html(htm);
						}else{

							var count = $("#applyLeaveCount"+index).val();
							htm +='<img src="/resources/images/+.gif" title="<spring:message code="button.add"/>"';	
							htm +='border="0" align="absmiddle" style="cursor:hand" onclick="addRowByIDApplyLeave(' + index + ',' + count + ')"/>&nbsp;&nbsp;&nbsp;';
							
							$("#addApplyLeaveAffirm_list_"+index,navTab.getCurrentPanel()).html(htm);
						}
					},
					error: DWZ.ajaxError
				});
			}
		},
		error: DWZ.ajaxError
	});
}

function addRowByIDApplyLeave(index,currentRowID){
	var count = $("#applyLeaveCount"+index,navTab.getCurrentPanel()).val();
	var htm ='<tr id="rowIdApplyLeave'+ index +'_'+ count +'"><td class="td_type" style="text-align: center" width="5%" id="rowIndex_'+ index +'_'+ count +'"></td>';
	htm +='<td class="td_type" style="text-align: center" width="20%">';
	//htm +='<input type="hidden" id="approvType'+ index +'_'+ count +'" name="approvType" value="1" />';
	//htm +='<input type="hidden" name="approvTypeIndex" value="' + count + '" />';
	htm +='<input id="dwz.person.AFFIRMOR_IDApplyLeave'+ index +'_'+ count +'" name="AFFIRMOR_ID" value="" type="hidden"/>';
	htm +='<input id="dwz.person.InfoEMPINFOApplyLeave'+ index +'_'+ count +'"  type="text"  size="40" disabled="disabled"/>';
	htm +='</td>';
	htm +='<td class="td_type" style="text-align: center" width="20%">';
	htm +='<input id="dwz.person.EMPINFOApplyLeave'+ index +'_'+ count +'" name="empid" type="text" alt="<spring:message code="evs.affirm.please_input_enter.e"/>" title="<spring:message code="evs.affirm.please_input_enter.e"/>" size="10" class="required" lookupGroup="person" onkeydown="submitKeyClick_applyLeave(this,' + count + ',event)"/>';	htm +='</td>';
	htm +='<td class="td_type" style="text-align: center" width="5%">';
	htm +='<select id="approvType'+ index +'_'+ count + '" name="approvType'+ index +'_'+ count + '">';
	htm +='<option value="1" ><!--审批 --><spring:message code="hr.contract.title.shenpi"/></option>';
	htm +='<option value="3" ><!--通知 --><spring:message code="ess.infoApply.gonggao"/></option> ';
	htm +='</td>';
	htm +='<td class="td_type" style="text-align: center" width="15%">';
	htm +='<img src="/resources/images/+.gif" title="<spring:message code="button.add"/>"';	
	htm +='border="0" align="absmiddle" style="cursor:hand" onclick="addRowByIDApplyLeave(' + index + ',' + count + ')"/>&nbsp;&nbsp;&nbsp;';
	htm +='<img src="/resources/images/-.gif" title="<spring:message code="button.delete"/>"';	
	htm +='border="0" align="absmiddle" style="cursor:hand" onclick="javaScript:document.all.addApplyLeaveAffirm_list_'+index+'.deleteRow(event.srcElement.parentElement.parentElement.rowIndex);changeApplyLeaveLevel('+index+');"/></td></tr>'; 

	var tb2 = document.getElementById("addApplyLeaveAffirm_list_"+index);
	var rowCount = tb2.rows.length;
	
   	//当前行之后插入一行
   	if(rowCount == 0){
   		$("#addApplyLeaveAffirm_list_"+index,navTab.getCurrentPanel()).html(htm);
   	}else{
   		$("#rowIdApplyLeave"+ index + "_" + currentRowID).after(htm);
   	}
   	
  	//$("[id='dwz.person.EMPINFOApplyLeave" + index + '_' + count + "']").inputAlert();
   	changeApplyLeaveLevel(index);
  	$("#applyLeaveCount"+index,navTab.getCurrentPanel()).val(++count) ;
}

/*修改裁决者等级*/
function changeApplyLeaveLevel(index){
	var tb2 = document.getElementById("addApplyLeaveAffirm_list_"+index);
	var rowCount = tb2.rows.length;
	for(var m=0;m<rowCount;m++){
		tb2.rows[m].cells[0].innerHTML = m+1;
	}
	if(rowCount == 0){
		var count = $("#applyLeaveCount"+index,navTab.getCurrentPanel()).val();
		var htm ='<img src="/resources/images/+.gif" title="<spring:message code="button.add"/>"';	
		htm +='border="0" align="absmiddle" style="cursor:hand" onclick="addRowByIDApplyLeave(' + index + ',' + count + ')"/>&nbsp;&nbsp;&nbsp;';
		$("#addApplyLeaveAffirm_list_"+index,navTab.getCurrentPanel()).html(htm);
	}
}

var keyCodeInit=0;
function submitKeyClick_applyLeave(obj,index,event){
	var localName = '';
	var idcardNo = '';
	var navTabId = '';
 	var e= event ? event : window.event; 
 	var keyCode = e.which ? e.which : e.keyCode;
   	if(keyCode==13){
   		keyCodeInit=keyCode;
		var empid=obj.value;		
		var empIdStr=obj.id.substring(11);
		var personIdStr="AFFIRMOR_IDApplyLeave"+empIdStr.substring(17);
		var personInfoStr = "InfoEMPINFOApplyLeave"+empIdStr.substring(17);
		if(empid == ''){
			obj.value=" ";
			document.getElementById("onckLeave").href=encodeURI(encodeURI("/ar/attendanceMintenance/viewAddAffirmList?isEmployeement=1&firstFlag=1&limit=super&pageNum=1"
					+'&seach_KEY='+empid
					+'&empidStr='+empIdStr
					+'&personidStr='+personIdStr
					+'&personInfoStr='+personInfoStr					
					));
			document.getElementById("onckLeave").click();
		}else{
	   		$.ajax({
				type: 'POST',
				url: encodeURI('/sys/affirm/getPersonCntByEmpid?EMPID='+empid ),
				dataType:"json",
				cache: false,
				success: function(jsonObject){
							if(jsonObject.perCnt != 1 ){
								document.getElementById("onckLeave").href=encodeURI(encodeURI("/ar/attendanceMintenance/viewAddAffirmList?isEmployeement=1&limit=super&pageNum=1"
										+'&seach_KEY='+empid
										+'&empidStr='+empIdStr
										+'&personidStr='+personIdStr
										+'&personInfoStr='+personInfoStr				
										));
								document.getElementById("onckLeave").click();
							}
							if(jsonObject.perCnt==1){
								$("[id='dwz.person.InfoEMPINFOApplyLeave" + empIdStr.substring(17) + "']").val(jsonObject.empName+"/"+jsonObject.POSITION_NAME+"/"+jsonObject.deptName);
							  	$("[id='dwz.person.EMPINFOApplyLeave" + empIdStr.substring(17) + "']").val(jsonObject.empId);
							  	$("[id='dwz.person.AFFIRMOR_IDApplyLeave" + empIdStr.substring(17) + "']").val( jsonObject.personId);
							}
						},
				error: DWZ.ajaxError
			});
		}
    }
 }

function excelimport_ess3469(){
	$("#importExcelDialog_ess3469").attr('href','/pa/excelImport/importExcelData?importFunName=/importApplyAttenance');
	$("#importExcelDialog_ess3469").click();
}
function changeURL_ess3469(applyNo){
	var href = "/ess/infoApply/viewApprovaledLeaveInfo?seach_APPLY_NO=" + applyNo;
	$.pdialog.open(href,"ess3469", "<spring:message code='ar.viewApplyAttenanceManagentInfoList.MINGXICHAKAN.b' />", {width:1000,height:600,mask:true});//明细查看
}
</script>
<a id="importExcelDialog_ess3469"  href="#" target="dialog" mask="true"></a>
<a id="importExcel_ess3469" href="#" target="navTab" mask="true"><span style="display:none;"><!-- 导入结果 --><spring:message code="ess.title.DAORUJIEGUO" /></span></a>
<div id="viewApplyAttenBatch"  class="pageHeader" >
	<form onsubmit="return navTabSearch(this);" action="/ess/infoApplyAttendance/viewApplyAttBatchByAnyApproverList?firstFlag=N&deleteYN=Y" method="post"
		id="viewApplyAttBatchByAnyApproverList" name="viewApplyAttBatchByAnyApproverList">
		<div class="searchBar">
			<table class="searchContent">
				<tr>
					<td><!-- 社号/姓名 --><spring:message code="hrm.empinfo.nameAndEmpid" /></td>
					<td>
						<div style="float:left"><input type="text" name="seach_KEY" id="seach_KEY" value="${KEY}"/></div>
					</td>
					<td><spring:message code="hr.viewPersonalInfo.title.DEPTNAME" /></td>
					<td>
						<ait:deptList name="seach_DEPTNO" cpnyId="${defaultCpny}" limit="manager" id="viewApplyLeaveInfoBatchList_seachDept" selected="${DEPTNO}"/>
						<ait:deptTreeIcon name="seach_DEPTNO" cpnyId="${defaultCpny}" limit="manager" id="viewApplyLeaveInfoBatchList_seachDept" selected="${DEPTNO}"/>
					</td>
					<td> <!-- 期间 --><spring:message code="ess.infoApply.Period" /></td>
					<td>
						<input type="text" id="seach_START_DATE" name="seach_START_DATE" class="Wdate" onClick="WdatePicker({dateFmt:'dd.MM.yyyy',lang:'en'})" value="${START_DATE}"/>~
						<input type="text" id="seach_END_DATE" name="seach_END_DATE" class="Wdate" onClick="WdatePicker({dateFmt:'dd.MM.yyyy',lang:'en'})" value="${END_DATE}"/>
					</td>
				</tr>
				<tr>
				    <td><!--班组类型--><spring:message code="ar.viewArBaseEmpInfoList.BANZULEIXING.b" /></td>
					<td>
						<ait:SelectSyCodeByCpnyID name="seach_SHIFT_NO" parentNo="400223" cnpyID="${LoginUser.cpnyId}" limit="all" selected="${SHIFT_NO }" />
					</td>
				    <td><!-- 考勤类型 --><spring:message code="ess.infoApply.attendance_type" /></td>
					<td>
						<ait:SelectSyCodeByCpnyID name="seach_LEAVE_TYPE_CODE" parentNo="21" selected="${LEAVE_TYPE_CODE }" limit="all"/>
					</td>
				</tr>
				<tr>
				    <td><!-- 审批状态 --><spring:message code="ess.infoApply.approval_status" /></td>
					<td>
						<ait:SelectSyCodeByCpnyID name="seach_AFFIRM_FLAG" parentNo="14014304" selected="${AFFIRM_FLAG}" limit="ALL"/>
					</td>
					<td><!-- 人事确认状态 --><spring:message code="ess.title.RENSHIQUERENZHUANGTAI" /></td>
					<td>
					<select name="seach_CONFIRM_FLAG">
						<option value=""<c:if test="${CONFIRM_FLAG == null}">selected</c:if>><!-- 全部 --><spring:message code="org.title.ALL" /></option>
						<option value="0"<c:if test="${CONFIRM_FLAG == '0'}">selected</c:if>><!-- 未确认--><spring:message code="ess.title.WEIQUEREN" /></option>
						<option value="1"<c:if test="${CONFIRM_FLAG == '1'}">selected</c:if>><!-- 通过--><spring:message code="ess.infoApply.adopt" /></option>
						<option value="2"<c:if test="${CONFIRM_FLAG == '2'}">selected</c:if>><!-- 否决--><spring:message code="ess.infoApply.veto" /></option> 
					</select>
					</td>
				</tr>
			</table>
		</div>
	</form>
</div>
<div id="viewApplyAttenBatch" class="pageHeader" >
    <div class="searchBar">
			<table class="searchContent">
			    <tr>
			       <td><!-- 考勤状态--><spring:message code="ess.infoApply.attendance_type" /></td>
				   <td>
				   <ait:SelectSyCodeByCpnyID name="LEAVE_TYPE_CODE" id="LEAVE_TYPE_CODE" parentNo="21" selected="" limit="all"/>
				  		
				   </td>
				   <td><!--开始日期--><spring:message code="org.title.STARTDATE" /> </td>
				   <td>
				       <input type="text" name="FROM_DATE" id="FROM_DATE"  class="Wdate" onClick="WdatePicker({dateFmt:'dd-MM-yyyy',lang:'en'})" value=""/>
				   </td>
				   <td><!--开始时间--><spring:message code="ess.infoApply.title.startTime" /></td>
				   <td>
						<ait:time name="FROM_TIME"  spacing="30"   selected=""/>
					</td>
			    </tr>
				<tr>
					<td><!--原因--><spring:message code="hrm.empinfo.reason" /></td>
					<td>
						<input type="text" id="LEAVE_REASON" name="LEAVE_REASON"  value=""/>
					</td >
					<td><!--结束日期--><spring:message code="hrm.recruitManage.END_DATE1" /> </td>
				   <td>
				       <input type="text" name="TO_DATE" id="TO_DATE"  class="Wdate" onClick="WdatePicker({dateFmt:'dd-MM-yyyy',lang:'en'})" value=""/>
				       
				   </td>
					<td><!--结束时间--><spring:message code="ess.infoApply.end_time" /> </td>
					<td>
						<ait:time name="TO_TIME"  spacing="30"  selected=""/>
					</td>
				</tr>
			</table>
			<div class="subBar">
				<ul class="toolBar">
	             <li>
	            	 <a class="buttonActive" onclick="fillItem();"><span><!--全部反应--><spring:message code="ess.message.all_reaction" /></span></a>
	             </li>
				</ul>
			</div>
	</div>
</div>
<div class="pageContent" >
<div class="formBar">
	<ul class="toolBar">
	    <li><a class="buttonActive" id="viewApplyAttBatchByAnyApproverList_Serch" href="#"><span><!--查询--><spring:message code="org.title.SELECT" /></span></a></li>
	    <li><a class="buttonActive" onclick="addApplyAttenanceBatchInfo()"><span><!--添加--><spring:message code="ess.empInfo.insert" /></span></a></li>
		<li><a class="buttonActive" onclick="delLeaveApplyCallbackBatch(0,'delLeaveApplyAffirmFormBatch',DWZ.ajaxDone)"><span><!--删除--><spring:message code="ess.empInfo.Delete" /></span></a></li>
		<li><a class="buttonActive" onclick="saveApplyAttenanceBatchInfo()"><span><!--保存--><spring:message code="ar.viewempcalender.title.save" /></span></a></li>
		<li><a class="buttonActive" href="/pa/excelExport/downloadExcelAttendanceApply?file=AttendanceApply_add" ><span><!--模板下载--><spring:message code="ess.message.template_download" /></span></a></li>
		<li><a class="buttonActive" onclick="excelimport_ess3469()"><span><!--Excel导入--><spring:message code="ess.infoApply.EXCEL_IN" /></span></a></li>
		<c:if test="${LoginUser.language ne 'ko'}">
			<li><a class="buttonActive" onclick="downloadExcel('viewApplyAttBatchByAnyApproverList','/disc/autoExcel/exportLOtImportExcel?SQL_SEQMEAN=122','/ess/infoApplyAttendance/viewApplyAttBatchByAnyApproverList?firstFlag=N&deleteYN=Y')"><span><!--导出到Excel--><spring:message code="hrm.empinfo.EXPORT" /></span></a></li>
	    </c:if>
	    <c:if test="${LoginUser.language eq 'ko'}">
			<li><a class="buttonActive" onclick="downloadExcel('viewApplyAttBatchByAnyApproverList','/disc/autoExcel/exportLOtImportExcel?SQL_SEQMEAN=323','/ess/infoApplyAttendance/viewApplyAttBatchByAnyApproverList?firstFlag=N&deleteYN=Y')"><span><!--导出到Excel--><spring:message code="hrm.empinfo.EXPORT" /></span></a></li>
	    </c:if>
	</ul>
</div >
	<form name="delLeaveApplyAffirmForm" id="delLeaveApplyAffirmFormBatch" method="post" action="/ess/infoApplyAttendance/delAttendanceApplyInBatchForBatch" 
	  onsubmit="return delLeaveApplyCallbackBatch(this, navTabAjaxDone);">     
	  <input type="hidden" id="nullLeaveAffirmListCnt" value="${nullLeaveAffirmListCnt }">
	  <%-- <div class="user_table" style="font:bold 12px/20px arial,sans-serif;">Total:${nullLeaveAffirmListCnt}</div> --%>
		<table class="orderList" width="3200px" id="LeaveApplyAffirmTable">                                           
			<thead>
				<tr>
				    <th width="5px;" ><!--NO-->
						NO
					</th>
					<th width="5px;" >
				    	<input type="checkbox" class="checkboxCtrl" group="BATCH_LEAVE" />
				    </th>
				    <th  width="140px;" ><!--申请人-->
						<!--姓名--><spring:message code="ess.infoApply.NAME" />
					</th>
				    <th width="100px;"  class="titleColor"><!--社号-->
						<!--社号--><spring:message code="ess.infoApply.EMPID" />
					</th>
					<th width="220px;" ><!--部门-->
						<!--部门--><spring:message code="ess.infoApply.DEPT" />
					</th>
					<th width="140px">
						<!-- 班组 --><spring:message code="hr.viewPersonalInfo.title.banzu"/>
					</th>
					<th width="120px;" >
						<!--申请日期--><spring:message code="ess.empInfo.date_application" />
					</th>
					<th style="text-align: center" width="100px;" ><!--年假剩余-->
						<!--年假总数--><spring:message code="ess.infoApply.sum_year_leave_days" />
					</th>
					<th style="text-align: center" width="80px;" ><!--年假剩余-->
						<!--年假剩余--><spring:message code="ess.infoApply.nianjiashengyu" />
					</th>
					<!--<th style="text-align: center"width="50px;" >调休剩余
						调休剩余<spring:message code="ess.title.TIAOXIUSHENGYU" />
					</th>
					-->
					<th style="text-align: center"width="160px;" class="titleColor" ><!--考勤状态-->
						<!--考勤状态--><spring:message code="ess.infoApply.attendState" />
					</th>
					<th style="text-align: center" width="120px;" class="titleColor"><!--班次-->
						<!--开始日期--><spring:message code="org.title.STARTDATE" />
					</th>
					<th style="text-align: center" width="140px;" class="titleColor"><!--开始时间-->
						<!--开始时间--><spring:message code="ess.infoApply.title.startTime" />
					</th>
					<th style="text-align: center" width="120px;" class="titleColor"><!--结束日期-->
						<!--结束日期--><spring:message code="hr.viewTranslate.title.PUBLIC_END_DATE" />
					</th>
					<th style="text-align: center" width="140px;" class="titleColor"><!--结束时间-->
						<!--结束时间--><spring:message code="ess.infoApply.end_time" />
					</th>
					<th style="text-align: center" width="100px;" ><!--时长-->
						<!--时长--><spring:message code="ess.infoApply.duration" />
					</th>
					<th style="text-align: center" width="250px"  class="titleColor"><!--原因-->
						<!--原因--><spring:message code="ess.infoApply.Reason" />
					</th>
					<th style="text-align: center" width="250px"  class="titleColor"><!--原因-->
						<!--原因--><spring:message code="ar.arForDeptCountInfoList.GUOWAICHUCHAI.b" />
					</th>
					<th style="text-align: center" width="250px"  class="titleColor"><!--原因-->
						<!--原因--><spring:message code="hr.viewCondSql.title.YINHANGSUOZAIDI" />
					</th>
						<th style="text-align: center" width="500px;" >
							<!--审批者--><spring:message code="hrm.contractInfo.APPROVAL_PERSON" />
						</th>
					<th style="text-align: center" width="160px;">
						<!--审批状态--><spring:message code="ess.infoApply.approval_status" />
					</th>
					<th style="text-align: center" width="150px">
						<!--附件--><spring:message code="ess.empInfo.enclosure" />
					</th>
					<th style="text-align: center" width="160px;">
						<!--创建者--><spring:message code="hrm.contract.creator" />
					</th>
				</tr>
			</thead>
			<tbody id="tbody">
				<c:forEach items="${nullLeaveAffirmList}" var="leaveApply" varStatus="i"> 
					<tr target="sid" rel="${admin.personId}" >
					    <td style="text-align: center">${i.count}</td>
					    <td style="text-align: center">
					    	<c:if test="${leaveApply.AFFIRM_FLAG ne '14014309' and leaveApply.AFFIRM_FLAG ne '14014310'}">
					        	<input type="checkbox" id="BATCH_LEAVE_${i.index}" name="BATCH_LEAVE" value="${leaveApply.APPLY_NO}" />
					        </c:if>
					        <c:if test="${leaveApply.AFFIRM_FLAG eq '14014309' or leaveApply.AFFIRM_FLAG eq '14014310'}">
					        	<input type="checkbox" id="BATCH_LEAVE_${i.index}" name="BATCH_LEAVE" value="${leaveApply.APPLY_NO}" disabled/>
					        </c:if>
					        <input type="hidden" id="PERSON_ID_${i.index}" value="${leaveApply.PERSON_ID}"/>
					        <input type="hidden" id="END_PROBATION_DATE_${i.index}" value="${leaveApply.END_PROBATION_DATE}" />
					    </td>
					    <td style="text-align: center; color: blue; cursor: pointer;" id="LOCAL_NAME_${i.index}" sysIndex="${i.index}" <c:if test='${leaveApply.PERSON_ID ne null}'> onclick='javascript:changeURL_ess3469(${leaveApply.APPLY_NO });' </c:if>>${leaveApply.LOCAL_NAME}</td>
					    <td style="text-align: center;" id="EMPID_${i.index}" <c:if test='${leaveApply.PERSON_ID eq null}'>sysLog="lookUp"</c:if> sysIndex="${i.index}" sysPersonId="${leaveApply.PERSON_ID}" >${leaveApply.EMPID}</td>
					    <td style="text-align: center;" id ="DEPT_NAME_${i.index}" sysIndex="${i.index}">${leaveApply.DEPT_NAME}</td>
					    <%-- <td style="text-align: center" id ="SHIFT_NAME_${i.index}" sysIndex="${i.index}">${leaveApply.SHIFT_NAME}</td> --%>
					    <td style="text-align: center" id ="SHIFT_NO_NAME_${i.index}" sysIndex="${i.index}">${leaveApply.SHIFT_NO_NAME}</td>
					    <input type="hidden" id="DUTY_NO_${i.index}" value="${leaveApply.DUTY_NO}">
					    <input type="hidden" id="POST_FAMILY_${i.index}" value="${leaveApply.POST_FAMILY}">
					    <td  style="text-align: center">${leaveApply.APPLY_TIME}</td>
					    <td style="text-align: center">
					    	<span id="TOT_VAC_CNT_${i.index}">${leaveApply.TOT_VAC_CNT}</span>&nbsp<!--天--><spring:message code="ar.viewitemparameter.title.dayofunit" />
					    </td>
					    <td style="text-align: center">
					    	<span id="SHENGYU_VAC_CNT_${i.index}">${leaveApply.SHENGYU_VAC_CNT}</span>&nbsp<!--天--><spring:message code="ar.viewitemparameter.title.dayofunit" />
					    </td>
					    <!--<td style="text-align: center"><span id="TOT_SHENGYU_CNT_${i.index}"><fmt:formatNumber type="number" value="${(leaveApply.USE_TX)}" maxFractionDigits="1"/></span>小时<spring:message code="ar.viewitemparameter.title.xiaoshi" /></td>-->
				 	    <td style="text-align: center;" sysLog="select" sysIndex="${i.index}" id="LEAVE_TYPE_CODE_NAME_${i.index}" sysValue='${LEAVE_TYPE_CODE }'>${leaveApply.LEAVE_TYPE_CODE_NAME }</td>
				 	    <input type="hidden" id="LEAVE_TYPE_CODE_${i.index}" value="${leaveApply.LEAVE_TYPE_CODE}">
					    <td style="text-align: center;" sysLog="date" sysIndex="${i.index}" format="dd-MM-yyyy" lang="en" id="FROM_DATE_${i.index}" sysFlag="1">${leaveApply.FROM_DATE}</td>
					    <input type="hidden" id="LEAVE_FROM_DATE_${i.index}" value="${leaveApply.FROM_DATE}">
					    <td style="text-align: center;" sysLog="select" sysIndex="${i.index}" id="FROM_TIME_${i.index}" sysValue="${TIME_STR}" sysFlag="TIME">${leaveApply.FROM_TIME }</td>
					    <td style="text-align: center;" sysLog="date" sysIndex="${i.index}" format="dd-MM-yyyy" id="TO_DATE_${i.index}" sysFalg="1">${leaveApply.TO_DATE}</td>
					    <input type="hidden" id="LEAVE_TO_DATE_${i.index}" value="${leaveApply.TO_DATE}">
					    <td style="text-align: center;" sysLog="select" sysIndex="${i.index}" id="TO_TIME_${i.index}" sysValue="${TIME_STR}" sysFlag="TIME">${leaveApply.TO_TIME}</td>
					    <td style="text-align: center" id="APPLY_LENGTH_TEXT_${i.index}">${leaveApply.APPLY_LENGTH}<!--小时-->&nbsp<spring:message code="ar.viewitemparameter.title.xiaoshi" /></td>
					    <input type="hidden" id = "APPLY_LENGTH_${i.index}" value="${leaveApply.APPLY_LENGTH}"> 
					    <input type="hidden" id = "APPLY_LENGTH_DAY_${i.index}" value="${leaveApply.APPLY_LENGTH_DAY}"> 
					    <input type="hidden" id = "DUTY_NO_${i.index}" value="${leaveApply.DUTY_NO}">
					    <td sysLog="text" sysIndex="${i.index}" id="LEAVE_REASON_${i.index}">${leaveApply.LEAVE_REASON}</td>
					    <td  style="text-align: center">
					       <input type="checkbox" id="BUSINESS_YN_${i.index}" name="BUSINESS_YN" onclick="updateChecked(${i.index})" <c:if test="${leaveApply.BUSINESS_YN eq 1}"> checked="checked"</c:if> value="${leaveApply.USECAR_YN}">
					    </td>
					    <td sysLog="text" sysIndex="${i.index}" id="BUSINESS_ADDRESS_${i.index}">${leaveApply.BUSINESS_ADDRESS}</td>
					    <td style="text-align: center" id="AFFIRMOR_${i.index}">
					        <table width="100%" border="0" cellpadding="0" cellspacing="0" id="addApplyLeaveAffirm_list_${i.index}">
					        </table>
					    </td>
					    <input type="hidden" name="applyLeaveCount${i.index}" id="applyLeaveCount${i.index}" value="1">
					    <td  style="text-align: center">${leaveApply.AFFIRM_FLAG_NAME}&nbsp;<c:if test="${leaveApply.CONFIRM_FLAG ne '1' and leaveApply.CONFIRM_FLAG ne '2' }"><!--人事未确认--><spring:message code="ess.title.WEIQUEREN" /></c:if><c:if test="${leaveApply.CONFIRM_FLAG eq '1' }"><!--人事通过--><spring:message code="ess.title.RENSHITONGGUO" /></c:if><c:if test="${leaveApply.CONFIRM_FLAG eq '2' }"><!--人事否决--><spring:message code="ess.title.RENSHITONGGUO" /></c:if></td>
					    <td >
					    	<c:forEach items="${leaveApply.fileList}" var="item" varStatus="j">
									<a href="/ess/infoApplyLeave/downloadFile?fileName=${item.FILE_URL }&file=${item.FILE_NAME}" >${item.FILE_NAME}</a><br/>
							</c:forEach>
						</td> 
					   	<td style="text-align: center">${leaveApply.CREATED_BY}</td>
					    <input type="hidden" id = "AFFIRM_FLAG_${i.index}" value="${leaveApply.AFFIRM_FLAG}">
					    <div id="modifyFlag_${i.index}" sysLog="modifyFlag" sysIndex="${i.index}" style="display:none;"></div>
					</tr>
			</c:forEach>
			</tbody>
		</table>
		<a id="onckLeave" name="onckLeave"  href="" lookupGroup="person" rel="submitKeyClick_apply_Leave_affirm"></a>
	</form >
	<a id="onckSche" name="onckSche"  href="" lookupGroup="person"></a>
</div>