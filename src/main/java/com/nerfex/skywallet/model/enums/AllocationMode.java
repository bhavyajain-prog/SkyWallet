package com.nerfex.skywallet.model.enums;

/**
 * enum: type of allocation to a partition in an account
 * - HARD: Transactions blocked if exceeding allocated_amount (default)
 * - SOFT: Allocation is advisory only — spending can exceed the limit
 *
 * @author nerfex
 */
public enum AllocationMode {
    HARD,
    SOFT
}
