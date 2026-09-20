<%@ page contentType="text/html; charset=UTF-8" language="java" errorPage=""%>
<%@ include file="/WEB-INF/view/inc/initTaglibs.jsp"%>
<html>
<head>
<title>CHR-Hub</title>
<script src="/resources/js/jquery/jquery.all.js" type="text/javascript"></script>
<style type="text/css">
@page { size: A4; margin: 20mm; }
body { margin:0; padding:0; background:#eee; font-family:'Times New Roman', Times, serif; }
.formBar { clear:both; padding:10px; text-align:center; border-bottom:1px solid #ccc; background:#fff; }
.pdcPage { width:170mm; box-sizing:border-box; margin:0 auto; background:#fff; padding:10mm 12mm; }
.pdcPage h2 { text-align:center; font-size:19px; margin:0 0 14px 0; }
.pdcPage h4 { font-size:14px; font-weight:bold; margin:12px 0 5px 0; color:#111; }
.pdcPage ul { margin:0 0 6px 18px; padding:0; list-style: none;}
.pdcPage ul li { margin:3px 0; font-size:14px; line-height:1.6; }
.pdcPage p { margin:6px 0; line-height:1.6; font-size:14px; color:#222; }
.pdcHeader { margin-bottom:10px; font-size:14px; }
.pdcHeader .pdcField { margin:3px 0; }
.pdcCheckboxLine { margin-top:10px; }
.pdcCheckboxLine label { font-weight:normal; }
.pdcCheckboxLine input[type=radio] { vertical-align:middle; margin-right:2px; }
.pdcSign { margin-top:22px; text-align:right; font-size:14px; }
.pdcSign > div { margin:2px 0; }
.pdcSignRole { font-weight:bold; margin-top:6px !important; }
.pdcSignMeta { color:#555; }
.pdcPageWrap { margin:14px auto; page-break-after:always; }
.pdcPageWrap:last-child { page-break-after:auto; }
.pdcSection { page-break-inside:avoid; }
.pdcPageSplit { position:relative; min-height:257mm; }
.pdcPageFooter { position:absolute; left:0; right:0; bottom:6mm; text-align:center; font-size:12px; color:#555; }
@media print {
	.formBar { display:none; }
	body { background:#fff; }
	.pdcPageWrap { margin:0; }
}
</style>
<script type="text/javascript">
function printView(){
	window.print();
}
function mmToPx(mm){
	return mm * 96 / 25.4;
}
function paginatePersonalDataConfirm(){
	// Extra safety margin on top of the footer space: print-engine font metrics can render
	// a couple of px taller than on-screen measurement, so leave headroom to avoid a section
	// silently overflowing onto the next physical page without a matching page number.
	var budget = mmToPx(257) - 28 - 20;
	Array.prototype.forEach.call(document.querySelectorAll('.pdcPageWrap'), function(wrap){
		var page = wrap.querySelector('.pdcPage');
		if(!page || page.offsetHeight <= budget){
			return;
		}
		// Each .pdcSection (heading + its own content) is kept whole - it either fits
		// entirely on the current page or moves entirely to the next one.
		var groups = [[]];
		var used = 0;
		Array.prototype.forEach.call(page.children, function(child){
			var h = child.offsetHeight;
			if(used > 0 && used + h > budget){
				groups.push([]);
				used = 0;
			}
			groups[groups.length - 1].push(child);
			used += h;
		});
		if(groups.length <= 1){
			return;
		}
		var total = groups.length;
		groups.forEach(function(group, idx){
			var newWrap = wrap.cloneNode(false);
			var newPage = page.cloneNode(false);
			newPage.classList.add('pdcPageSplit');
			group.forEach(function(child){ newPage.appendChild(child); });
			var footer = document.createElement('div');
			footer.className = 'pdcPageFooter';
			footer.textContent = (idx + 1) + '/' + total;
			newPage.appendChild(footer);
			newWrap.appendChild(newPage);
			wrap.parentNode.insertBefore(newWrap, wrap);
		});
		wrap.parentNode.removeChild(wrap);
	});
}
document.addEventListener('DOMContentLoaded', paginatePersonalDataConfirm);
</script>
</head>
<body>
<div class="formBar">
	<button type="button" onclick="printView();"><spring:message code="hrm.approve.PRINTING" /></button>
</div>
<c:forEach items="${pList}" var="item" varStatus="status">
<c:set var="pdcDateArr" value="${null}" />
<c:if test="${not empty item.CONFIRM_DATE}">
<c:set var="pdcDateArr" value="${fn:split(fn:split(item.CONFIRM_DATE, ' ')[0], '/')}" />
</c:if>
<div class="pdcPageWrap">
<div class="pdcPage">
	<div class="pdcSection">
	<h2>PHIẾU ĐỒNG Ý XỬ LÝ DỮ LIỆU CÁ NHÂN</h2>

	<div class="pdcHeader">
		<div class="pdcField"><b>Họ và tên:</b> ${item.LOCAL_NAME}</div>
		<div class="pdcField"><b>ID:</b> ${item.EMPID}</div>
		<div class="pdcField"><b>Chức vụ:</b> ${item.POSITION_NAME}</div>
		<div class="pdcField"><b>Team:</b> ${item.TEAM}, <b>Part:</b> ${item.PART}, <b>Cell:</b> ${item.CELL}</div>
	</div>

	<p>Nhằm tuân thủ các quy định pháp luật về bảo vệ dữ liệu cá nhân, đồng thời xác lập cơ sở pháp lý để Công ty thực hiện công tác quản lý nhân sự, bảo đảm các quyền lợi cho Người lao động, Tôi tự nguyện cung cấp và cho phép Công ty xử lý dữ liệu cá nhân của tôi theo các nội dung sau:</p>
	</div>

	<div class="pdcSection">
	<h4>1. Loại dữ liệu cá nhân được xử lý</h4>
	<ul>
		<li> - Dữ liệu cá nhân cơ bản: Họ và tên, ngày tháng năm sinh, giới tính, số điện thoại, địa chỉ email, địa chỉ liên hệ, hình ảnh cá nhân, thông tin CMND/CCCD/Hộ chiếu...</li>
		<li> - Dữ liệu cá nhân nhạy cảm (nếu có): Hình ảnh thẻ căn cước, thông tin sức khỏe (nếu có yêu cầu)...</li>
	</ul>
	</div>

	<div class="pdcSection">
	<h4>2. Phương thức xử lý dữ liệu:</h4>
	<p>Dữ liệu cá nhân có thể được thu thập, phân tích, lưu trữ, mã hóa, cung cấp, chuyển giao, hoặc các hành động khác có liên quan theo quy định pháp luật.</p>
	</div>

	<div class="pdcSection">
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
		&nbsp;&nbsp;<label><input type="radio" checked="checked" disabled="disabled"> Có</label>
		&nbsp;&nbsp;<label><input type="radio" disabled="disabled"> Không</label>
	</p>
	</div>

	<div class="pdcSection">
	<h4>4. Thời gian bắt đầu và kết thúc xử lý dữ liệu</h4>
	<ul>
		<li> - Thời gian bắt đầu: Kể từ ngày tôi ký xác nhận vào Giấy đồng ý này.</li>
		<li> - Thời gian kết thúc: Cho đến khi Hợp đồng lao động chấm dứt và Công ty đã hoàn tất toàn bộ các nghĩa vụ pháp lý, lưu trữ hồ sơ theo quy định của pháp luật (Thuế, BHXH, Lưu trữ quốc gia), trừ trường hợp có yêu cầu khác của cơ quan nhà nước.</li>
	</ul>
	</div>

	<div class="pdcSection">
	<h4>5. Quyền và nghĩa vụ của Người lao động</h4>
	<ul>
		<li> - Quyền hạn: Tôi có quyền được biết, truy cập, chỉnh sửa, yêu cầu xóa dữ liệu, hạn chế hoặc phản đối xử lý dữ liệu, rút lại sự đồng ý (bằng văn bản) và các quyền khác quy định tại Nghị định 356/2025/NĐ-CP.</li>
		<li> - Lưu ý về rút lại sự đồng ý: Tôi hiểu rằng việc rút lại sự đồng ý không làm ảnh hưởng đến tính hợp pháp của việc xử lý dữ liệu đã thực hiện trước đó, và Công ty vẫn có quyền tiếp tục xử lý các dữ liệu bắt buộc theo quy định của pháp luật về lao động, thuế, bảo hiểm và các bộ luật có liên quan khác.</li>
		<li> - Nghĩa vụ: Tôi cam kết cung cấp thông tin/dữ liệu chính xác, trung thực và thông báo kịp thời cho Công ty khi có sự thay đổi.</li>
	</ul>
	</div>

	<div class="pdcSection">
	<p>Tôi xác nhận đã đọc, hiểu rõ và đầy đủ toàn bộ nội dung của Biểu mẫu này. Tôi tự nguyện đưa ra sự đồng ý đối với các nội dung đã tích chọn ở trên.</p>

	<div class="pdcSign">
		<c:if test="${not empty pdcDateArr[2]}">
		<div><i>Hà Nội, ngày ${pdcDateArr[0]} tháng ${pdcDateArr[1]} năm ${pdcDateArr[2]}</i></div>
		</c:if>
		<div class="pdcSignRole">Chủ thể dữ liệu cá nhân</div>
		<div><i>(Ký, ghi rõ họ tên)</i></div>
		<div><b>${item.LOCAL_NAME}</b></div>
		<div class="pdcSignMeta">Thời gian ký: ${item.CONFIRM_DATE}</div>
		<div class="pdcSignMeta">Địa chỉ IP: ${item.IP}</div>
	</div>
	</div>
</div>
</div>
</c:forEach>
</body>
</html>
