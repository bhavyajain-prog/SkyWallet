package com.nerfex.skywallet.repository;

import com.nerfex.skywallet.model.FriendGroupMember;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface FriendGroupMemberRepository extends JpaRepository<FriendGroupMember, UUID> {

    List<FriendGroupMember> findByGroupId(UUID groupId);

    Optional<FriendGroupMember> findByGroupIdAndUserId(UUID groupId, UUID userId);

    Optional<FriendGroupMember> findByGroupIdAndContactId(UUID groupId, UUID contactId);

    boolean existsByGroupIdAndUserId(UUID groupId, UUID userId);

    boolean existsByGroupIdAndContactId(UUID groupId, UUID contactId);
}
