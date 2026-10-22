# CLAUDE.md

Hướng dẫn cho Claude Code khi làm việc với repo này. Đọc kèm [AGENTS.md](AGENTS.md).

## Quy tắc bắt buộc (từ AGENTS.md)

- Trả lời, giải thích, comment code bằng **tiếng Việt**; giữ nguyên thuật ngữ tiếng Anh (function, class, variable...).
- Ngắn gọn, tập trung giải pháp kỹ thuật.
- Trước khi sửa nhiều file: giải thích ngắn gọn. Sau khi sửa: tóm tắt thay đổi + lý do.

## Tổng quan

Hệ thống **HR (CHRS) cho Hanwha Aero Engines Vietnam (HAE)** do AIT phát triển — quản lý nhân sự, chấm công (AR), lương (PA), ESS (đơn từ/phê duyệt), đào tạo, đánh giá, tuyển dụng...

- Legacy Java web app, **không có Maven/Gradle**. Thư viện nằm sẵn trong [WebRoot/WEB-INF/lib/](WebRoot/WEB-INF/lib/).
- Java **1.8** (`C:\Program Files\Java\jdk1.8.0_231`), Tomcat tại `D:\Java\apache-tomcat` (port **8084**, context path `""`, docBase = `WebRoot`).
- Spring **3.1.0** MVC (annotation) + **iBatis 2.3.4** + Oracle (c3p0) + JSP/JSTL + **DWZ** (jQuery UI framework, navTab/dialog).
- i18n 4 ngôn ngữ: `vi_VN`, `en_US`, `ko_KR`, `zh_CN`. Comment cũ trong code phần lớn là tiếng Trung; code mới viết comment tiếng Việt.

## Build & Run

```powershell
# Compile incremental (chỉ file .java mới hơn .class) + copy resource (.xml, .properties) sang classes
powershell -NoProfile -ExecutionPolicy Bypass -File .\compile.ps1
# Full rebuild
powershell -NoProfile -ExecutionPolicy Bypass -File .\compile.ps1 -Full
```

- Output: `WebRoot/WEB-INF/classes` (javac trực tiếp, `-encoding UTF-8`). **Không dựa vào build của VS Code Java Language Server** — không ổn định với project này.
- `compile.ps1` tự copy file non-Java trong `src/` (sqlMap XML, properties) sang `classes` → **luôn sửa ở `src/`**, không sửa trực tiếp trong `classes`.
- Chạy/debug: VS Code launch `Launch Tomcat (Hanwha_HAE)` (preLaunchTask chạy `compile.ps1`) hoặc task `Tomcat: Start (JPDA debug)` + `Attach to Tomcat` (port 8000). Xem [.vscode/](.vscode/).
- Không có unit test. Kiểm tra bằng compile thành công + chạy thử trên Tomcat.
- Sửa JSP không cần compile (Tomcat reload). Sửa Java/sqlMap XML cần compile và thường phải restart Tomcat. File `messages_*.properties` có `cacheSeconds=0` nên reload ngay sau khi copy vào `classes`.

## Cấu trúc thư mục

```
src/
  com/ait/<module>/
    action/     @Controller  (tên class: XxxCtroller — lưu ý chính tả "Ctroller")
    service/    interface XxxSer
    service/impl/ @Service XxxSerImpl
    dao/        interface XxxDao
    dao/impl/   @Repository XxxDaoImpl extends SqlMapClientSupport
    dao/sql/    sqlXxx.xml  (iBatis sqlMap)
    bean/       (ít dùng — chủ yếu dùng Map)
  com/ait/web/  hạ tầng chung: filter, i18n, login, messages, taglib, util, task, mail
  hanwha/neo/branch/  tích hợp hệ thống Hanwha (SSO, approval, mail, org web service)
  *.properties  system / mail / authority / typecode
WebRoot/
  WEB-INF/conf/  spring-servlet.xml, sqlMapConfig.xml, log4j.xml (+ bản *_real.xml cho production)
  WEB-INF/view/<module>/...  JSP (prefix /WEB-INF/view/, suffix .jsp)
  WEB-INF/view/inc/  include chung (initTaglibs.jsp, initPagination.jsp, ...)
  WEB-INF/tld/ait.tld  custom tag <ait:...>
  resources/  js (DWZ, jQuery, My97 WdatePicker), css, images, template...
```

