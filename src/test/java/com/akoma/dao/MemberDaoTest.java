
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

        System.out.println("Members retrieved: " + members.size());
    }

    @Test
    void shouldRetrieveMemberById() throws SQLException {

        MemberDao memberDao = new MemberDao();

        Member member = memberDao.findById(12);

        assertNotNull(member);
        assertEquals("Esi", member.getFirstName());
        assertEquals("Quaye", member.getLastName());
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

        boolean updated = memberDao.update(updatedMember, 1L);

        assertTrue(updated);

        Member retrievedMember = memberDao.findById(generatedId);

        assertNotNull(retrievedMember);
        assertEquals("Asare", retrievedMember.getLastName());
        assertEquals("0241111111", retrievedMember.getPhone());

        // DELETE (SOFT DELETE)
        boolean deleted = memberDao.delete(generatedId, 1L);

        assertTrue(deleted);

        Member deactivatedMember = memberDao.findById(generatedId);

        assertNotNull(deactivatedMember);
        assertFalse(deactivatedMember.isActive());

        System.out.println("Member CRUD operations completed successfully.");
    }
}
