package com.polycoffee.websocket;

import jakarta.websocket.OnClose;
import jakarta.websocket.OnError;
import jakarta.websocket.OnMessage;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.ServerEndpoint;

import java.util.Set;
import java.util.concurrent.CopyOnWriteArraySet;

/**
 * WebSocket ServerEndpoint thong bao don hang moi & tien trinh pha che thoi gian thuc (REQ-18 - JAV102).
 *
 * @author Quang (Nhóm PolyCoffee - JAV102)
 */
@ServerEndpoint("/ws/orders")
public class OrderNotificationSocket {

    private static final Set<Session> SESSIONS = new CopyOnWriteArraySet<>();

    @OnOpen
    public void onOpen(Session session) {
        SESSIONS.add(session);
    }

    @OnClose
    public void onClose(Session session) {
        SESSIONS.remove(session);
    }

    @OnError
    public void onError(Session session, Throwable throwable) {
        SESSIONS.remove(session);
    }

    @OnMessage
    public void onMessage(String message, Session session) {
        // Ping / echo nhe giu ket noi WebSocket on dinh
        if ("PING".equalsIgnoreCase(message) && session.isOpen()) {
            session.getAsyncRemote().sendText("{\"event\":\"PONG\"}");
        }
    }

    /**
     * Phat thong bao JSON thoi gian thuc toi tat ca client dang mo POS, Admin Bills hoac Trang dat mon.
     */
    public static void broadcast(String eventType, String maDonHang, String status, String message) {
        String payload = "{"
                + "\"event\":\"" + esc(eventType) + "\","
                + "\"maDonHang\":\"" + esc(maDonHang) + "\","
                + "\"status\":\"" + esc(status) + "\","
                + "\"message\":\"" + esc(message) + "\""
                + "}";
        for (Session s : SESSIONS) {
            if (s.isOpen()) {
                try {
                    s.getAsyncRemote().sendText(payload);
                } catch (Exception ignored) {
                }
            } else {
                SESSIONS.remove(s);
            }
        }
    }

    private static String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", " ").replace("\n", " ");
    }
}
