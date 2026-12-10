package com.residencevoice.model;

import java.sql.Timestamp;

/**
 * Model class representing a maintenance complaint ticket in the ResidenceVoice system.
 */
public class Ticket {

    private int ticketId;
    private String studentId;
    private String studentName;
    private String residentialBlock;
    private String roomNumber;
    private String category;
    private String description;
    private String photoName;
    private String priority;
    private String assignedUnit;
    private String assignedTechId;
    private String assignedTechName;
    private String status;
    private String techRemarks;
    private boolean duplicate;
    private int duplicateOf;
    private int rating;
    private String studentComment;
    private Timestamp createdAt;
    private Timestamp resolvedAt;

    public Ticket() {
    }

    public int getTicketId() {
        return ticketId;
    }

    public void setTicketId(int ticketId) {
        this.ticketId = ticketId;
    }

    public String getStudentId() {
        return studentId;
    }

    public void setStudentId(String studentId) {
        this.studentId = studentId;
    }

    public String getStudentName() {
        return studentName;
    }

    public void setStudentName(String studentName) {
        this.studentName = studentName;
    }

    public String getResidentialBlock() {
        return residentialBlock;
    }

    public void setResidentialBlock(String residentialBlock) {
        this.residentialBlock = residentialBlock;
    }

    public String getRoomNumber() {
        return roomNumber;
    }

    public void setRoomNumber(String roomNumber) {
        this.roomNumber = roomNumber;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getPhotoName() {
        return photoName;
    }

    public void setPhotoName(String photoName) {
        this.photoName = photoName;
    }

    public String getPriority() {
        return priority;
    }

    public void setPriority(String priority) {
        this.priority = priority;
    }

    public String getAssignedUnit() {
        return assignedUnit;
    }

    public void setAssignedUnit(String assignedUnit) {
        this.assignedUnit = assignedUnit;
    }

    public String getAssignedTechId() {
        return assignedTechId;
    }

    public void setAssignedTechId(String assignedTechId) {
        this.assignedTechId = assignedTechId;
    }

    public String getAssignedTechName() {
        return assignedTechName;
    }

    public void setAssignedTechName(String assignedTechName) {
        this.assignedTechName = assignedTechName;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getTechRemarks() {
        return techRemarks;
    }

    public void setTechRemarks(String techRemarks) {
        this.techRemarks = techRemarks;
    }

    public boolean isDuplicate() {
        return duplicate;
    }

    public void setDuplicate(boolean duplicate) {
        this.duplicate = duplicate;
    }

    public int getDuplicateOf() {
        return duplicateOf;
    }

    public void setDuplicateOf(int duplicateOf) {
        this.duplicateOf = duplicateOf;
    }

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public String getStudentComment() {
        return studentComment;
    }

    public void setStudentComment(String studentComment) {
        this.studentComment = studentComment;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getResolvedAt() {
        return resolvedAt;
    }

    public void setResolvedAt(Timestamp resolvedAt) {
        this.resolvedAt = resolvedAt;
    }

    // Helper method to check if an unresolved ticket has exceeded the 24-hour SLA
    public boolean isOverdue() {
        if ("Resolved".equalsIgnoreCase(this.status) || this.createdAt == null) {
            return false;
        }
        long elapsedMillis = System.currentTimeMillis() - this.createdAt.getTime();
        long twentyFourHoursMillis = 24L * 60L * 60L * 1000L;
        return elapsedMillis > twentyFourHoursMillis;
    }
}