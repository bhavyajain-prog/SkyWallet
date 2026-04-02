package com.nerfex.skywallet.model.enums;

public enum AllocationMode {
    HARD,   // Transactions blocked if exceeding allocated_amount (default)
    SOFT    // Allocation is advisory only — spending can exceed the limit
}
