
package com.akoma;

import com.akoma.dao.ClassSessionDao;
import com.akoma.dao.MemberDao;
import com.akoma.model.ClassSession;
import com.akoma.model.Member;

import java.sql.SQLException;
import java.util.List;

public class Main {

    public static void main(String[] args) {

        MemberDao memberDao = new MemberDao();
        ClassSessionDao classSessionDao = new ClassSessionDao();

        try {
            // Retrieve and display members
            List<Member> members = memberDao.findAll();

            System.out.println("=== AKOMA FITNESS STUDIO ===");
            System.out.println("\nMEMBERS");

            for (Member member : members) {
                System.out.println(
                        member.getMemberId() + " - "
                        + member.getFirstName() + " "
                        + member.getLastName()
                );
            }

            System.out.println("Total members: " + members.size());

            // Retrieve and display class sessions
            List<ClassSession> sessions = classSessionDao.findAll();

            System.out.println("\nCLASS SESSIONS");

            if (sessions.isEmpty()) {
                System.out.println("No class sessions found.");
            } else {
                for (ClassSession session : sessions) {
                    System.out.println(
                            "Session ID: " + session.getSessionId()
                            + ", Capacity: " + session.getCapacity()
                            + ", Status: " + session.getSessionStatus()
                    );
                }
            }

            System.out.println("Total class sessions: " + sessions.size());

        } catch (SQLException exception) {
            System.err.println(
                    "Unable to retrieve data: " + exception.getMessage()
            );
        }
    }
}
