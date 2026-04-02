package com.nerfex.skywallet.repository;

import com.nerfex.skywallet.model.ExpenseSplit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface ExpenseSplitRepository extends JpaRepository<ExpenseSplit, UUID> {

    List<ExpenseSplit> findByGroupExpenseId(UUID groupExpenseId);

    List<ExpenseSplit> findByMemberId(UUID memberId);

    List<ExpenseSplit> findByMemberIdAndIsSettledFalse(UUID memberId);
}
