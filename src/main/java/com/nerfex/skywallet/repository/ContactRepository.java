package com.nerfex.skywallet.repository;

import com.nerfex.skywallet.model.Contact;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface ContactRepository extends JpaRepository<Contact, UUID> {

    List<Contact> findByUserId(UUID userId);

    Optional<Contact> findByIdAndUserId(UUID id, UUID userId);

    Optional<Contact> findByUserIdAndEmail(UUID userId, String email);

    List<Contact> findByLinkedUserId(UUID linkedUserId);

    boolean existsByUserIdAndEmail(UUID userId, String email);
}
