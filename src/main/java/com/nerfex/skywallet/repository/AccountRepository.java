package com.nerfex.skywallet.repository;

import com.nerfex.skywallet.model.Account;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface AccountRepository extends JpaRepository<Account, UUID> {

    List<Account> findByUserId(UUID userId);

    Optional<Account> findByIdAndUserId(UUID id, UUID userId);

    Optional<Account> findByUserIdAndIsDefaultTrue(UUID userId);

    /**
     * Computed account balance = SUM of all its wallet partition balances.
     */
    @Query("SELECT COALESCE(SUM(w.balance), 0) FROM Wallet w WHERE w.account.id = :accountId")
    BigDecimal computeAccountBalance(@Param("accountId") UUID accountId);
}
