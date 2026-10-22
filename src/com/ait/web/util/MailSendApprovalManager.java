package com.ait.web.util;
//<!-- 2018/07 Start EagleOffice 连接HR System -->
import hanwha.neo.branch.common.sso.service.NeoSloWsProxy;
import hanwha.neo.branch.ss.approval.axisws.ApprovalServiceProxy;
import hanwha.neo.branch.ss.approval.vo.ApprovalDocument;
import hanwha.neo.branch.ss.approval.vo.ApprovalDocumentStatus;
import hanwha.neo.branch.ss.approval.vo.CancelApprovalDocument;
import hanwha.neo.branch.ss.approval.vo.MisKey;
import hanwha.neo.branch.ss.approval.vo.ReceiverInfo;
import hanwha.neo.branch.ss.approval.vo.SignerInfo;
import hanwha.neo.branch.ss.approval.vo.WsApAttachFile;
import hanwha.neo.branch.ss.common.vo.WsException;
import hanwha.neo.branch.ss.org.service.NeoOrgWsProxy;

import java.io.File;
import java.rmi.RemoteException;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;


import javax.activation.FileDataSource;
import javax.servlet.http.HttpServletRequest;

import org.apache.commons.configuration.PropertiesConfiguration;
import org.apache.commons.mail.HtmlEmail;
import org.apache.axis.AxisProperties;
import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import com.ait.sys.dao.SendEmailDao;
import com.ait.sys.service.SendEmailSer;

/**
 * 审批信息邮箱发送
 * @author lipeng
 *
 */
@Service
public class MailSendApprovalManager {
	
	private static final Logger logger = Logger.getLogger(MailSendApprovalManager.class);
	// ================= [Thầy Thủy] BẮT ĐẦU CẤU HÌNH TẠI ĐÂY =================
    // Khối static này sẽ chạy đầu tiên khi Server khởi động Class này
    static {
        try {
            System.out.println("========== [JEUS TLS FIX] Bắt đầu cấu hình TLS 1.2 ==========");
            
            // 1. Cấu hình JVM bắt buộc dùng TLS 1.2
            System.setProperty("https.protocols", "TLSv1.2");
            System.setProperty("jdk.tls.client.protocols", "TLSv1.2");

            // 2. Ép Axis sử dụng Class Factory tùy chỉnh
            // LƯU Ý: Đảm bảo bạn đã tạo file TLS12SocketFactory.java ở package com.ait.web.util
            String factoryClass = "com.ait.web.util.TLS12SocketFactory"; 
            
            // Cấu hình vào System Property
            System.setProperty("axis.socketSecureFactory", factoryClass);
            
            // Cấu hình trực tiếp vào AxisProperties (Quan trọng)
            org.apache.axis.AxisProperties.setProperty("axis.socketSecureFactory", factoryClass);
            
            System.out.println("========== [JEUS TLS FIX] Đã đăng ký thành công: " + factoryClass + " ==========");
        } catch (Exception e) {
            System.err.println("========== [JEUS TLS FIX] Lỗi cấu hình TLS: " + e.getMessage());
            e.printStackTrace();
        }
    }
    // ================= [Thầy Thủy] KẾT THÚC CẤU HÌNH =================
	private HtmlEmail mailSender;
			
	private String PASS = "通过";
	
	private String REJECT = "否决";
	
	/**
	 * 是否验证
	 * 	1：发送
	 *  0：不发送
	 */
    //@Value("${approval.send.flag}")
	private String APPROVAL_SEND_FLAG = "1";
	

    /**
     * approval web service url
     */
    //@Value("${approval.webservice.url}")
	//http://ci.eagleoffice.co.kr/api/services/ApprovalService
	//EagleOffice:  http://hanwha.eagleoffice.co.kr/api/services/ApprovalService
	//Circle: http://ep.circle.hanwha.com/api/axis/services/ApprovalService
    private String APPROVAL_WEBSERVICE_URL = "https://ep.cleverse.hanwha.com/soap/approval/axis/services/ApprovalService";
    
    /**
     * org web service url
     */
    //@Value("${org.webservice.url}")
    //http://ci.eagleoffice.co.kr/api/ss/org/service/NeoOrgWs
    //http://ep.circle.hanwha.com/api/ss/org?wsdl
    //https://ep.cleverse.hanwha.com/soap/org/neoOrgWs?wsdl
    private String ORG_WEBSERVICE_URL = "https://ep.cleverse.hanwha.com/soap/org/neoOrgWs?type=501";
    
    /**
     * slo web service url
     */
    //@Value("${slo.webservice.url}")
    //http://ci.eagleoffice.co.kr/api/ss/neoslo
    //http://ep.circle.hanwha.com/api/ss/neoslo
    private String SLO_WEBSERVICE_URL = "https://ep.cleverse.hanwha.com/soap/auth/neoslo";
    
