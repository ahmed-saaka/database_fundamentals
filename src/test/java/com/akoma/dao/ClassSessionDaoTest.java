package com.akoma.dao;

import com.akoma.model.ClassSession;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;

import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ClassSessionDaoTest {

    private static final long HIIT_CLASS_TYPE_ID = 1L;
    private static final long DANIEL_TRAINER_ID = 1L;
    private static final long FRONT_DESK_ACTOR_ID = 1L;

    private final ClassSessionDao classSessionDao = new ClassSessionDao();
    private long createdSessionId;

    @AfterEach
    void cancelSessionIfTestDidNotReachCancellation() throws SQLException {
        if (createdSessionId > 0) {
            ClassSession session = classSessionDao.findById(createdSessionId);
            if (session != null
                    && !"CANCELLED".equals(session.getSessionStatus())) {
                assertTrue(
                        classSessionDao.delete(createdSessionId, FRONT_DESK_ACTOR_ID),
                        "A session left by a failed test should be cancelled."
                );
            }
        }
    }


    @Test
    void shouldRejectInvalidCapacityBeforeDatabaseAccess() {
        OffsetDateTime startTime = OffsetDateTime.now().plusYears(1).withNano(0);
        ClassSession invalidSession = new ClassSession(
                0L,
                HIIT_CLASS_TYPE_ID,
                null,
                startTime,
                startTime.plusHours(1),
                0,
                "VIRTUAL",
                "https://example.com/meet/invalid",
                "DRAFT"
        );

        assertThrows(
                IllegalArgumentException.class,
                () -> classSessionDao.create(
                        invalidSession,
                        DANIEL_TRAINER_ID,
                        FRONT_DESK_ACTOR_ID
                )
        );
    }

    @Test
    void shouldCreateReadUpdateAndCancelVirtualSession() throws SQLException {
        OffsetDateTime startTime = OffsetDateTime.now().plusYears(1).withNano(0);
        OffsetDateTime endTime = startTime.plusHours(1);
        String meetingUrl = "https://example.com/meet/" + UUID.randomUUID();

        ClassSession newSession = new ClassSession(
                0L,
                HIIT_CLASS_TYPE_ID,
                null,
                startTime,
                endTime,
                12,
                "VIRTUAL",
                meetingUrl,
                "SCHEDULED"
        );

        createdSessionId = classSessionDao.create(
                newSession,
                DANIEL_TRAINER_ID,
                FRONT_DESK_ACTOR_ID
        );
        assertTrue(createdSessionId > 0);

        ClassSession createdSession = classSessionDao.findById(createdSessionId);
        assertNotNull(createdSession);
        assertEquals(HIIT_CLASS_TYPE_ID, createdSession.getClassTypeId());
        assertNull(createdSession.getRoomId());
        assertEquals("VIRTUAL", createdSession.getDeliveryMode());
        assertEquals(meetingUrl, createdSession.getMeetingUrl());
        assertEquals("SCHEDULED", createdSession.getSessionStatus());

        List<ClassSession> allSessions = classSessionDao.findAll();
        assertTrue(
                allSessions.stream().anyMatch(
                        session -> session.getSessionId() == createdSessionId
                ),
                "findAll should include the newly created session."
        );

        String updatedMeetingUrl =
                "https://example.com/meet/updated-" + UUID.randomUUID();
        ClassSession updatedSession = new ClassSession(
                createdSessionId,
                HIIT_CLASS_TYPE_ID,
                null,
                startTime,
                endTime,
                16,
                "VIRTUAL",
                updatedMeetingUrl,
                "SCHEDULED"
        );

        assertTrue(classSessionDao.update(updatedSession, FRONT_DESK_ACTOR_ID));

        ClassSession savedUpdate = classSessionDao.findById(createdSessionId);
        assertNotNull(savedUpdate);
        assertEquals(16, savedUpdate.getCapacity());
        assertEquals(updatedMeetingUrl, savedUpdate.getMeetingUrl());

        assertTrue(classSessionDao.delete(createdSessionId, FRONT_DESK_ACTOR_ID));

        ClassSession cancelledSession = classSessionDao.findById(createdSessionId);
        assertNotNull(cancelledSession, "Cancellation must not physically delete the session.");
        assertEquals("CANCELLED", cancelledSession.getSessionStatus());
    }
}
