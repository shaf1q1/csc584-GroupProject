package com.residencevoice.model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * JavaBean model representing an admin maintenance announcement.
 */
public class Notice implements Serializable {

    private int noticeId;
    private String targetBlock;
    private String noticeTitle;
    private Timestamp createdAt;

    public Notice() {
    }

    public int getNoticeId() { return noticeId; }
    public void setNoticeId(int noticeId) { this.noticeId = noticeId; }

    public String getTargetBlock() { return targetBlock; }
    public void setTargetBlock(String targetBlock) { this.targetBlock = targetBlock; }

    public String getNoticeTitle() { return noticeTitle; }
    public void setNoticeTitle(String noticeTitle) { this.noticeTitle = noticeTitle; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}