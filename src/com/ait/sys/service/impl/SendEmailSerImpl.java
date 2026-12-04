package com.ait.sys.service.impl;

import hanwha.neo.branch.ss.approval.vo.ApprovalDocumentStatus;
import hanwha.neo.branch.ss.approval.vo.MisKey;
import hanwha.neo.branch.ss.approval.vo.SignerInfo;
import hanwha.neo.branch.ss.common.vo.WsException;
import hanwha.neo.branch.ss.org.service.NeoOrgWsProxy;
import hanwha.neo.branch.ss.org.vo.OrgUserVO;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.rmi.RemoteException;
import java.text.DecimalFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import javax.servlet.http.HttpServletRequest;

import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.xhtmlrenderer.pdf.ITextFontResolver;
import org.xhtmlrenderer.pdf.ITextRenderer;

import com.ait.edu.dao.TrainEducationDao;
import com.ait.ess.dao.InfoApplyDao;
import com.ait.ess.dao.InfoApplyLeaveDao;
import com.ait.evs.dao.EvsManageDao;
import com.ait.sys.dao.SendEmailDao;
import com.ait.sys.service.SendEmailSer;
import com.ait.web.util.DateUtil;
import com.ait.web.util.MailManager;
import com.ait.web.util.MailSendApprovalManager;
import com.ait.web.util.ObjectBindUtil;
import com.ait.web.util.StringUtil;
import com.lowagie.text.pdf.BaseFont;

/**
 * 发送审批邮件
 *
 */
@Service
public class SendEmailSerImpl implements SendEmailSer{

	private static final Logger logger = Logger.getLogger(SendEmailSerImpl.class);
	/* Tiền tố MISDOCID khi gửi phê duyệt sang Clever (xem MailSendApprovalManager.sendApproval) */
	private static final String MIS_DOC_ID_PREFIX = "HAEVHR_001_";

	@Autowired
	private InfoApplyDao infoApplyDao;
	@Autowired
	MailManager mailManger;
	@Autowired
	MailSendApprovalManager mailSendApprovalManager;
	@Autowired
	private EvsManageDao evsManageDao;
	@Autowired
	private TrainEducationDao eduTrainDao;
	@Autowired
	private SendEmailDao sendEmailDao;
	@Autowired
	private InfoApplyLeaveDao infoApplyLeaveDao;
	
	public void sendAffirmEmail(){
		boolean flag = true;
		List sendAffirmEmailList = infoApplyDao.viewApprovalInfo(null, "sendAffirmEmail");
		if(sendAffirmEmailList != null && sendAffirmEmailList.size() > 0){
			for (int i = 0;i < sendAffirmEmailList.size(); i++){
				Map map = (Map)sendAffirmEmailList.get(i);
				//0：如果是待发送状态 直接发送    3：需要先封装模板的，先读取模板再发送
				if("3".equals(StringUtil.checkNull(map.get("SEND_FLAG")))){
					if("31".equals(StringUtil.checkNull(map.get("APPLY_TYPE_CODE")))){//加班
						this.composeOtMailTemplate(map);
					}else if("21".equals(StringUtil.checkNull(map.get("APPLY_TYPE_CODE")))){//考勤
						this.composeLeaveMailTemplate(map);
					}
				}
				flag = mailManger.sendmail(map);
				//更新邮件发送状态
				try {
					if(flag){
						map.put("SEND_FINISH_FLAG", 1);
					}else{
						map.put("SEND_FINISH_FLAG", 4);
					}
					infoApplyDao.viewModifyApprovalInfo(map, "updateMailSendStatus");
				} catch (Exception e) {
					e.printStackTrace();
				}
			}
		}
	}
	
