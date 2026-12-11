
package com.akoma.dao;

import com.akoma.model.Member;
import org.junit.jupiter.api.Test;

import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;

class MemberDaoTest {

    @Test
    void shouldRetrieveAllMembers() throws SQLException {

        MemberDao memberDao = new MemberDao();

        List<Member> members = memberDao.findAll();

        assertNotNull(members);
        assertTrue(
                java.util.stream.IntStream.range(1, members.size())
                        .allMatch(i -> members.get(i - 1).getMemberId()
                                <= members.get(i).getMemberId()),
                "Members should be returned in member_id order."
        );
    }


    @Test
    void shouldRejectMemberWithoutRequiredNameBeforeDatabaseAccess() {
        Member invalidMember = new Member(
                0,
                " ",
                null,
                "Mensah",
                null,
                null,
                null,
                true
        );

        assertThrows(
                IllegalArgumentException.class,
                () -> new MemberDao().create(invalidMember, 1L)
        );
    }

    @Test
    void shouldReturnNullWhenMemberDoesNotExist() throws SQLException {

        MemberDao memberDao = new MemberDao();

        Member member = memberDao.findById(99999);

        assertNull(member);
    }

    @Test
    void shouldCreateUpdateAndDeactivateMember() throws SQLException {

        MemberDao memberDao = new MemberDao();

        // CREATE
        String email = "test-" + UUID.randomUUID() + "@akoma.com";

        Member newMember = new Member(
                0,
                "Kwame",
                null,
                "Mensah",
                email,
                "0240000000",
                LocalDate.now(),
                true
        );

        long generatedId = memberDao.create(newMember, 1L);

        assertTrue(generatedId > 0);

        try {
            // READ
            Member savedMember = memberDao.findById(generatedId);

            assertNotNull(savedMember);
            assertEquals("Kwame", savedMember.getFirstName());
            assertTrue(savedMember.isActive());

            // UPDATE
            Member updatedMember = new Member(
                    generatedId,
                    "Kwame",
                    null,
                    "Asare",
                    email,
                    "0241111111",
                    savedMember.getDateJoined(),
                    true
            );

            assertTrue(memberDao.update(updatedMember, 1L));

            Member retrievedMember = memberDao.findById(generatedId);

            assertNotNull(retrievedMember);
            assertEquals("Asare", retrievedMember.getLastName());
            assertEquals("0241111111", retrievedMember.getPhone());

            // DELETE (SOFT DELETE)
            assertTrue(memberDao.delete(generatedId, 1L));

            Member deactivatedMember = memberDao.findById(generatedId);

            assertNotNull(deactivatedMember);
            assertFalse(deactivatedMember.isActive());
        } finally {
            // Preserve the historical row but ensure it is not left active
            // if an assertion fails before the soft-delete assertion.
            Member remainingMember = memberDao.findById(generatedId);
            if (remainingMember != null && remainingMember.isActive()) {
                memberDao.delete(generatedId, 1L);
            }
        }
    }
}