    @Autowired
    private SendEmailSer sendEmailSer;
    @Autowired
    private SendEmailDao sendEmailDao;
	
	/**
	 *  获取需要发送待审批信息的审批者，发送到eagleoffice
	 * @param request
	 * @param response
	 * @return boolean
	 */
	public boolean sendAffirmInfoEmailApproval(HttpServletRequest request){
		return this.sendAffirmInfoEmailApproval(request, null, false);
	}

	/**
	 *  Chỉ đồng bộ các đơn có APPLY_NO nằm trong applyNos (phân tách bằng dấu phẩy).
	 *  applyNos rỗng/null -> không gửi gì, tránh đồng bộ nhầm dữ liệu lịch sử.
	 * @param request
	 * @param applyNos
	 * @return boolean
	 */
	public boolean sendAffirmInfoEmailApproval(HttpServletRequest request, String applyNos){
		return this.sendAffirmInfoEmailApproval(request, applyNos, true);
	}

	@SuppressWarnings("unchecked")
	private boolean sendAffirmInfoEmailApproval(HttpServletRequest request, String applyNos, boolean filterByApplyNo){
		boolean resultBool = false;
		Set<String> applyNoSet = null;
		if(filterByApplyNo){
			applyNoSet = new HashSet<String>();
			if(applyNos != null){
				for(String no : applyNos.split(",")){
					String trimmed = no.replace("'", "").trim();
					if(trimmed.length() > 0){
						applyNoSet.add(trimmed);
					}
				}
			}
			if(applyNoSet.isEmpty()){
				return resultBool;
			}
		}
		// 1. Cấu hình JVM (Vẫn giữ để đảm bảo các thư viện khác nếu có dùng thì hiểu)
		System.setProperty("https.protocols", "TLSv1.2");
		System.setProperty("jdk.tls.client.protocols", "TLSv1.2");

		// 2. Đăng ký Factory Mới (Dùng AxisProperties sẽ chắc chắn hơn System.setProperty)
        // LƯU Ý: Phải điền chính xác [Package].[Tên Class] bạn vừa tạo ở Bước 1
        String factoryClass = "com.ait.web.util.TLS12SocketFactory"; 
        AxisProperties.setProperty("axis.socketSecureFactory", factoryClass);
        
        System.out.println("DEBUG: Đã đăng ký TLS12SocketFactory: " + factoryClass);
		if("1".equals(APPROVAL_SEND_FLAG)){
			List sendList = sendEmailSer.getAffirmInfoEmailApproval(request);
			if(sendList != null){
				for(int i=0;i<sendList.size();i++){
					Map approvalMap = (Map) sendList.get(i);
					if(applyNoSet != null && !applyNoSet.contains(StringUtil.checkNull(approvalMap.get("APPLY_NO")).trim())){
						continue;
					}
					List approverList = (List) approvalMap.get("affirmList");
					List receiverList = (List) approvalMap.get("receiverList");
					List fileList = (List) approvalMap.get("fileList");
					String title = (String) approvalMap.get("TITLE");
					String content = (String) approvalMap.get("content");
					String misDocId = (String) approvalMap.get("MISDOCID");
					boolean sendResult = this.sendApproval(title, content,misDocId, approverList,receiverList,fileList);
					if(sendResult){
						Map paramMap = new LinkedHashMap();
						paramMap.put("APPLY_NO", StringUtil.checkNull(approvalMap.get("APPLY_NO")));
						this.sendEmailDao.updateApplySendFlag(paramMap);
					}
				}
				resultBool = true;
			}
		}
		return resultBool;
	}
	
	/**
	 *  获取需要到eagleoffice取消的待审批信息
	 * @param MisKey[]
	 * @return ApprovalDocumentStatus[]
	 */
	@SuppressWarnings("unchecked")
	public ApprovalDocumentStatus[] getMailApprovalInfo(MisKey[] misKeys){
		
		ApprovalDocumentStatus[] appDocStus = new ApprovalDocumentStatus[misKeys == null ? 0:misKeys.length];
		
		if("1".equals(APPROVAL_SEND_FLAG)){
			for(int i = 0;i < misKeys.length;i++){
				appDocStus[i] = this.getApprovalStatusByMisId(misKeys[i]);
			}
		}
		return appDocStus;
	}
	
