package com.residencevoice.model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * JavaBean model representing a status update entry in the repair timeline.
 */
public class TicketLog implements Serializable {

    private int logId;
    private int ticketId;
    private String status;
    private String actionNote;
    private Timestamp loggedAt;

    public TicketLog() {
    }

    public int getLogId() { return logId; }
    public void setLogId(int logId) { this.logId = logId; }

    public int getTicketId() { return ticketId; }
    public void setTicketId(int ticketId) { this.ticketId = ticketId; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getActionNote() { return actionNote; }
    public void setActionNote(String actionNote) { this.actionNote = actionNote; }

    public Timestamp getLoggedAt() { return loggedAt; }
    public void setLoggedAt(Timestamp loggedAt) { this.loggedAt = loggedAt; }
}