Module chính (`com.ait.*`): `sys` (hệ thống, menu, quyền, thông báo, góp ý), `hrm` (nhân sự, tuyển dụng), `ess` (tự phục vụ: đơn nghỉ, OT, chấm công...), `ar` (chấm công), `pa`/`paEcc` (lương), `edu`, `ev`/`evs` (đánh giá), `affirm` (phê duyệt), `org`, `inct`, `disc`, `laborUnion`, `promoter`, `report`, `interf`/`Interface`.

## Kiến trúc & luồng request

1. `web.xml`: `CharacterEncodingFilter` (UTF-8) → `UserAuthenFilter` → `DispatcherServlet` (mapping `/`).
2. `spring-servlet.xml`: `component-scan com.ait`, `LoginInterceptor`, `LocaleChangeInterceptor`, `SessionLocaleResolver`, view resolver `/WEB-INF/view/*.jsp`.
3. **Transaction** (AOP trên `com.ait.*.dao.*.*(..)`) theo **tên method DAO**:
   - `save* / add* / insert* / update* / change* / delete* / remove*` → `REQUIRED`, rollback khi Exception.
   - `find* / get*` → read-only. Method khác → `SUPPORTS` read-only.
   - ⇒ Đặt tên method DAO ghi dữ liệu phải bắt đầu bằng các prefix trên.
4. **PageInterceptor** (AOP `@After`) chạy cho method controller tên `view*List(HttpServletRequest, HttpServletResponse, ModelMap)`: tự set `pageNum`, `numPerPage` và đẩy toàn bộ param `seach_*` vào model.
5. Session user: `SessionUtil.getLoginUserFromSession(request)` → `AdminBean` (personId, cpnyId, language, adminIP, ...).

## Pattern code chuẩn (tham khảo: chức năng Góp ý/Khiếu nại trong `sys/notice`)

Ví dụ đầy đủ: [NoticeManageCtroller.java](src/com/ait/sys/action/NoticeManageCtroller.java) → [NoticeManageSerImpl.java](src/com/ait/sys/service/impl/NoticeManageSerImpl.java) → [NoticeManageDAOImpl.java](src/com/ait/sys/dao/impl/NoticeManageDAOImpl.java) → [sqlNoticeInfo.xml](src/com/ait/sys/dao/sql/sqlNoticeInfo.xml) → [viewFeedbackComplaintsList.jsp](WebRoot/WEB-INF/view/sys/notice/viewFeedbackComplaintsList.jsp).

### Controller

```java
@Controller
@RequestMapping(value="/sys/notice")
public class NoticeManageCtroller {
    @Autowired private NoticeManageSer noticeSer;

    // Màn hình danh sách: tên method view*List để PageInterceptor hoạt động
    @RequestMapping(value = "/viewXxxList")
    public ModelAndView viewXxxList(HttpServletRequest request, HttpServletResponse response, ModelMap modelMap) throws Exception {
        modelMap.put("fList", noticeSer.getXxxList(request));
        modelMap.put(UiUtil.TOTAL_COUNT_NAME, noticeSer.getXxxListCn(request));
        modelMap.put(UiUtil.PAGE_NUM_NAME, ...); modelMap.put(UiUtil.NUM_PER_PAGE_NAME, ...);
        return new ModelAndView("/sys/notice/viewXxxList", modelMap);
    }

    // Action AJAX (DWZ): trả Map JSON với statusCode 200 (OK) / 300 (lỗi)
    @RequestMapping(value = "/addXxx", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> addXxx(HttpServletRequest request) throws Exception {
        Map<String, Object> map = new HashMap<String, Object>();
        if (noticeSer.addRecordInfo(request, "insertXxx") == 1) {
            map.put("statusCode", "200");
            map.put("message", TipMessage.getTipMessage("alert.message.add_success", request));
            // tùy chọn: map.put("navTabId", "..."); map.put("callbackType", "closeCurrent");
        } else {
            map.put("statusCode", "300");
            map.put("message", TipMessage.getTipMessage("alert.message.add_fail", request));
        }
        return map;
    }
}
```

### Service

- Nhận `HttpServletRequest`, bind param bằng `ObjectBindUtil.getRequestParamData(request)` (hoặc `(request, "seach_")` để lấy các field tìm kiếm có prefix `seach_` — **đúng chính tả "seach"**, đã bỏ prefix khi vào Map).
- Map tự động có sẵn: `interLanguage`, `CPNY_ID`, `interCpnyID`, `adminID`, `adminIP`, `CREATED_BY/CREATED_IP`, `UPDATED_BY/UPDATED_IP`, `supervisorPersonId`, `orderField`, `orderDirection`.
- Hay dùng `map.put("language", map.get("interLanguage"))` cho SQL đa ngôn ngữ.
- Phân trang: `if (UiUtil.getPageNum(request) > 0) dao.getXxxList(map, UiUtil.getPageNum(request), UiUtil.getNumPerPage(request)); else dao.getXxxList(map);`