	/**
	 * 封装加班信息
	 * @param map
	 * @return
	 */
	private void composeOtMailTemplate(Map map){
		Map resultMap = null;
		StringBuffer affirmContent = new StringBuffer();
		List otApplyInfo = infoApplyDao.viewApprovalInfo(map, "getSSTOtInfoList");
		if(otApplyInfo != null && otApplyInfo.size() > 0){
			resultMap = (Map)otApplyInfo.get(0);
		}
		if(resultMap != null){
			//获取当前审批者
			List viewAffirmList = infoApplyDao.viewApprovalInfo(map, "viewAffirmList");
			if(viewAffirmList != null && viewAffirmList.size() > 0){
				for(int i=0;i<viewAffirmList.size();i++){
					Map affirmMap = (Map)viewAffirmList.get(i);
					if(i == 0){
						resultMap.put("TITLE", StringUtil.checkNull(affirmMap.get("TITLE")));
						resultMap.put("APPLY_PERSON_INFO", StringUtil.checkNull(affirmMap.get("APPLY_PERSON_INFO")));
					}
					affirmContent.append("<tr>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("AFFIRM_LEVEL")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("AFFIRM_TYPE_NAME")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("AFFIRM_FLAG_NAME")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("AFFIRM_NAME")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("AFFIRM_CONTENT")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("UPDATE_DATE")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("DEPTNAME")) + "</td>");
					affirmContent.append("</tr>");
				}
			}
			resultMap.put("AFFIRM_CONTENT", affirmContent.toString());
			resultMap.put("MAIL_LOGIN_EMPID", map.get("MAIL_LOGIN_EMPID"));
			map.put("EMAIL_CONTENT", MailManager.composeTemplate("OT", resultMap));
		}
	}
	
	/**
	 * 封装休假信息
	 * @param map
	 * @return
	 */
	private void composeLeaveMailTemplate(Map map){
		Map resultMap = null;
		StringBuffer affirmContent = new StringBuffer();
		List LeaveApplyInfo = infoApplyDao.viewApprovalInfo(map, "getSSTLeaveAffirmInfoList");
		if(LeaveApplyInfo != null && LeaveApplyInfo.size() > 0){
			resultMap = (Map)LeaveApplyInfo.get(0);
		}
		if(resultMap != null){
			//获取当前审批者
			List viewAffirmList = infoApplyDao.viewApprovalInfo(map, "viewAffirmList");
			if(viewAffirmList != null && viewAffirmList.size() > 0){
				for(int i=0;i<viewAffirmList.size();i++){
					Map affirmMap = (Map)viewAffirmList.get(i);
					if(i == 0){
						resultMap.put("TITLE", StringUtil.checkNull(affirmMap.get("TITLE")));
						resultMap.put("APPLY_PERSON_INFO", StringUtil.checkNull(affirmMap.get("APPLY_PERSON_INFO")));
					}
					affirmContent.append("<tr>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("AFFIRM_LEVEL")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("AFFIRM_TYPE_NAME")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("AFFIRM_FLAG_NAME")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("AFFIRM_NAME")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("AFFIRM_CONTENT")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("UPDATE_DATE")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("DEPTNAME")) + "</td>");
					affirmContent.append("</tr>");
				}
			}
			resultMap.put("AFFIRM_CONTENT", affirmContent.toString());
			resultMap.put("MAIL_LOGIN_EMPID", map.get("MAIL_LOGIN_EMPID"));
			//年假 封装年假使用情况
			if("26".equals(StringUtil.checkNull(map.get("APPLY_TYPE")))){
				Map vacTempMap = new LinkedHashMap();
				vacTempMap.put("APPLY_PERSON_ID", map.get("APPLY_PERSON_ID"));
				vacTempMap.put("YEAR", StringUtil.checkNull(map.get("YEAR")));
				List empVacInfoList = infoApplyDao.viewApprovalInfo(vacTempMap, "getEmpVacInfoSSTForDisplay");
				if(empVacInfoList != null && empVacInfoList.size() > 0){
					Map vacMap = (Map)empVacInfoList.get(0);
					resultMap.put("TOTAL_VAC", vacMap.get("TOTAL_VAC"));
					resultMap.put("USE_VAC", vacMap.get("USE_VAC"));
					resultMap.put("LEAVE_VAC", vacMap.get("LEAVE_VAC"));
				}else{
					resultMap.put("TOTAL_VAC", "0");
					resultMap.put("USE_VAC", "0");
					resultMap.put("LEAVE_VAC", "0");
				}
				map.put("EMAIL_CONTENT", MailManager.composeTemplate("VAC", resultMap));
			}else{
				map.put("EMAIL_CONTENT", MailManager.composeTemplate("LEAVE", resultMap));
			}
		}
	}
	
	/**
	 * HAE审批邮件发送
	 */
	public void sendAffirmEmailHAE(int affirmLevel){

		//读取模板信息
		String template = MailManager.readTemplate("approvalHAE");

		List isWeekendList = infoApplyDao.viewApprovalInfo(null, "isWeekend");
		Map isWeekendmap = (Map)isWeekendList.get(0);
		//获取需要接受邮件的审批人
		List sendAffirmEmailList = new ArrayList();
		if(affirmLevel == 1){
			sendAffirmEmailList = infoApplyDao.viewApprovalInfo(null, "getAffirmDeptManger1");
		}else if(affirmLevel == 2){
			sendAffirmEmailList = infoApplyDao.viewApprovalInfo(null, "getAffirmDeptManger2");
		}else if(affirmLevel == 3){
			sendAffirmEmailList = infoApplyDao.viewApprovalInfo(null, "getAffirmSuper");
		}
		
		//封装邮件信息并发送
		if(sendAffirmEmailList != null && sendAffirmEmailList.size() > 0){
			for (int i = 0;i < sendAffirmEmailList.size(); i++){
				Map map = (Map)sendAffirmEmailList.get(i);
				/*已根据国籍匹配语言，再此注释*/
				/*if(affirmLevel == 2){
					map.put("MAIL_LANGUAGE", "ko");
				}else{
					map.put("MAIL_LANGUAGE", "vi");
				}*/
				if(StringUtil.checkNull(isWeekendmap.get("CURRENT_DATE")).equals(StringUtil.checkNull(isWeekendmap.get("WORKDAY")))){
					if(!StringUtil.checkNull(isWeekendmap.get("CURRENT_DATE")).equals(StringUtil.checkNull(isWeekendmap.get("END_DATE")))){
						map.put("EMAIL_TITLE", "Approve Info Weekend【YHR】Date：" + isWeekendmap.get("START_DATE") + "~" + isWeekendmap.get("END_DATE"));
						map.put("WEEKEND_FLAG", "WEEKEND");
						map.put("START_DATE", isWeekendmap.get("START_DATE"));
						map.put("END_DATE", isWeekendmap.get("END_DATE"));
						//封装模板信息
						this.composeMailTemplate(template,map);
						//发送
						mailManger.sendmail(map);
					}
					map.put("EMAIL_TITLE", "Approve Info【YHR】Date：" + isWeekendmap.get("CURRENT_DATE"));
					map.put("WEEKEND_FLAG", "WORKDAY");
					//封装模板信息
					this.composeMailTemplate(template,map);
					//发送
					mailManger.sendmail(map);
				}
			}
		}
	}

	/**
	 * 封装审批信息TSTO
	 * @param map
	 * @return
	 */
	private void composeMailTemplate(String template,Map map){
		Map resultMap = new LinkedHashMap();
		//只有工作日才有必要查询申请的休假信息
		if(StringUtil.checkNull(map.get("WEEKEND_FLAG")).equals("WORKDAY")){
			composeMailTemplateAtt(map,resultMap);
		}
		composeMailTemplateOt(map,resultMap);
		composeMailTemplateOtTotal(map,resultMap);
		resultMap.put("MAIL_LOGIN_EMPID", map.get("MAIL_LOGIN_EMPID"));
//		resultMap.put("MAIL_LANGUAGE", map.get("MAIL_LANGUAGE"));
		map.put("EMAIL_CONTENT", MailManager.composeTemplateByParam(template, resultMap));
		map.put("EMAIL_CONTENT", map.get("EMAIL_CONTENT").toString().replace("{MAIL_LANGUAGE}",map.get("MAIL_LANGUAGE").toString()));
	}

	/**
	 * 封装考勤信息HTSV
	 * @param map
	 * @return
	 */
	private void composeMailTemplateAtt(Map map,Map resultMap){
		StringBuffer affirmContent = new StringBuffer();
		//工作日 周末 区分标示
		//String weekFlag = StringUtil.checkNull(map.get("WEEKEND_FLAG"));
		if(resultMap != null){
			//封装考勤信息HTSV
			List viewAffirmList = null;
			//if("WEEKEND".equals(weekFlag)){
			//	viewAffirmList = infoApplyDao.viewApprovalInfo(map, "composeMailTemplateChuchaiWEEKEND");
			//}else{
			//获取考勤申请信息
				viewAffirmList = infoApplyDao.viewApprovalInfo(map, "composeMailTemplateAtt");
			//}
			if(viewAffirmList != null && viewAffirmList.size() > 0){
				for(int i=0;i<viewAffirmList.size();i++){
					Map affirmMap = (Map)viewAffirmList.get(i);
					affirmContent.append("<tr>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + (i + 1) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: left\">" + StringUtil.checkNull(affirmMap.get("ORG_NAME_LOCAL")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("EMP_CNT")) + "</td>");
					affirmContent.append("</tr>");
				}
			}
			resultMap.put("AFFIRM_CONTENT_CHUCHAI", affirmContent.toString());
		}
	}
	
	/**
	 * 封装加班信息HTSV
	 * @param map
	 * @return
	 */
	private void composeMailTemplateOt(Map map,Map resultMap){
		StringBuffer affirmContent = new StringBuffer();
		//工作日 周末 区分标示
		String weekFlag = StringUtil.checkNull(map.get("WEEKEND_FLAG"));
		if(resultMap != null){
			//获取封装加班信息TSTO
			List viewAffirmList = null;
			if("WEEKEND".equals(weekFlag)){
				viewAffirmList = infoApplyDao.viewApprovalInfo(map, "composeMailTemplateOtWEEKEND");
			}else{
				viewAffirmList = infoApplyDao.viewApprovalInfo(map, "composeMailTemplateOt");
			}
			if(viewAffirmList != null && viewAffirmList.size() > 0){
				for(int i=0;i<viewAffirmList.size();i++){
					Map affirmMap = (Map)viewAffirmList.get(i);
					affirmContent.append("<tr>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + (i + 1) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: left\">" + StringUtil.checkNull(affirmMap.get("ORG_NAME_LOCAL")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("EMP_CNT")) + "</td>");
					affirmContent.append("</tr>");
				}
			}
			resultMap.put("AFFIRM_CONTENT_OT", affirmContent.toString());
		}
	}
	
	/**
	 * 封装加班月统计信息TSTO
	 * @param map
	 * @return
	 */
	private void composeMailTemplateOtTotal(Map map,Map resultMap){
		StringBuffer affirmContent = new StringBuffer();
		//工作日 周末 区分标示
//		String weekFlag = StringUtil.checkNull(map.get("WEEKEND_FLAG"));
		if(resultMap != null){
			//要封装的信息
			List viewAffirmList = null;
//			if("WEEKEND".equals(weekFlag)){
//				viewAffirmList = infoApplyDao.viewApprovalInfo(map, "composeMailTemplateOtTotalWEEKEND");
//			}else{
				viewAffirmList = infoApplyDao.viewApprovalInfo(map, "composeMailTemplateOtTotal");
//			}
			if(viewAffirmList != null && viewAffirmList.size() > 0){
				for(int i=0;i<viewAffirmList.size();i++){
					Map affirmMap = (Map)viewAffirmList.get(i);
					affirmContent.append("<tr>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + (i + 1) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: left\">" + StringUtil.checkNull(affirmMap.get("ORG_NAME_LOCAL")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("EMP_CNT")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("OT_LENGTH")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("LENGTH_FLAG20")) + "</td>");
					affirmContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(affirmMap.get("LENGTH_FLAG30")) + "</td>");
					affirmContent.append("</tr>");
				}
			}
			resultMap.put("AFFIRM_CONTENT_OT_TOTAL", affirmContent.toString());
		}
	}
	
	/**
	 * 发送社会活动邮件
	 */
	public void sendActivityEmail(Map mapParameter){
		boolean flag = true;
		List sendAffirmEmailList = evsManageDao.viewEvsList(mapParameter, "viewAfirmEmailList"); 
		List sendPersonEmailList = evsManageDao.viewEvsList(mapParameter, "viewObjectList");
		if(sendAffirmEmailList != null && sendAffirmEmailList.size() > 0){
			for (int i = 0;i < sendAffirmEmailList.size(); i++){
				Map map = (Map)sendAffirmEmailList.get(i);
				map.put("EMAIL_TITLE", "Please evaluate "+ map.get("RESUME_NAME"));
				map.put("EMAIL_CONTENT", "There was a evaluation " + map.get("RESUME_NAME") + " Please evaluate the 1st or 2nd");
				flag = mailManger.sendmail(map);
			}
		}
		
		if(sendPersonEmailList != null && sendPersonEmailList.size() > 0){
			for (int i = 0;i < sendPersonEmailList.size(); i++){
				Map map = (Map)sendPersonEmailList.get(i);
				map.put("EMAIL_TITLE", "Please self-evaluate "+ map.get("RESUME_NAME"));
				map.put("EMAIL_CONTENT", "There was a evaluation " + map.get("RESUME_NAME") + " Please self-evaluate");
				flag = mailManger.sendmail(map);
			}
		}
	}
	
	public void sendEvsEmail(Map mapParameter){
		boolean flag = true;
		List sendAffirmEmailList = infoApplyDao.viewApprovalInfo(null, "sendEvsEmail");
		List arfirmPerson = infoApplyDao.viewApprovalInfo(mapParameter, "sendEvsEmail");
		if(sendAffirmEmailList != null && sendAffirmEmailList.size() > 0){
			for (int i = 0;i < sendAffirmEmailList.size(); i++){
				Map map = (Map)sendAffirmEmailList.get(i);
				flag = mailManger.sendmail(map);
				//更新邮件发送状态
				try {
					if(flag){
						map.put("SEND_FINISH_FLAG", 1);
					}else{
						map.put("SEND_FINISH_FLAG", 4);
					}
					infoApplyDao.viewModifyApprovalInfo(map, "updateEvsMailSendStatus");
				} catch (Exception e) {
					e.printStackTrace();
				}
			}
		}
	}
	
	/**
	 * 发送社会活动邮件
	 */
	public void sendTrainPlanEmail(Map mapParameter){
		boolean flag = true;
		String studentList = eduTrainDao.queryDesEmployee(mapParameter);
		String []students = studentList.split(",");
		for (int i = 0; i < students.length; i++) {
			mapParameter.put("studentImp", students[i]);
			String studentEmail = eduTrainDao.queryStudents(mapParameter, "queryStudents");
			Map map = (Map) eduTrainDao.planManagerInfo(mapParameter);
			map.put("EMAIL", studentEmail);
			map.put("EMAIL_TITLE", "Vv There was a training plan: "+ map.get("COURSE_NAME_CODE"));
			map.put("EMAIL_CONTENT", "There was a training plan: " + map.get("COURSE_NAME_CODE") + " Start date: "+map.get("PLAN_STARTDATE")+" End date: "+map.get("PLAN_ENDDATE")
					+ "Please register for the course ");
			flag = mailManger.sendmail(map);
		}
	}
	
	/**
	 * 工资条发送
	 */
	public void sendPayStubEmail(HttpServletRequest request, List resultList){

		//读取模板信息
		String template = MailManager.readTemplate("payStub");
		String path = request.getSession().getServletContext().getRealPath("/");
		//封装邮件信息并发送
		if(resultList != null && resultList.size() > 0){
			for (int i = 0;i < resultList.size(); i++){
				Map map = (Map)resultList.get(i);
				Map personInfo = (Map) map.get("personInfo");
				if(personInfo != null){
					String pdfPath = path+"/resources/template/payPdf/" + personInfo.get("EMPID")+"_"+personInfo.get("PAY_DATE")+".pdf";
					File file = new File(pdfPath);
					map.put("EMAIL_TITLE", "PHIẾU LƯƠNG " + personInfo.get("PAY_DATE"));
					map.put("EMAIL", personInfo.get("EMAIL"));
					map.put("ATTACH_PATH", pdfPath);
					map.put("EMAIL_CONTENT", "Tra cứu phiếu lương ở tệp đính kèm;<br/>Please check payroll in the attachment;");
					//封装模板信息
					//this.composeMailPayStubTemplate(request,template,map);
					//发送
					//mailManger.sendmail(map);
					if(file.exists()){
						mailManger.sendmailattachment(map);
					}
				}
			}
		}
	}
	
	/**
	 * 封装工资条信息
	 * @param map
	 * @return
	 */
	private void composeMailPayStubTemplate(HttpServletRequest request,String template,Map map){
		Map resultMap = new LinkedHashMap();
		
		String basePath = request.getSession().getServletContext().getRealPath("");
		String inputFile = basePath+"//resources//template//mail//payStub.htm";
		
		InputStream is = null;
		InputStreamReader isr = null;
		String result = "";
		/*读取模板*/
		int data=0;
		char[] ch =new char[1024];
		try {
			is = new FileInputStream(inputFile);
			isr = new InputStreamReader(is,"utf-8");
			result = "";
			while((data = isr.read(ch))!=-1){
	             result+=new String(ch,0,data);
			}
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		
		//String result = MailManager.composeTemplateByParam(template, resultMap);
		
		String replaceStr = "";
		double replaceDou = 0;
		DecimalFormat decimalFormat = new DecimalFormat("#,##0");

		/*取三种项目最多的数量*/
		int maxDataCount = 0;
		int dataCount_1 = 0;
		int dataCount_2 = 0;
		int dataCount_3 = 0;

		Map personInfo = (Map) map.get("personInfo");
		result = result.replace("[PAY_DATE]", personInfo.get("PAY_DATE")==null?"":personInfo.get("PAY_DATE")+"");
		result = result.replace("[Name]", personInfo.get("LOCAL_NAME")==null?"":personInfo.get("LOCAL_NAME")+"");
		result = result.replace("[Employee No]", personInfo.get("EMPID")==null?"":personInfo.get("EMPID")+"");
		result = result.replace("[Department]", personInfo.get("DEPT_NAME")==null?"":personInfo.get("DEPT_NAME")+"");
		result = result.replace("[Employee type]", personInfo.get("EMP_TYPE_NAME")==null?"":personInfo.get("EMP_TYPE_NAME")+"");
		result = result.replace("[Post family]", personInfo.get("POST_FAMILY_NAME")==null?"":personInfo.get("POST_FAMILY_NAME")+"");
		result = result.replace("[Rank]", personInfo.get("POST_GRADE_NAME")==null?"":personInfo.get("POST_GRADE_NAME")+"");
		result = result.replace("[Position]", personInfo.get("POSITION_NAME")==null?"":personInfo.get("POSITION_NAME")+"");
		result = result.replace("[Employee office]", personInfo.get("EMP_OFFICE_NAME")==null?"":personInfo.get("EMP_OFFICE_NAME")+"");
		result = result.replace("[Actual payment]", personInfo.get("REAL_WAGES")==null?"":decimalFormat.format(personInfo.get("REAL_WAGES")));
		
		List paEmpVacInfo = (List) map.get("paEmpVacInfo");
		replaceStr = "";
		for(int j=0;j<paEmpVacInfo.size();j++){
			Map vacMap = (Map) paEmpVacInfo.get(j);
			replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+vacMap.get("TOTAL_VAC_CNT")+"</td>"
		                  + "<td style='text-align: center;' class='td_type'>"+vacMap.get("USED_VAC_CNT")+"</td>"
		                  + "<td style='text-align: center;' class='td_type'>"+vacMap.get("SHENGYU_VAC_CNT")+"</td></tr>";
		}
		result = result.replace("[Annual leave]", replaceStr);
		
		List paEmpAccount = (List) map.get("paEmpAccount");
		replaceStr = "";
		for(int j=0;j<paEmpAccount.size();j++){
			Map accMap = (Map) paEmpAccount.get(j);
			replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+accMap.get("ACCOUNT_TYPE")+"</td>"
		                  + "<td style='text-align: center;' class='td_type'>"+accMap.get("ACCOUNT_NO")+"</td></tr>";
		}
		result = result.replace("[Bank Account]", replaceStr);
		/*标准项目*/
		List payStubList = (List) map.get("payStubList");
		replaceStr = "";
		for(int j=0;j<payStubList.size();j++){
			Map paMap = (Map) payStubList.get(j);
			if("4".equals(paMap.get("ITEM_TYPE").toString())){
				replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+paMap.get("ITEM_NAME")+"</td>"
			                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(paMap.get("ITEM_VALUE"))+"</td></tr>";
			}
		}
		result = result.replace("[Basic project]", replaceStr);
		/*基本工资+所有津贴*/
		replaceDou = 0;
		for(int j=0;j<payStubList.size();j++){
			Map paMap = (Map) payStubList.get(j);
			if("4".equals(paMap.get("ITEM_TYPE").toString())){
				replaceDou += Integer.parseInt(paMap.get("ITEM_VALUE").toString());
			}
		}
		result = result.replace("[Basic allowance]", decimalFormat.format(replaceDou));
		/*出勤明细*/
		replaceStr = "";
		for(int j=0;j<payStubList.size();j++){
			Map paMap = (Map) payStubList.get(j);
			if("1".equals(paMap.get("ITEM_TYPE").toString())){
				replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+paMap.get("ITEM_NAME")+"</td>"
			                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(paMap.get("ITEM_VALUE"))+"</td></tr>";
				++dataCount_1;
			}
		}
		if(dataCount_1 > maxDataCount){
			maxDataCount = dataCount_1;
		}
		result = result.replace("[Attendance detail]", replaceStr);
		
		/*工资明细*/
		replaceStr = "";
		for(int j=0;j<payStubList.size();j++){
			Map paMap = (Map) payStubList.get(j);
			if("2".equals(paMap.get("ITEM_TYPE").toString())){
				replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+paMap.get("ITEM_NAME")+"</td>"
			                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(paMap.get("ITEM_VALUE"))+"</td></tr>";
				++dataCount_2;
			}
		}
		if(dataCount_2 > maxDataCount){
			maxDataCount = dataCount_2;
		}
		result = result.replace("[Salary detail]", replaceStr);
		
		/*总工资*/
		replaceDou = 0;
		for(int j=0;j<payStubList.size();j++){
			Map paMap = (Map) payStubList.get(j);
			if("2".equals(paMap.get("ITEM_TYPE").toString())){
				replaceDou += Integer.parseInt(paMap.get("ITEM_VALUE").toString());
			}
		}
		result = result.replace("[Total Pay]", decimalFormat.format(replaceDou));
		
		/*扣除明细*/
		replaceStr = "";
		List insuranceRateList = (List) map.get("insuranceRateList");
		for(int j=0;j<payStubList.size();j++){
			Map paMap = (Map) payStubList.get(j);
			if("3".equals(paMap.get("ITEM_TYPE").toString())){
				for(int k=0;k<insuranceRateList.size();k++){
					Map inRateMap = (Map) insuranceRateList.get(k);
					if("570057".equals(paMap.get("ITEM_NO").toString())
							&& "540065".equals(inRateMap.get("PARAM_ITEM_NO").toString())){
								replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+paMap.get("ITEM_NAME")+" "+inRateMap.get("ITEM_VALUE")+"</td>"
				                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(paMap.get("ITEM_VALUE"))+"</td></tr>";
					}
					if("570058".equals(paMap.get("ITEM_NO").toString())
							   && "540066".equals(inRateMap.get("PARAM_ITEM_NO").toString())){
								replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+paMap.get("ITEM_NAME")+" "+inRateMap.get("ITEM_VALUE")+"</td>"
				                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(paMap.get("ITEM_VALUE"))+"</td></tr>";
					}
					if("570059".equals(paMap.get("ITEM_NO").toString())
							   && "540067".equals(inRateMap.get("PARAM_ITEM_NO").toString())){
								replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+paMap.get("ITEM_NAME")+" "+inRateMap.get("ITEM_VALUE")+"</td>"
				                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(paMap.get("ITEM_VALUE"))+"</td></tr>";
					}
					if("570061".equals(paMap.get("ITEM_NO").toString())
							   && "540068".equals(inRateMap.get("PARAM_ITEM_NO").toString())){
								replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+paMap.get("ITEM_NAME")+" "+inRateMap.get("ITEM_VALUE")+"</td>"
				                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(paMap.get("ITEM_VALUE"))+"</td></tr>";
					}
					if("570062".equals(paMap.get("ITEM_NO").toString())
							   && "540069".equals(inRateMap.get("PARAM_ITEM_NO").toString())){
								replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+paMap.get("ITEM_NAME")+" "+inRateMap.get("ITEM_VALUE")+"</td>"
				                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(paMap.get("ITEM_VALUE"))+"</td></tr>";
					}
					if("570063".equals(paMap.get("ITEM_NO").toString())
							   && "540070".equals(inRateMap.get("PARAM_ITEM_NO").toString())){
								replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+paMap.get("ITEM_NAME")+" "+inRateMap.get("ITEM_VALUE")+"</td>"
				                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(paMap.get("ITEM_VALUE"))+"</td></tr>";
					}
					if(k == insuranceRateList.size()-1
							&& !"570057".equals(paMap.get("ITEM_NO").toString())
							&& !"570058".equals(paMap.get("ITEM_NO").toString())
							&& !"570059".equals(paMap.get("ITEM_NO").toString())
							&& !"570061".equals(paMap.get("ITEM_NO").toString())
							&& !"570062".equals(paMap.get("ITEM_NO").toString())
							&& !"570063".equals(paMap.get("ITEM_NO").toString())){
						replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+paMap.get("ITEM_NAME")+"</td>"
		                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(paMap.get("ITEM_VALUE"))+"</td></tr>";
					}
					
				}
				++dataCount_3;
			}
		}
		if(dataCount_3 > maxDataCount){
			maxDataCount = dataCount_3;
		}
		result = result.replace("[Deduction detail]", replaceStr);
		
		/*总扣除*/
		replaceDou = 0;
		for(int j=0;j<payStubList.size();j++){
			Map paMap = (Map) payStubList.get(j);
			if("3".equals(paMap.get("ITEM_TYPE").toString())){
				replaceDou += Integer.parseInt(paMap.get("ITEM_VALUE").toString());
			}
		}
		result = result.replace("[Total deduct]", decimalFormat.format(replaceDou));
		
		/*其他福利*/
		List paInputItemList = (List) map.get("paInputItemList");
		replaceStr = "";
		for(int j=0;j<paInputItemList.size();j++){
			Map inputMap = (Map) paInputItemList.get(j);
			replaceStr += "<tr><td style='text-align: center;' class='td_type'>"+inputMap.get("REMARK")+"</td>"
		                  + "<td style='text-align: right;' class='td_type'>"+decimalFormat.format(inputMap.get("RETURN_VALUE"))+"</td></tr>";
		}
		result = result.replace("[Other benefits]", replaceStr);
		
		/*设置div最大高度*/
		result = result.replace("[maxHeightData]", (maxDataCount*25+50)+"");
	    /*特殊字符设置*/
		result = result.replace("&", "&amp;");
		result = result.replace("&amp;nbsp;", "&nbsp;");
		
		map.put("EMAIL_CONTENT", result);
	}
	
	/**
	 * HAE待审批发送到eagleoffice审批箱
	 */
	public List getAffirmInfoEmailApproval(HttpServletRequest request){
		return this.getAffirmInfoEmailApproval(request, null);
	}

	/**
	 * HAE: lấy đơn chờ gửi sang Clever.
	 * applyNoList khác rỗng -> chỉ lấy các đơn này (lọc ngay trong SQL, không lấy toàn bộ rồi mới lọc).
	 */
	public List getAffirmInfoEmailApproval(HttpServletRequest request, List applyNoList){
		/*获得web service服务*/
		NeoOrgWsProxy neoOrgWsProxy = mailSendApprovalManager.getNeoOrgWsProxy();
		List applyList = new ArrayList();
		// Bỏ lời gọi kiểm tra kết nối searchUserByEmpolyeeNo("20100196") mỗi lần đồng bộ:
		// nếu Cleverse lỗi mạng thì fillCleverUserKey trả về false và dừng ngay bên dưới.
		{
			LinkedHashMap paramMap = ObjectBindUtil.getRequestParamData(request);
			if(applyNoList != null && !applyNoList.isEmpty()){
				paramMap.put("APPLY_NO_LIST", applyNoList);
			}

			//读取模板信息
			String template = MailManager.readTemplate("approvalInfo");
			Map replaceMap = new LinkedHashMap();
			applyList= this.sendEmailDao.getWaitSendApplyInfoList(paramMap);

			if(applyList != null){
				for(int i=0;i<applyList.size();i++){
					StringBuffer tempContent = new StringBuffer();
					StringBuffer infoContent = new StringBuffer();
					Map applyMap = (Map) applyList.get(i);
					paramMap.put("APPLY_NO", applyMap.get("APPLY_NO"));
					List affirmList = this.sendEmailDao.getAffirmListByApplyNo(paramMap);
					List receiverList = this.sendEmailDao.getReceiverListByApplyNo(paramMap);
					if(!this.fillCleverUserKey(neoOrgWsProxy, affirmList)
							|| !this.fillCleverUserKey(neoOrgWsProxy, receiverList)){
						// Cleverse lỗi mạng/timeout: không gửi gì trong lần này (giống kiểm tra kết nối cũ)
						logger.error("getAffirmInfoEmailApproval: Cleverse không phản hồi, dừng đồng bộ");
						return new ArrayList();
					}
					if("21".equals(StringUtil.checkNull(applyMap.get("APPLY_TYPE_NO")))){
						paramMap.put("APPLY_TYPE", "LEAVE_APPLY");
					}else{
						paramMap.put("APPLY_TYPE", "");
					}
					
					/*List fileList = this.infoApplyLeaveDao.getEssFileList(paramMap);
					if(fileList!=null){
						for(int j=0;j<fileList.size();j++){
							Map fileMap = (Map) fileList.get(j);
							fileMap.put("FILE_URL", basePath + fileMap.get("FILE_URL"));
						}
					}*/
					
					infoContent.append("<tr>");
					infoContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("LOCAL_NAME")) + "</td>");
					infoContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("EMPID")) + "</td>");
					infoContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("DEPT_NAME")) + "</td>");
					infoContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("POSITION_NAME")) + "</td>");
					infoContent.append("</tr>");
					tempContent.append("<tr>");
					if ("310".equals(StringUtil.checkNull(applyMap.get("APPLY_TYPE_NO")))) {
						tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" +" (OT Over) " + StringUtil.checkNull(applyMap.get("APPLY_TYPE_NAME_KO"))
						 +" / "+ StringUtil.checkNull(applyMap.get("APPLY_TYPE_NAME_VI")) +"</td>");
					}else {
						tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("APPLY_TYPE_NAME_KO"))
						 +" / "+ StringUtil.checkNull(applyMap.get("APPLY_TYPE_NAME_VI")) +"</td>");
					}
					tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("FROM_TIME")) + "</td>");
					tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("TO_TIME")) + "</td>");
					if("21".equals(StringUtil.checkNull(applyMap.get("APPLY_TYPE_NO")))){
						tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("ATT_LENGTH")) + "</td>");
					}else if("OT".equals(StringUtil.checkNull(applyMap.get("APPLY_SOURCE")))){
						// Chỉ đơn tăng ca (ESS_APPLY_OT / ESS_APPLY_OT_OVER) mới kèm tổng giờ tăng ca tháng
						tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("OT_LENGTH")) + "(Total overtime in month: "+StringUtil.checkNull(applyMap.get("OT_TOTAIL_MONTH"))+")"+ "</td>");
					}else {
						tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("OT_LENGTH")) + "</td>");
					}
					tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("REMARK")) + "</td>");
					tempContent.append("</tr>");
					replaceMap.put("APPLY_PERSON_INFO", infoContent);
					replaceMap.put("APPAL_ATT_INFO", tempContent);
					applyMap.put("content", MailManager.composeTemplateByParam(template, replaceMap));
					applyMap.put("TITLE", applyMap.get("APPLY_TYPE_NAME").toString()
										  +" Application("+applyMap.get("LOCAL_NAME").toString()+")[Date: "
										  +applyMap.get("APPLY_TIME").toString()+"]");
					applyMap.put("fileList", new ArrayList());
					applyMap.put("affirmList", affirmList);
					applyMap.put("receiverList", receiverList);
				}
			}
		}
		return applyList;

	}

	/* Cache EMPID -> userKey Cleverse dùng chung toàn ứng dụng (service là singleton) */
	private static final long USER_KEY_TTL_MS = 60L * 60 * 1000;       // có userKey: 1 giờ
	private static final long USER_KEY_EMPTY_TTL_MS = 10L * 60 * 1000; // không có trên Cleverse: 10 phút
	private static final int USER_KEY_CACHE_MAX = 5000;                // chặn cache phình to
	private final ConcurrentHashMap<String, CachedUserKey> cleverUserKeyCache = new ConcurrentHashMap<String, CachedUserKey>();

	private static class CachedUserKey {
		final String userKey;
		final long expireAt;
		CachedUserKey(String userKey, long ttl){
			this.userKey = userKey;
			this.expireAt = System.currentTimeMillis() + ttl;
		}
	}

	/**
	 * Gán "Userkey" (Cleverse) cho từng người trong list theo AFFIRM_EMPID, dùng cache cấp ứng dụng.
	 * Lỗi nghiệp vụ -> bỏ qua người đó (không cache, lần sau thử lại).
	 * @return false nếu gặp lỗi mạng/timeout (caller nên dừng đồng bộ), true nếu bình thường
	 */
	private boolean fillCleverUserKey(NeoOrgWsProxy neoOrgWsProxy, List personList){
		if(personList == null){
			return true;
		}
		for(int j = 0; j<personList.size();j++){
			Map personMap = (Map) personList.get(j);
			String empId = StringUtil.checkNull(personMap.get("AFFIRM_EMPID"));
			if(empId.length() == 0){
				continue;
			}
			CachedUserKey cached = cleverUserKeyCache.get(empId);
			String userKey;
			if(cached != null && cached.expireAt > System.currentTimeMillis()){
				userKey = cached.userKey;
			}else{
				try {
					OrgUserVO[] orgUsers = neoOrgWsProxy.searchUserByEmpolyeeNo(empId);
					userKey = (orgUsers == null || orgUsers.length <= 0) ? "" : StringUtil.checkNull(orgUsers[0].getUserKey());
					if(cleverUserKeyCache.size() >= USER_KEY_CACHE_MAX){
						cleverUserKeyCache.clear();
					}
					cleverUserKeyCache.put(empId, new CachedUserKey(userKey, userKey.length() > 0 ? USER_KEY_TTL_MS : USER_KEY_EMPTY_TTL_MS));
				} catch (Exception e) {
					logger.error("searchUserByEmpolyeeNo error, EMPID=" + empId, e);
					if(MailSendApprovalManager.isNetworkError(e)){
						return false;
					}
					continue;
				}
			}
			if(userKey.length() > 0){
				personMap.put("Userkey", userKey);
			}
		}
		return true;
	}

	/**
	 * 获取需要在eagleoffice里面取消申请的信息
	 * @param request
	 * @return List
	 */
	public List getNeedCancelApprovalInfo(HttpServletRequest request,String type){
		
		LinkedHashMap paramMap = ObjectBindUtil.getRequestParamData(request);
		// Sửa lỗi cũ: trước đây cắt bỏ ký tự cuối khi chọn >= 2 đơn ("101,102" -> "101,10")
		List<String> applyNoList = new ArrayList<String>();
		String[] paramData = request.getParameterValues(type);
		if(paramData != null){
			for (int i = 0; i < paramData.length; i++) {
				addSplitValues(applyNoList, paramData[i]);
			}
		}
		if(applyNoList.isEmpty()){
			return new ArrayList();
		}
		paramMap.put("APPLY_NO_LIST", applyNoList);

		List resultList = this.sendEmailDao.getNeedCancelApprovalInfo(paramMap);

		return resultList;
	}

	/**
	 * Tách chuỗi theo dấu phẩy, bỏ dấu nháy/khoảng trắng, thêm vào list (không trùng).
	 */
	private static void addSplitValues(List<String> target, Object value){
		if(value == null){
			return;
		}
		for(String s : value.toString().split(",")){
			String v = s.replace("'", "").trim();
			if(v.length() > 0 && !target.contains(v)){
				target.add(v);
			}
		}
	}
	
	/**
	 * 同步eagleoffice中审批信息的状态（HAE）
	 * @param request
	 * @return List
	 */
	public void synchronizationApprovalStatus(){
		System.setProperty("https.protocols", "TLSv1.2");

		List approvalList = this.sendEmailDao.getSynchronizationApprovalList();
		if(approvalList == null || approvalList.isEmpty()){
			return;
		}

		// Map MISDOCID(Clever) -> đơn trong HR, để khớp O(1) thay vì lặp lồng nhau
		Map<String, Map> approvalByMisDocId = new LinkedHashMap<String, Map>();
		MisKey[] misKeys = new MisKey[approvalList.size()];
		for(int i = 0;i<approvalList.size();i++){
			Map approvalMap = (Map) approvalList.get(i);
			String misDocId = MIS_DOC_ID_PREFIX + StringUtil.checkNull(approvalMap.get("MISDOCID"));
			MisKey misKey = new MisKey();
			misKey.setMisDocId(misDocId);
			misKeys[i] = misKey;
			approvalByMisDocId.put(misDocId, approvalMap);
		}

		ApprovalDocumentStatus[] appDocStus = this.mailSendApprovalManager.getMailApprovalInfo(misKeys);
		if(appDocStus == null){
			return;
		}

		for(int i=0;i<appDocStus.length;i++){
			ApprovalDocumentStatus docStatus = appDocStus[i];
			// Web service lỗi / không bật flag -> phần tử null hoặc rỗng, bỏ qua đơn này
			if(docStatus == null || docStatus.getMisDocId() == null){
				continue;
			}
			Map approvalMap = approvalByMisDocId.get(docStatus.getMisDocId());
			// status 4: bỏ qua (giữ nguyên logic cũ)
			if(approvalMap == null || docStatus.getStatus() == 4){
				continue;
			}
			// Mỗi đơn xử lý độc lập, 1 đơn lỗi không làm dừng cả job
			try {
				this.syncApprovalByApply(approvalMap, docStatus.getSignerInfos());
			} catch (Exception e) {
				logger.error("synchronizationApprovalStatus error, APPLY_NO=" + approvalMap.get("APPLY_NO"), e);
			}
		}
	}

	/**
	 * Đồng bộ trạng thái phê duyệt của 1 đơn từ Clever vào SY_AFFIRM_EMAIL
	 * @param approvalMap đơn trong HR (từ getSynchronizationApprovalList)
	 * @param signerInfos danh sách người duyệt trả về từ Clever
	 */
	private void syncApprovalByApply(Map approvalMap, SignerInfo[] signerInfos) throws Exception {
		if(signerInfos == null || signerInfos.length == 0){
			return;
		}
		String applyNo = StringUtil.checkNull(approvalMap.get("APPLY_NO"));

		Map queryMap = new LinkedHashMap();
		queryMap.put("APPLY_NO", applyNo);
		// Query đã lọc AFFIRM_FLAG = 0 và sắp xếp theo AFFIRM_LEVEL tăng dần
		List affirmList = this.sendEmailDao.getAffirmListByApplyNo(queryMap);
		if(affirmList == null || affirmList.isEmpty()){
			return;
		}

		// Gửi mail cho security 1 lần/đơn khi cấp 2 còn chờ duyệt và TIME_FLAG = 1
		if("1".equals(StringUtil.checkNull(approvalMap.get("TIME_FLAG")))){
			for(int k=0;k<affirmList.size();k++){
				Map affirmMap = (Map) affirmList.get(k);
				if("2".equals(StringUtil.checkNull(affirmMap.get("AFFIRM_LEVEL")))){
					this.sendAttendanceEmail(approvalMap);
					this.sendEmailDao.updateAttendace(approvalMap);
					break;
				}
			}
		}

		for(int k=0;k<affirmList.size();k++){
			Map affirmMap = (Map) affirmList.get(k);
			if(!"1".equals(StringUtil.checkNull(affirmMap.get("AFFIRM_TYPE")))){
				continue;
			}
			SignerInfo signer = this.findSigner(affirmMap, signerInfos);
			// Không tìm thấy hoặc người duyệt chưa xử lý (status 0) trên Clever
			if(signer == null || signer.getStatus() == 0){
				continue;
			}

			LinkedHashMap paramMap = new LinkedHashMap();
			paramMap.put("APPLY_NO", applyNo);
			paramMap.put("APPLY_TYPE", StringUtil.checkNull(affirmMap.get("APPLY_TYPE")));
			paramMap.put("APPLY_FLAG", StringUtil.checkNull(affirmMap.get("APPLY_FLAG")));
			paramMap.put("AFFIRM_FLAG", StringUtil.checkNull(signer.getStatus()));
			paramMap.put("AFFIRM_CONTENT", StringUtil.checkNull(signer.getComment()));
			paramMap.put("adminID", "");
			paramMap.put("adminIP", "hanwha.eagleoffice");
			paramMap.put("AFFIRM_LEVEL", StringUtil.checkNull(affirmMap.get("AFFIRM_LEVEL")));
			this.infoApplyDao.executePro(paramMap, "PR_AFFIRM_EXECUTE");
			logger.info("synchronizationApprovalStatus APPLY_NO=" + applyNo
					+ ", AFFIRM_LEVEL=" + paramMap.get("AFFIRM_LEVEL")
					+ ", AFFIRM_FLAG=" + paramMap.get("AFFIRM_FLAG")
					+ ", message=" + paramMap.get("message"));
		}
	}

	/**
	 * Tìm signer trên Clever tương ứng với 1 dòng affirm trong HR.
	 * Ưu tiên khớp theo email; chỉ fallback theo sequence (AFFIRM_LEVEL) khi
	 * không có signer nào khớp email và sequence đó là duy nhất (tránh nhầm khi duyệt song song).
	 */
	private SignerInfo findSigner(Map affirmMap, SignerInfo[] signerInfos){
		String email = StringUtil.checkNull(affirmMap.get("EMAIL")).trim();
		if(email.length() > 0){
			for(int a=0;a<signerInfos.length;a++){
				if(signerInfos[a] != null && email.equalsIgnoreCase(StringUtil.checkNull(signerInfos[a].getEmailAddr()).trim())){
					return signerInfos[a];
				}
			}
		}

		String level = StringUtil.checkNull(affirmMap.get("AFFIRM_LEVEL"));
		SignerInfo matched = null;
		for(int a=0;a<signerInfos.length;a++){
			if(signerInfos[a] != null && level.equals(String.valueOf(signerInfos[a].getSequence()))){
				if(matched != null){
					return null; // nhiều signer cùng sequence -> không xác định được
				}
				matched = signerInfos[a];
			}
		}
		return matched;
	}
	
	/**
	 * 获取需要在eagleoffice里面取消申请的信息(hr system审批结束的信息)
	 * @param request 
	 * @param String
	 * @return List
	 */
	public List getNeedCancelApprovaledInfo(HttpServletRequest request,String type){
		
		List resultList;
		LinkedHashMap paramMap = ObjectBindUtil.getRequestParamData(request, "seach_");
		String jsonString;
		List<LinkedHashMap<String, Object>> dataList = new ArrayList();
		if(!"only".equals(type)){
			jsonString = request.getParameter("jsonData") ;
			dataList = ObjectBindUtil.getRequestJsonData(jsonString) ;
		}
		// Bind bằng danh sách (iterate) thay cho $APPLY_NOS$/$BATCH_NOS$;
		// sửa lỗi cũ cắt bỏ ký tự cuối khi có >= 2 phần tử.
		List<String> valueList = new ArrayList<String>();
		if("only".equals(type)){
			addSplitValues(valueList, paramMap.get("APPLY_NO"));
		}else{
			String key = "single".equals(type) ? "APPLY_NO" : "BATCH_NO";
			if(dataList != null){
				for(int i = 0;i<dataList.size();i++){
					Map tempMap = (Map)dataList.get(i);
					addSplitValues(valueList, tempMap == null ? null : tempMap.get(key));
				}
			}
		}
		if(valueList.isEmpty()){
			return new ArrayList();
		}
		if("only".equals(type) || "single".equals(type)){
			paramMap.put("APPLY_NO_LIST", valueList);
		}else{
			paramMap.put("BATCH_NO_LIST", valueList);
		}
		resultList = this.sendEmailDao.getNeedCancelApprovaledInfo(paramMap,type);
		
		return resultList;
	}
	
	public void sendAttendanceEmail(Map mapParameter){
		boolean flag = true;

			//String studentEmail = eduTrainDao.queryStudents(mapParameter, "queryStudents");
			Map map = new LinkedHashMap();//(Map) eduTrainDao.planManagerInfo(mapParameter);
			//map.put("EMAIL", "ait.vn@hanwha.com");
			map.put("EMAIL", "hae.security@hanwha.com");
			
			//map.put("EMAIL_TITLE", "Approve Info【YHR】Date：");
			map.put("EMAIL_TITLE", "Thông báo xin nghỉ phép");
			//封装模板信息
			String template = MailManager.readTemplate("approvalInfo");
			Map replaceMap = new LinkedHashMap();
			mapParameter.put("APPLY_NO", mapParameter.get("APPLY_NO"));
			List applyList= this.sendEmailDao.getSendDataInfoList(mapParameter, "getApplyLeaveData");
			for(int i=0;i<applyList.size();i++){
				StringBuffer tempContent = new StringBuffer();
				StringBuffer infoContent = new StringBuffer();
				Map applyMap = (Map) applyList.get(i);
			infoContent.append("<tr>");
			infoContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("LOCAL_NAME")) + "</td>");
			infoContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("EMPID")) + "</td>");
			infoContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("DEPT_NAME")) + "</td>");
			infoContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("POSITION_NAME")) + "</td>");
			infoContent.append("</tr>");
			tempContent.append("<tr>");
			tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("APPLY_TYPE_NAME_KO"))
																					 +" / "+ StringUtil.checkNull(applyMap.get("APPLY_TYPE_NAME_VI")) +"</td>");
			tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("FROM_TIME")) + "</td>");
			tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("TO_TIME")) + "</td>");
			tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("APPLY_LENGTH")) + "</td>");
			tempContent.append("<td class=\"td_type\" style=\"text-align: center\">" + StringUtil.checkNull(applyMap.get("REMARK")) + "</td>");
			tempContent.append("</tr>");
			replaceMap.put("APPLY_PERSON_INFO", infoContent);
			replaceMap.put("APPAL_ATT_INFO", tempContent);
			map.put("EMAIL_CONTENT", MailManager.composeTemplateByParam(template, replaceMap));

			flag = mailManger.sendmail(map);
			}

	}
}
