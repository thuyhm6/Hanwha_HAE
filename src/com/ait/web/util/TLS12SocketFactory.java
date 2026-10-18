package com.ait.web.util; // <--- GIỮ NGUYÊN PACKAGE CỦA BẠN

import org.apache.axis.components.net.JSSESocketFactory;
import java.io.IOException;
import java.net.Socket;
import java.util.Hashtable;
import java.security.cert.X509Certificate;
import javax.net.ssl.SSLContext;
import javax.net.ssl.SSLSocket;
import javax.net.ssl.TrustManager;
import javax.net.ssl.X509TrustManager;

public class TLS12SocketFactory extends JSSESocketFactory {

    public TLS12SocketFactory(Hashtable attributes) {
        super(attributes);
    }

    /**
     * Ghi đè phương thức khởi tạo
     * MỤC TIÊU: 
     * 1. Ép dùng TLS 1.2
     * 2. Bỏ qua kiểm tra chứng chỉ (Fix lỗi PKIX path building failed)
     */
    @Override
    protected void initFactory() throws IOException {
        try {
            // Tạo TrustManager để chấp nhận mọi chứng chỉ (Bỏ qua lỗi PKIX)
            TrustManager[] trustAllCerts = new TrustManager[] {
                new X509TrustManager() {
                    public X509Certificate[] getAcceptedIssuers() { return null; }
                    public void checkClientTrusted(X509Certificate[] certs, String authType) { }
                    public void checkServerTrusted(X509Certificate[] certs, String authType) { }
                }
            };

            // 1. Tạo Context là TLSv1.2
            SSLContext context = SSLContext.getInstance("TLSv1.2");
            
            // 2. Khởi tạo Context với TrustManager vừa tạo
            context.init(null, trustAllCerts, new java.security.SecureRandom());
            
            // 3. Lấy SocketFactory từ Context đã cấu hình
            this.sslFactory = context.getSocketFactory();
            
        } catch (Exception e) {
            throw new IOException("Failed to init TLS 1.2 with TrustAll: " + e.getMessage());
        }
    }

    /**
     * Ghi đè phương thức tạo Socket
     * MỤC TIÊU: Khi Socket được tạo ra, bật ngay chế độ TLS 1.2
     */
    @Override
    public Socket create(String host, int port, StringBuffer otherHeaders, org.apache.axis.components.net.BooleanHolder useFullURL) throws Exception {
        // Gọi hàm tạo socket của lớp cha
        Socket s = super.create(host, port, otherHeaders, useFullURL);
        
        // Ép buộc Socket này chỉ được phép giao tiếp bằng TLS 1.2
        if (s instanceof SSLSocket) {
            ((SSLSocket) s).setEnabledProtocols(new String[]{"TLSv1.2"});
        }
        return s;
    }
}