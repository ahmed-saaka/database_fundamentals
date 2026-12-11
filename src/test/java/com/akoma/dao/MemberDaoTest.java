
package com.akoma.dao;

import com.akoma.dao.MemberDao;
import com.akoma.model.Member;

import org.junit.jupiter.api.Test;

import java.sql.SQLException;
import java.util.List;


import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class MemberDaoTest {

    @Test
    void shouldRetrieveAllMembers() throws SQLException {

        MemberDao memberDao = new MemberDao();

        List<Member> members = memberDao.findAll();

        assertNotNull(members);
        assertTrue(members.size() >= 0);

        System.out.println("Members retrieved: " + members.size());

        for (Member member : members) {
            System.out.println(
                    member.getMemberId() + " - "
                            + member.getFirstName() + " "
                            + member.getLastName()
            );
        }


        
    }


@Test
void shouldRetrieveMemberById() throws SQLException {

    MemberDao memberDao = new MemberDao();

    Member member = memberDao.findById(12);

    assertNotNull(member);
    assertEquals("Esi", member.getFirstName());
    assertEquals("Quaye", member.getLastName());

    System.out.println(
            "Member found: " + member.getFirstName()
                    + " " + member.getLastName()
    );
}



@Test
void shouldReturnNullWhenMemberDoesNotExist() throws SQLException {

    MemberDao memberDao = new MemberDao();

    Member member = memberDao.findById(99999);

    assertNull(member);
}


}
