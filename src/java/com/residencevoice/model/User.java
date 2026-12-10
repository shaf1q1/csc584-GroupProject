package com.residencevoice.model;

import java.io.Serializable;

/**
 * JavaBean model representing a system user (Student, Technician, or Admin).
 */
public class User implements Serializable {

    private String userId;
    private String fullName;
    private String phone;
    private String residentialBlock;
    private String roomNumber;
    private String technicalUnit;
    private String password;
    private String role;

    // Default no-argument constructor
    public User() {
    }

    // Getters and Setters
    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getResidentialBlock() { return residentialBlock; }
    public void setResidentialBlock(String residentialBlock) { this.residentialBlock = residentialBlock; }

    public String getRoomNumber() { return roomNumber; }
    public void setRoomNumber(String roomNumber) { this.roomNumber = roomNumber; }

    public String getTechnicalUnit() { return technicalUnit; }
    public void setTechnicalUnit(String technicalUnit) { this.technicalUnit = technicalUnit; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    // Helper method to get two-letter initials for profile avatar
    public String getInitials() {
        if (fullName == null || fullName.trim().isEmpty()) {
            return "RV";
        }
        String[] parts = fullName.trim().split(" ");
        if (parts.length == 1) {
            return parts[0].substring(0, 1).toUpperCase();
        }
        return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
    }
}