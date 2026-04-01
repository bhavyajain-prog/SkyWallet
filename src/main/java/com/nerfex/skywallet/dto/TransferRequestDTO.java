package com.nerfex.skywallet.dto;

import lombok.Data;

@Data
public class TransferRequestDTO {
    private Long toWalletId;
    private double amount;
    private String description;
}
