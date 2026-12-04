package com.ait.web.util;

import java.io.PrintWriter;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.log4j.Logger;
import org.springframework.core.Ordered;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerExceptionResolver;
import org.springframework.web.servlet.ModelAndView;

/**
 * Controller không tự catch exception: nếu nguyên nhân là ApplyClashException (trùng thời gian đơn
 * nghỉ phép / tăng ca) thì trả JSON kiểu DWZ {statusCode:300, message} để màn hình hiển thị thông báo
 * thay vì trang lỗi 500. Exception khác -> trả null để các resolver mặc định xử lý như cũ.
 */
@Component
public class ApplyClashExceptionResolver implements HandlerExceptionResolver, Ordered {

	private static final Logger log = Logger.getLogger(ApplyClashExceptionResolver.class);

	public int getOrder() {
		return Ordered.HIGHEST_PRECEDENCE;
	}

	public ModelAndView resolveException(HttpServletRequest request, HttpServletResponse response,
			Object handler, Exception ex) {
		ApplyClashException clash = ApplyClashException.find(ex);
		if (clash == null || response.isCommitted()) {
			return null;
		}
		try {
			response.resetBuffer();
			response.setStatus(HttpServletResponse.SC_OK);
			response.setContentType("application/json;charset=UTF-8");
			PrintWriter out = response.getWriter();
			out.write("{\"statusCode\":\"300\",\"message\":\"" + escapeJson(clash.getMessage()) + "\"}");
			out.flush();
		} catch (Exception e) {
			log.error("ApplyClashExceptionResolver", e);
			return null;
		}
		return new ModelAndView(); // đã ghi response
	}

	private static String escapeJson(String s) {
		if (s == null) {
			return "";
		}
		StringBuilder sb = new StringBuilder(s.length() + 16);
		for (int i = 0; i < s.length(); i++) {
			char c = s.charAt(i);
			switch (c) {
			case '"': sb.append("\\\""); break;
			case '\\': sb.append("\\\\"); break;
			case '\n': sb.append("\\n"); break;
			case '\r': sb.append("\\r"); break;
			case '\t': sb.append("\\t"); break;
			case '<': sb.append("\\u003c"); break;
			case '>': sb.append("\\u003e"); break;
			default:
				if (c < 0x20) {
					sb.append(String.format("\\u%04x", (int) c));
				} else {
					sb.append(c);
				}
			}
		}
		return sb.toString();
	}
}
