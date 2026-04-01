package com.nerfex.skywallet.repository;

import com.nerfex.skywallet.model.Category;
import com.nerfex.skywallet.model.enums.TransactionType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface CategoryRepository extends JpaRepository<Category, UUID> {

    /** All categories visible to a user: system categories + their own custom ones. */
    @Query("SELECT c FROM Category c WHERE c.isSystem = true OR c.user.id = :userId")
    List<Category> findAllForUser(@Param("userId") UUID userId);

    List<Category> findByIsSystemTrue();

    List<Category> findByUserId(UUID userId);

    List<Category> findByType(TransactionType type);
}
