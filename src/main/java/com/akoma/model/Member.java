
package com.akoma.model;

import java.time.LocalDate;

public class Member {

    private long memberId;
    private String firstName;
    private String middleName;
    private String lastName;
    private String email;
    private String phone;
    private LocalDate dateJoined;
    private boolean active;

    public Member(long memberId, String firstName, String middleName,
                  String lastName, String email, String phone,
                  LocalDate dateJoined, boolean active) {
        this.memberId = memberId;
        this.firstName = firstName;
        this.middleName = middleName;
        this.lastName = lastName;
        this.email = email;
        this.phone = phone;
        this.dateJoined = dateJoined;
        this.active = active;
    }

    public long getMemberId() {
        return memberId;
    }

    public String getFirstName() {
        return firstName;
    }

    public String getMiddleName() {
        return middleName;
    }

    public String getLastName() {
        return lastName;
    }

    public String getEmail() {
        return email;
    }

    public String getPhone() {
        return phone;
    }

    public LocalDate getDateJoined() {
        return dateJoined;
    }

    public boolean isActive() {
        return active;
    }
}
