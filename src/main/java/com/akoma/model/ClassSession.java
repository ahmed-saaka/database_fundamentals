
package com.akoma.model;

import java.time.OffsetDateTime;

public class ClassSession {

    private long sessionId;
    private long classTypeId;
    private Long roomId;
    private OffsetDateTime startTime;
    private OffsetDateTime endTime;
    private int capacity;
    private String deliveryMode;
    private String meetingUrl;
    private String sessionStatus;

    public ClassSession(long sessionId, long classTypeId, Long roomId,
                        OffsetDateTime startTime, OffsetDateTime endTime,
                        int capacity, String deliveryMode,
                        String meetingUrl, String sessionStatus) {
        this.sessionId = sessionId;
        this.classTypeId = classTypeId;
        this.roomId = roomId;
        this.startTime = startTime;
        this.endTime = endTime;
        this.capacity = capacity;
        this.deliveryMode = deliveryMode;
        this.meetingUrl = meetingUrl;
        this.sessionStatus = sessionStatus;
    }

    public long getSessionId() {
        return sessionId;
    }

    public long getClassTypeId() {
        return classTypeId;
    }

    public Long getRoomId() {
        return roomId;
    }

    public OffsetDateTime getStartTime() {
        return startTime;
    }

    public OffsetDateTime getEndTime() {
        return endTime;
    }

    public int getCapacity() {
        return capacity;
    }

    public String getDeliveryMode() {
        return deliveryMode;
    }

    public String getMeetingUrl() {
        return meetingUrl;
    }

    public String getSessionStatus() {
        return sessionStatus;
    }
}
