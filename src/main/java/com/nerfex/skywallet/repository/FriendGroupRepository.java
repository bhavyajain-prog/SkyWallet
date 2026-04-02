package com.nerfex.skywallet.repository;

import com.nerfex.skywallet.model.FriendGroup;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface FriendGroupRepository extends JpaRepository<FriendGroup, UUID> {

    List<FriendGroup> findByCreatedById(UUID createdById);

    /**
     * Find all groups a user is a member of (including groups they didn't create).
     */
    @Query("SELECT DISTINCT fg FROM FriendGroup fg JOIN fg.members m WHERE m.user.id = :userId")
    List<FriendGroup> findGroupsByMemberUserId(@Param("userId") UUID userId);
}
