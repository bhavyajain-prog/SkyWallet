package com.nerfex.skywallet.model.enums;

/**
 * enum: Type of transaction for split-wise module
 * - DEBT: I owe them (to be given)
 * - CREDIT: They owe me (to be received)
 *
 * @author nerfex
 */
public enum LedgerEntryType {
    DEBT,
    CREDIT
}