### DAO

- `@Repository`, `extends SqlMapClientSupport implements XxxDao`.
- Gọi statement bằng `namespace.id`, ví dụ `this.queryForList("sys.notice.getFeedbackList", param, pageNum, pageSize)` (phân trang dùng `LimitSqlExecutor` + `OracleDialect`), `queryForObject`, `insert`, `update`, `delete`, `insertForList/updateForList/deleteForList` (batch).
- Count: `Integer.parseInt(ObjectUtils.toString(this.queryForObject("...Cn", param), "0"))`.

### iBatis sqlMap

- `useStatementNamespaces="true"` → mỗi file khai báo `<sqlMap namespace="module.xxx">`.
- **File sqlMap mới phải đăng ký** trong [sqlMapConfig.xml](WebRoot/WEB-INF/conf/sqlMapConfig.xml): `<sqlMap resource="com/ait/<module>/dao/sql/sqlXxx.xml" />`.
- `parameterClass="linkMap"` / `resultClass="linkMap"` (alias `java.util.LinkedHashMap`). Cột trả về viết HOA → JSP dùng `${item.COLUMN_NAME}`.
- SQL bọc trong `<![CDATA[ ... ]]>`, điều kiện động bằng `<isNotEmpty prepend="AND" property="X">`.
- Bind tham số: `#X:VARCHAR#`. Hạn chế `$X$` (string substitution → nguy cơ SQL injection); nếu cần LIKE dùng `'%' || #X# || '%'`.
- Ngày: `TO_CHAR(col,'DD/MM/YYYY')`, `TO_DATE(#X:VARCHAR#,'DD/MM/YYYY')`. ID mới thường lấy từ sequence (`TO_CHAR(SY_xxx_SEQ.NEXTVAL)`).
- Có cột `ACTIVITY = '1'` cho bản ghi còn hiệu lực (xóa mềm).

### Hàm Oracle hay dùng

- `GET_GLOBAL_NAME(code, #language:VARCHAR#)` — tên đa ngôn ngữ của mã (bảng `SY_GLOBAL_NAME`/`SY_CODE`).
- `GET_DEPT_NAME(deptNo, #language#)`, `GET_DEPT_NO_BY_LEVEL(DEPTNO, CPNY_ID, '2'|'3'|'4')` — Team / Part / Cell.
- Bảng chính: `HR_EMPLOYEE` (PERSON_ID, EMPID, LOCAL_NAME, DEPTNO, POSITION_NO, CPNY_ID), `SY_USER`, `SY_MENU`, `SY_ROLE_*`, `SY_CODE`, `SY_GLOBAL_NAME`, `NOTICE_INFO`, `SY_FEEDBACK`.

### JSP (DWZ)

- Đầu file:
  ```jsp
  <%@ page contentType="text/html; charset=UTF-8" language="java" errorPage=""%>
  <%@ include file="/WEB-INF/view/inc/initTaglibs.jsp"%>
  ```
  (khai báo sẵn prefix `spring`, `c`, `fn`, `fmt`, `ait`).
- Trang danh sách: `<div class="pageHeader">` + `<form onsubmit="return navTabSearch(this);" action="/..." rel="pagerForm" method="post">` với input `seach_*`; bảng `<table class="table" layoutH="...">`; cuối trang:
  ```jsp
  <c:set value="/module/viewXxxList" var="pageUrl"/>
  <%@include file="/WEB-INF/view/inc/initPagination.jsp"%>
  ```
- Mở popup: `<a href="/..." target="dialog" mask="true" width="600" height="450" title="...">`; mở tab: `target="navTab"`.
- Submit AJAX: `validateCallback(form, dialogAjaxDone/navTabAjaxDone)` hoặc `$.ajax({... error: DWZ.ajaxError})`.
- Datepicker: `class="Wdate" onClick="WdatePicker({dateFmt:'dd/MM/yyyy',lang:'en'})"`.
- Combo mã: `<ait:SelectSyCodeByCpnyID id="..." name="..." parentNo="<SY_CODE parent>" selected="${...}" limit="ALL"/>` (xem các tag khác trong [ait.tld](WebRoot/WEB-INF/tld/ait.tld)).
- Text hiển thị luôn qua `<spring:message code="..."/>` (kèm comment tiếng Việt `<!-- ... -->`).

