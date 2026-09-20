<%@ page contentType="text/html; charset=UTF-8" language="java" errorPage="" %>
<%@ include file="/WEB-INF/view/inc/initTaglibs.jsp"%>
<jsp:useBean id="pdcNow" class="java.util.Date" />
<style type="text/css">
.pdcPage { max-width:720px; margin:0 auto; background:#fff; padding:20px 26px; }
.pdcPage h2 { text-align:center; font-size:16px; margin:0 0 14px 0; }
.pdcPage h4 { font-size:12.5px; font-weight:bold; margin:12px 0 5px 0; color:#111; }
.pdcPage ul { margin:0 0 6px 18px; padding:0; }
.pdcPage ul li { margin:3px 0; line-height: 18px;}
.pdcPage p { margin:6px 0; line-height:1.6; font-size:12.5px; color:#222; }
.pdcHeader { margin-bottom:10px; font-size:12.5px; }
.pdcHeader .pdcField { margin:3px 0; }
.pdcCheckboxLine { margin-top:10px; }
.pdcCheckboxLine label { font-weight:normal; cursor:pointer; }
.pdcCheckboxLine input[type=radio] { vertical-align:middle; margin-right:2px; cursor:pointer; }
.pdcSign { margin-top:22px; text-align:right; font-size:12.5px; }
.pdcSign > div { margin:2px 0; }
.pdcSignRole { font-weight:bold; margin-top:6px !important; }
@media print {
	@page { size: A4; margin:20mm; }
	.formBar { display:none; }
	.pageContent { overflow:visible !important; height:auto !important; }
	.pdcPage { max-width:none; padding:0; }
}
</style>
<script type="text/javascript">
var pdcLang = '${LoginUser.language}';
function personalDataConfirmAgree(){
	var pdcChoice = $("input[name='pdcAgreeChoice']:checked").val();
	if(!pdcChoice){
		alertMsg.error(pdcLang == 'vi' ? "Vui lòng chọn \"Có\" hoặc \"Không\" trước khi bấm Đồng ý" : "\"동의함\" 또는 \"동의하지 않음\"을 선택해 주세요");
		return false;
	}
	if(pdcChoice == "no"){
		location.href = "/login/out";
		return false;
	}
	$.ajax({
		type: 'POST',
		url: '/login/updatePersonalDataConfirm',
		cache: false,
		success: function(data){
			if(data == "1"){
				location.reload();
			}
		},
		error: DWZ.ajaxError
	});
	return false;
}
function personalDataConfirmCancel(){
	location.href = "/login/out";
	return false;
}
</script>
<div class="pageContent" layoutH="10">
<div class="pdcPage">
<c:choose>
<c:when test="${LoginUser.language eq 'vi'}">
	<h2>PHIẾU ĐỒNG Ý XỬ LÝ DỮ LIỆU CÁ NHÂN</h2>

	<div class="pdcHeader">
		<div class="pdcField"><b>Họ và tên:</b> ${LoginUser.localName}</div>
		<div class="pdcField"><b>ID:</b> ${LoginUser.empID}</div>
		<div class="pdcField"><b>Chức vụ:</b> ${LoginUser.positionNoName}</div>
		<div class="pdcField"><b>Team:</b> ${LoginUser.team}, <b>Part:</b> ${LoginUser.part}, <b>Cell:</b> ${LoginUser.cell}</div>
	</div>

	<p>Nhằm tuân thủ các quy định pháp luật về bảo vệ dữ liệu cá nhân, đồng thời xác lập cơ sở pháp lý để Công ty thực hiện công tác quản lý nhân sự, bảo đảm các quyền lợi cho Người lao động, Tôi tự nguyện cung cấp và cho phép Công ty xử lý dữ liệu cá nhân của tôi theo các nội dung sau:</p>

	<h4>1. Loại dữ liệu cá nhân được xử lý</h4>
	<ul>
		<li> - Dữ liệu cá nhân cơ bản: Họ và tên, ngày tháng năm sinh, giới tính, số điện thoại, địa chỉ email, địa chỉ liên hệ, hình ảnh cá nhân, thông tin CMND/CCCD/Hộ chiếu...</li>
		<li> - Dữ liệu cá nhân nhạy cảm (nếu có): Hình ảnh thẻ căn cước, thông tin sức khỏe (nếu có yêu cầu)...</li>
	</ul>

	<h4>2. Phương thức xử lý dữ liệu:</h4>
	<p>Dữ liệu cá nhân có thể được thu thập, phân tích, lưu trữ, mã hóa, cung cấp, chuyển giao, hoặc các hành động khác có liên quan theo quy định pháp luật.</p>

	<h4>3. Mục đích xử lý dữ liệu cá nhân</h4>
	<ul>
		<li> - Quản lý quan hệ lao động, thực hiện hợp đồng, đánh giá hiệu suất</li>
		<li> - Kê khai, tham gia bảo hiểm xã hội (BHXH)</li>
		<li> - Mở tài khoản, chi trả lương qua ngân hàng</li>
		<li> - Đăng ký mã số thuế TNCN, người phụ thuộc</li>
		<li> - Tham gia bảo hiểm nhóm Hanwha Life và quản lý các chế độ ốm đau, thai sản, tai nạn lao động, khám sức khỏe định kỳ</li>
		<li> - Đào tạo nâng cao trình độ chuyên môn, đào tạo cấp các loại chứng chỉ theo yêu cầu của pháp luật</li>
		<li> - Tuân thủ quy định pháp luật như: phục vụ thanh tra, kiểm tra và báo cáo cơ quan nhà nước</li>
		<li> - Liên hệ khẩn cấp, truyền thông nội bộ</li>
		<li> - Cấp, quản trị tài khoản truy cập hệ thống Groupware/Mail/ERP/MES</li>
		<li> - Chia sẻ, chuyển dữ liệu cho công ty mẹ tại Hàn Quốc nhằm phục vụ quản trị trong tập đoàn</li>
	</ul>
	<p class="pdcCheckboxLine">
		<b>Tôi đồng ý với điều khoản nêu trên</b>
		&nbsp;&nbsp;<label><input type="radio" name="pdcAgreeChoice" value="yes"> Có</label>
		&nbsp;&nbsp;<label><input type="radio" name="pdcAgreeChoice" value="no"> Không</label>
	</p>

	<h4>4. Thời gian bắt đầu và kết thúc xử lý dữ liệu</h4>
	<ul>
		<li> - Thời gian bắt đầu: Kể từ ngày tôi ký xác nhận vào Giấy đồng ý này.</li>
		<li> - Thời gian kết thúc: Cho đến khi Hợp đồng lao động chấm dứt và Công ty đã hoàn tất toàn bộ các nghĩa vụ pháp lý, lưu trữ hồ sơ theo quy định của pháp luật (Thuế, BHXH, Lưu trữ quốc gia), trừ trường hợp có yêu cầu khác của cơ quan nhà nước.</li>
	</ul>

	<h4>5. Quyền và nghĩa vụ của Người lao động</h4>
	<ul>
		<li> - Quyền hạn: Tôi có quyền được biết, truy cập, chỉnh sửa, yêu cầu xóa dữ liệu, hạn chế hoặc phản đối xử lý dữ liệu, rút lại sự đồng ý (bằng văn bản) và các quyền khác quy định tại Nghị định 356/2025/NĐ-CP.</li>
		<li> - Lưu ý về rút lại sự đồng ý: Tôi hiểu rằng việc rút lại sự đồng ý không làm ảnh hưởng đến tính hợp pháp của việc xử lý dữ liệu đã thực hiện trước đó, và Công ty vẫn có quyền tiếp tục xử lý các dữ liệu bắt buộc theo quy định của pháp luật về lao động, thuế, bảo hiểm và các bộ luật có liên quan khác.</li>
		<li> - Nghĩa vụ: Tôi cam kết cung cấp thông tin/dữ liệu chính xác, trung thực và thông báo kịp thời cho Công ty khi có sự thay đổi.</li>
	</ul>

	<p>Tôi xác nhận đã đọc, hiểu rõ và đầy đủ toàn bộ nội dung của Biểu mẫu này. Tôi tự nguyện đưa ra sự đồng ý đối với các nội dung đã tích chọn ở trên.</p>

	<div class="pdcSign">
		<div><i><fmt:formatDate value="${pdcNow}" pattern="'Hà Nội, ngày' dd 'tháng' MM 'năm' yyyy"/></i></div>
		<div class="pdcSignRole">Chủ thể dữ liệu cá nhân</div>
		<div><i>(Ký, ghi rõ họ tên)</i></div>
		<div><b>${LoginUser.localName}</b></div>
	</div>

	<div class="formBar">
		<ul>
			<li>
				<div class="buttonActive">
					<div class="buttonContent">
						<button type="button" onclick="return personalDataConfirmAgree();">Đồng ý</button>
					</div>
				</div>
			</li>
			<li>
				<div class="button">
					<div class="buttonContent">
						<button type="button" onclick="return personalDataConfirmCancel();">Hủy</button>
					</div>
				</div>
			</li>
		</ul>
	</div>
</c:when>
<c:otherwise>
	<h2>개인정보 처리 동의서</h2>

	<div class="pdcHeader">
		<div class="pdcField"><b>성명:</b> ${LoginUser.localName}</div>
		<div class="pdcField"><b>사번 (ID):</b> ${LoginUser.empID}</div>
		<div class="pdcField"><b>직급:</b> ${LoginUser.positionNoName}</div>
		<div class="pdcField"><b>팀 (Team):</b> ${LoginUser.team}, <b>파트 (Part):</b> ${LoginUser.part}, <b>셀 (Cell):</b> ${LoginUser.cell}</div>
	</div>

	<p>본인은 개인정보 보호 관련 법령을 준수하고, 회사의 인사 관리 업무 수행 및 근로자의 권익 보장을 위한 법적 근거를 마련하기 위해, 다음과 같은 내용으로 본인의 개인정보를 회사에 자발적으로 제공하고 처리를 동의합니다.</p>

	<h4>1. 처리하는 개인정보의 항목</h4>
	<ul>
		<li> - 일반 개인정보: 성명, 생년월일, 성별, 전화번호, 이메일 주소, 연락처 주소, 증명사진/인물사진, 주민등록증/여권 정보 등</li>
		<li> - 민감정보 (해당하는 경우): 주민등록증 사본 이미지, 건강 정보 (요구되는 경우에 한함) 등</li>
	</ul>

	<h4>2. 개인정보의 처리 방법</h4>
	<p>개인정보는 관련 법령에 따라 수집, 분석, 저장, 암호화, 제공, 이전 또는 기타 관련 행위의 방식으로 처리될 수 있습니다.</p>

	<h4>3. 개인정보의 처리 목적</h4>
	<ul>
		<li> - 근로관계 관리, 근로계약 이행, 인사고과 및 성과 평가</li>
		<li> - 사회보험 신고 및 가입</li>
		<li> - 급여 계좌 개설 및 급여 지급</li>
		<li> - 개인소득세 세원 등록 및 부양가족 등록</li>
		<li> - 한화생명 단체보험 가입, 출산·육아휴직, 산업재해, 정기 건강검진 등 복리후생 관리</li>
		<li> - 전문성 향상을 위한 교육 및 법정 의무 교육/자격증 취득 지원</li>
		<li> - 법적 의무 준수 (Government inspection, 감사 대응, 행정기관 보고 등)</li>
		<li> - 비상 연락망 구축 및 사내 커뮤니케이션</li>
		<li> - 그룹웨어 (Groupware), 이메일, ERP, MES 등 사내 시스템 계정 발급 및 관리</li>
		<li> - 그룹사 경영 관리를 위한 한국 본사로의 데이터 공유 및 국외 이전</li>
	</ul>
	<p class="pdcCheckboxLine">
		<b>본인은 위 조항에 동의합니다.</b>
		&nbsp;&nbsp;<label><input type="radio" name="pdcAgreeChoice" value="yes"> 동의함</label>
		&nbsp;&nbsp;<label><input type="radio" name="pdcAgreeChoice" value="no"> 동의하지 않음</label>
	</p>

	<h4>4. 개인정보의 처리 및 보유 기간</h4>
	<ul>
		<li> - 시작일: 본 동의서에 서명한 날부터</li>
		<li> - 종료일: 근로계약이 종료되고 회사가 관련 법령 (세법, 사회보험법, 공공기록물 관리법 등)에 따른 모든 법적 의무 및 서류 보존을 완료할 때까지 (단, 관계 기관의 별도 요청이 있는 경우는 예외로 함)</li>
	</ul>

	<h4>5. 근로자의 권리 및 의무</h4>
	<ul>
		<li> - 권리: 본인은 개인정보 보호법 356/2025/NĐ-CP 의정에 따라 열람, 정정, 삭제 요청, 처리 정지 및 반대, 동의 철회 (서면) 등의 권리를 행사할 수 있습니다.</li>
		<li> - 동의 철회 관련 유의사항: 동의를 철회하더라도 철회 전 이루어진 개인정보 처리의 적법성에는 영향이 없으며, 회사는 노동, 세무, 보험 등 관련 법령에 따라 필수적인 개인정보를 계속 처리할 수 있음을 이해합니다.</li>
		<li> - 의무: 본인은 정확하고 진실된 정보를 제공할 것을 약속하며, 정보 변경 시 회사에 지체 없이 통보해야 합니다.</li>
	</ul>

	<p>본인은 본 동의서의 모든 내용을 충분히 읽고 이해하였으며, 위 선택 항목에 대해 자발적으로 동의합니다.</p>

	<div class="pdcSign">
		<div><i><fmt:formatDate value="${pdcNow}" pattern="yyyy'년' MM'월' dd'일'"/></i></div>
		<div class="pdcSignRole">개인정보 주체 (근로자)</div>
		<div><i>(서명 / 친필 성명)</i></div>
		<div><b>${LoginUser.localName}</b></div>
	</div>

	<div class="formBar">
		<ul>
			<li>
				<div class="buttonActive">
					<div class="buttonContent">
						<button type="button" onclick="return personalDataConfirmAgree();">동의</button>
					</div>
				</div>
			</li>
			<li>
				<div class="button">
					<div class="buttonContent">
						<button type="button" onclick="return personalDataConfirmCancel();">취소</button>
					</div>
				</div>
			</li>
		</ul>
	</div>
</c:otherwise>
</c:choose>
</div>
</div>
