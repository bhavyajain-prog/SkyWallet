package com.nerfex.skywallet.repository;

import com.nerfex.skywallet.model.LedgerEntry;
import com.nerfex.skywallet.model.enums.LedgerEntryType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

@Repository
public interface LedgerEntryRepository extends JpaRepository<LedgerEntry, UUID> {

    List<LedgerEntry> findByUserId(UUID userId);

    List<LedgerEntry> findByUserIdAndIsSettledFalse(UUID userId);

    List<LedgerEntry> findByUserIdAndContactId(UUID userId, UUID contactId);

    List<LedgerEntry> findByUserIdAndType(UUID userId, LedgerEntryType type);

    /**
     * Net balance with a specific contact.
     * Positive = they owe me more. Negative = I owe them more.
     */
    @Query("SELECT COALESCE(SUM(CASE WHEN le.type = 'CREDIT' THEN le.amount ELSE -le.amount END), 0) " +
           "FROM LedgerEntry le WHERE le.user.id = :userId AND le.contact.id = :contactId AND le.isSettled = false")
    BigDecimal computeNetBalance(@Param("userId") UUID userId, @Param("contactId") UUID contactId);

    /**
     * Total unsettled debts (I owe others).
     */
    @Query("SELECT COALESCE(SUM(le.amount), 0) FROM LedgerEntry le " +
           "WHERE le.user.id = :userId AND le.type = 'DEBT' AND le.isSettled = false")
    BigDecimal computeTotalDebts(@Param("userId") UUID userId);

    /**
     * Total unsettled credits (others owe me).
     */
    @Query("SELECT COALESCE(SUM(le.amount), 0) FROM LedgerEntry le " +
           "WHERE le.user.id = :userId AND le.type = 'CREDIT' AND le.isSettled = false")
    BigDecimal computeTotalCredits(@Param("userId") UUID userId);
}
