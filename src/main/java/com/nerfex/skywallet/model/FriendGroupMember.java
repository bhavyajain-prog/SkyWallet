package com.nerfex.skywallet.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.nerfex.skywallet.model.enums.GroupMemberRole;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "friend_group_members")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FriendGroupMember {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "group_id", nullable = false)
    @JsonIgnore
    private FriendGroup group;

    /**
     * The member as a registered SkyWallet user (mutually exclusive with contact).
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    /**
     * The member as an external contact (mutually exclusive with user).
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "contact_id")
    private Contact contact;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    @Builder.Default
    private GroupMemberRole role = GroupMemberRole.MEMBER;

    @Column(name = "joined_at", nullable = false, updatable = false)
    private LocalDateTime joinedAt;

    // ── Lifecycle ──

    @PrePersist
    protected void onCreate() {
        joinedAt = LocalDateTime.now();
    }
}