### i18n

- File: [src/com/ait/web/messages/](src/com/ait/web/messages/) `messages_{vi_VN,en_US,ko_KR,zh_CN}.properties` — **UTF-8** (viết trực tiếp ký tự, không cần `\uXXXX`), CRLF.
- Thêm key mới phải thêm vào **cả 4 file**. Đặt tên theo module: `sys.notice.feedback.list.col.title`, thông báo dạng `alert.message.<module>...`.
- Java: `TipMessage.getTipMessage("key", request)` hoặc `Messages.getMessage(request, "key")`.

### Menu & quyền

- Menu lấy từ `SY_MENU` (MENU_NO, MENU_URL, MENU_PARENT_NO, ORDERNO, DEPTH) + tên ở `SY_GLOBAL_NAME`; quyền qua `SY_ROLE_RELATION` (SELECTR/INSERTR/UPDATER/DELETER) ← `SY_ROLE_GROUP_RELATION` ← `SY_USER_RELATION`.
- Màn hình mới cần **insert dữ liệu menu + phân quyền vào DB** (không có trong code) — nhắc user script SQL.
- Toolbar quyền: `toolMenuSer.getToolMenu(request)` (theo `menuNo`) → `modelMap.put("toolbarInfo", ...)`; super user: `authorityUtil.isSuperUser(personId)`.

## Lưu ý quan trọng

- **Bảo mật**: `spring-servlet.xml`, `mail.properties`, `xxyyzzzz.md` chứa mật khẩu/credential — **không copy, không in ra, không đưa vào commit message/tài liệu**.
- File `*_real.xml` (`spring-servlet_real.xml`, `log4j_real.xml`) và `system_real.properties` là cấu hình production — chỉ sửa khi user yêu cầu, và nếu sửa cấu hình chung (vd. bean, interceptor) cần đồng bộ cả bản dev lẫn real.
- `.gitignore` đã bỏ qua `WebRoot/WEB-INF/classes/`, nhưng **~190 file trong `classes` vẫn đang được git track** (commit cũ) nên vẫn hiện trong `git status` khi compile. Không commit thay đổi trong `classes` trừ khi user yêu cầu.
- `LoginInterceptor.preHandle` hiện luôn `return true` (chỉ forward khi mất session). Đăng nhập: `/login/in`, SSO: `/login/sloLogin`.
- Đăng nhập lần đầu bắt buộc xác nhận xử lý dữ liệu cá nhân (`SY_USER.PERSONAL_DATA_CONFIRM_BY/_DATE/_IP`) — xem `/login/viewPersonalDataConfirm`, `/login/updatePersonalDataConfirm` trong [LoginCtroller.java](src/com/ait/web/login/LoginCtroller.java).
- Gửi mail phê duyệt qua hệ thống Hanwha: [MailSendApprovalManager.java](src/com/ait/web/util/MailSendApprovalManager.java) (TLS 1.2, `TLS12SocketFactory`), web service trong `hanwha.neo.branch.ss.*`.
- Encoding: mọi file nguồn UTF-8. Khi dùng PowerShell ghi file phải chỉ định `-Encoding utf8` (tránh ghi ANSI làm hỏng tiếng Việt/Trung/Hàn).
- File rác ở root (`hs_err_pid*.log`, `replay_pid*.log`) là crash log JVM — bỏ qua, không đọc.
- Code base cũ, phong cách không đồng nhất (raw type `List/Map`, `@SuppressWarnings("unchecked")`, tab indent). Viết code mới theo đúng style file xung quanh, không refactor lan man.

## Checklist khi thêm chức năng mới

1. Controller method trong `com.ait.<module>.action.XxxCtroller` (list: `view*List`; action ghi: `@ResponseBody` trả `statusCode`).
2. Khai báo method ở interface `XxxSer` + implement ở `XxxSerImpl`.
3. Khai báo ở interface `XxxDao` + implement ở `XxxDaoImpl` (prefix tên đúng quy tắc transaction).
4. Thêm statement vào `dao/sql/sqlXxx.xml` (file mới → đăng ký trong `sqlMapConfig.xml`).
5. JSP trong `WebRoot/WEB-INF/view/<module>/...`.
6. Key i18n vào cả 4 file `messages_*.properties`.
7. Chạy `compile.ps1`, kiểm tra không lỗi.
8. Cung cấp script SQL (DDL bảng/sequence, insert `SY_MENU`, `SY_GLOBAL_NAME`, `SY_CODE`, phân quyền) nếu cần.
