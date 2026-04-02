package com.nerfex.skywallet.repository;

import com.nerfex.skywallet.model.GroupExpense;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface GroupExpenseRepository extends JpaRepository<GroupExpense, UUID> {

    List<GroupExpense> findByGroupIdOrderByExpenseDateDesc(UUID groupId);

    List<GroupExpense> findByPaidByMemberId(UUID memberId);
}
