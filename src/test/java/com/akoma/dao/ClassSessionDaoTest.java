
package com.akoma.dao;

import com.akoma.dao.ClassSessionDao;
import com.akoma.model.ClassSession;

import org.junit.jupiter.api.Test;

import java.sql.SQLException;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertNotNull;

class ClassSessionDaoTest {

    @Test
    void shouldRetrieveAllClassSessions() throws SQLException {

        ClassSessionDao classSessionDao = new ClassSessionDao();

        List<ClassSession> sessions = classSessionDao.findAll();

        assertNotNull(sessions);

        System.out.println("Class sessions retrieved: " + sessions.size());

        for (ClassSession session : sessions) {
            System.out.println(
                    "Session ID: " + session.getSessionId()
                    + ", Class Type ID: " + session.getClassTypeId()
                    + ", Capacity: " + session.getCapacity()
                    + ", Status: " + session.getSessionStatus()
            );
        }
    }
}