	/**
	 *  获取申请的审批状态信息
	 * @param MisKey
	 * @return ApprovalDocumentStatus
	 */
	@SuppressWarnings("unchecked")
	public ApprovalDocumentStatus getApprovalStatusByMisId(MisKey misKey){
		
		ApprovalDocumentStatus appDocStu = new ApprovalDocumentStatus();
		
		ApprovalServiceProxy approvalServiceProxy = this.getApprovalServiceProxy();
		misKey.setSystemId("HAE_VHR");
		
		try {
			appDocStu = approvalServiceProxy.getStatusByMisId(misKey);
		} catch (WsException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		} catch (RemoteException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		
		return appDocStu;
	}
	
	/**
	 *  获取需要到eagleoffice取消的待审批信息
	 * @param request
	 * @param response
	 * @return boolean
	 */
	@SuppressWarnings("unchecked")
	public boolean cancelMailApprovalInfo(HttpServletRequest request,String type){
		boolean resultBool = false;
		if("1".equals(APPROVAL_SEND_FLAG)){
			List cacelList = sendEmailSer.getNeedCancelApprovalInfo(request,type);
			if(cacelList != null){
				for(int i=0;i<cacelList.size();i++){
					Map cancelMap = (Map) cacelList.get(i);
					String misDocId = (String) cancelMap.get("MISDOCID");
					String comment = " ";//(String) cancelMap.get("REMARK")
					this.cancelApproval(misDocId, comment);
				}
				resultBool = true;
			}
		}
		return resultBool;
	}
	
	/**
	 *  获取需要到eagleoffice取消的已审批信息(hr system已审批结束的信息)
	 * @param request
	 * @param response
	 * @return boolean
	 */
	@SuppressWarnings("unchecked")
	public boolean cancelMailApprovaledInfo(HttpServletRequest request,String type){
		boolean resultBool = false;
		if("1".equals(APPROVAL_SEND_FLAG)){
			List cacelList = sendEmailSer.getNeedCancelApprovaledInfo(request,type);
			if(cacelList != null){
				for(int i=0;i<cacelList.size();i++){
					Map cancelMap = (Map) cacelList.get(i);
					String misDocId = (String) cancelMap.get("MISDOCID");
					String comment = "Approval in the HR system has been completed!";
					this.cancelApproval(misDocId, comment);
				}
				resultBool = true;
			}
		}
		return resultBool;
	}
    
	/**
	 * 取消发送到eagleoffice的待审批信息，true:成功;false:失败
	 * @param misDocId	eagleoffice主键标识
	 * @param content	内容
	 * @return result   true(成功)/false(失败)
	 * @throws Exception 
	 */
	@SuppressWarnings("unchecked")
	public boolean cancelApproval(String misDocId,String comment) {
		boolean result = false;
		if("1".equals(APPROVAL_SEND_FLAG)){
			try{
	            String message = "";
				
				ApprovalServiceProxy approvalServiceProxy = this.getApprovalServiceProxy();
				
				CancelApprovalDocument celDoc = new CancelApprovalDocument();
				
				celDoc.setSystemId("HAE_VHR");					//由9位数字、英文组成的系统的固有模式
				celDoc.setMisDocId("HAEVHR_001_" + misDocId);	//由数字、英文组成的 “裁决文件固有的key”
				celDoc.setComment(comment);
				
				message = approvalServiceProxy.cancelApproval(celDoc);
				
				result = true;
			} catch(Exception e){
				logger.error("取消申请操作异常:",e);
				e.printStackTrace();
				result = false;
			}
		}
		return result;
	}
	
	/**
	 * 发送审批信息到eagleoffice，true:成功;false:失败
	 * @param title		标题
	 * @param content	内容
	 * @param address	收件人地址
	 * @return result   true(成功)/false(失败)
	 * @throws Exception 
	 */
	@SuppressWarnings("unchecked")
	public boolean sendApproval(String title,String content,String misDocId,List approverList,List receiverList,List fileList) {
		boolean result = false;
		try{
            String message = "";
			
			ApprovalServiceProxy approvalServiceProxy = this.getApprovalServiceProxy();
			
			ApprovalDocument apprDoc =	new ApprovalDocument();
			apprDoc.setTitle(title);         //裁决题目
			apprDoc.setBodyContent(content);					 //裁决正文
			apprDoc.setBodyContentType(1);					 //正文类型( 1 : html, 2 : mht, default : 1 ）
			apprDoc.setMisDocId("HAEVHR_001_"+misDocId);     //由数字、英文组成的 “裁决文件固有的key”
			apprDoc.setSystemId("HAE_VHR");                  //由9位数字、英文组成的系统的固有模式
			apprDoc.setCompanyId("D11");					 //公司ID   COMPCD：D11   CORPCD：EB08
			apprDoc.setFlowCase("customized");               //审批流程类型  customized定制的必须传入signerInfos参数
			
			SignerInfo signerInfo;
			SignerInfo[] signerInfos = new SignerInfo[approverList == null ? 0:approverList.size()];
			ReceiverInfo receiverInfo;
			ReceiverInfo[] receiverInfos = new ReceiverInfo[receiverList == null ? 0:receiverList.size()];
			if(approverList != null){
				for(int i=0;i<approverList.size();i++){
					Map approvalMap = (Map) approverList.get(i);
						signerInfo = new SignerInfo();
						signerInfo.setAssignType(Integer.parseInt(approvalMap.get("ASSIGN_TYPE").toString()));	//审批者审批类型 0:기안提案, 1:결재裁决, 2:협조결재裁决协助, 9:결재참조参照裁决 
						//hms 2019/10 AFFIRM_LEVEL_FORMAT
						signerInfo.setSequence(Integer.parseInt(approvalMap.get("AFFIRM_LEVEL").toString()));	//裁决顺序 （如果是并列的情况，一定要有相同的顺序，而上级的裁决必须要达到0，裁决及协助的顺序必须是第一的） 
						signerInfo.setUserkey((String)approvalMap.get("Userkey"));								//审批者userKey 如果不是..UseUserId方法   必须填写
						signerInfo.setUserId("");                        										//审批者userID	 如果是..UseUserId方法   必须填写
						signerInfo.setDelegeted(false);															//是否批准者代理
						signerInfo.setNotRemovable(true);														//不能在裁决程序上删除
						signerInfo.setNotEditable(true);														//是否不可能修正裁决程序上的“参与者”形态
						signerInfos[i] = signerInfo;
				}
			}
			if(receiverList != null){
				for(int i=0;i<receiverList.size();i++){
					Map receiverMap = (Map) receiverList.get(i);
						receiverInfo = new ReceiverInfo();
						receiverInfo.setRoleType(receiverMap.get("RECEIVER_TYPE").toString());					//通知者类型 referer:通告, receiver:接收
						receiverInfo.setReceiverKey((String)receiverMap.get("Userkey"));						//通知者userKey 如果不是..UseUserId方法   必须填写
						receiverInfo.setReceiverId("");															//通知者userID	 如果是..UseUserId方法   必须填写
						receiverInfos[i] = receiverInfo;
				}
			}
            
			apprDoc.setSignerInfos(signerInfos);
			apprDoc.setReceiverInfos(receiverInfos);
			
			/*附件添加*/
			WsApAttachFile file;
			WsApAttachFile[] attachFiles = new WsApAttachFile[fileList == null ? 0:fileList.size()];
			if(fileList != null){
				for(int i=0;i<fileList.size();i++){
					Map fileMap = (Map) fileList.get(i);
					file = new WsApAttachFile();
					file.setFileName((String)fileMap.get("FILE_NAME"));
					file.setSeqID(i);
					File uploadFile = new File((String)fileMap.get("FILE_URL"));
					FileDataSource fds = new FileDataSource(uploadFile);
					javax.activation.DataHandler dh = new javax.activation.DataHandler(fds);
					file.setFileInfo(dh);
					file.setFileSize(uploadFile.length()+"");
					attachFiles[i] = file;
				}
				
			}
			apprDoc.setAttachfiles(attachFiles);             
			/*********/
			message = approvalServiceProxy.submitApproval(apprDoc);
			result = true;
		} catch(Exception e){
			logger.error("审批邮件发送异常:",e);
			e.printStackTrace();
			result = false;
		}
		return result;
	}
	
	/**
	 * 获取eagleoffice发送审批信息的代理
	 * @return result   ApprovalServiceProxy
	 * @throws Exception 
	 */
	public ApprovalServiceProxy getApprovalServiceProxy() {
		
		String END_POINT_URL = APPROVAL_WEBSERVICE_URL;
		ApprovalServiceProxy approvalServiceProxy = new ApprovalServiceProxy();
		approvalServiceProxy.setEndpoint(END_POINT_URL);
		
		return approvalServiceProxy;
	}
	
	/**
	 * 获取eagleoffice的组织查询代理
	 * @return result   NeoOrgWsProxy
	 * @throws Exception 
	 */
	public NeoOrgWsProxy getNeoOrgWsProxy() {
		
		String END_POINT_URL = ORG_WEBSERVICE_URL;
		NeoOrgWsProxy neoOrgWsProxy = new NeoOrgWsProxy();
		neoOrgWsProxy.setEndpoint(END_POINT_URL);
		
		return neoOrgWsProxy;
	}
	
	/**
	 * 获取eagleoffice的slo登陆代理
	 * @return result   NeoSloWsProxy
	 * @throws Exception 
	 */
	public NeoSloWsProxy getNeoSloWsProxy() {
		
		String END_POINT_URL = SLO_WEBSERVICE_URL;
		NeoSloWsProxy neoSloWsProxy = new NeoSloWsProxy();
		neoSloWsProxy.setEndpoint(END_POINT_URL);
		
		return neoSloWsProxy;
	}
	
}
