package com.nerfex.skywallet.service;

import com.nerfex.skywallet.dto.UserRegistrationDTO;
import com.nerfex.skywallet.exception.ResourceNotFoundException;
import com.nerfex.skywallet.model.User;
import com.nerfex.skywallet.model.Wallet;
import com.nerfex.skywallet.repository.UserRepository;
import com.nerfex.skywallet.repository.WalletRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
public class UserService {

    private final UserRepository userRepository;
    private final WalletRepository walletRepository;

    @Transactional(readOnly = true)
    public User findById(UUID id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User", "id", id));
    }

    @Transactional(readOnly = true)
    public User findByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("User", "email", email));
    }

    @Transactional
    public User registerUser(UserRegistrationDTO dto) {
        if (userRepository.existsByEmail(dto.getEmail())) {
            throw new IllegalArgumentException("Email already registered");
        }

        User user = User.builder()
                .email(dto.getEmail())
                .passwordHash(dto.getPassword()) // TODO: BCrypt hashing
                .firstName(dto.getFirstName())
                .lastName(dto.getLastName())
                .currency(dto.getCurrency() != null ? dto.getCurrency() : "USD")
                .build();

        User savedUser = userRepository.save(user);
        log.info("User registered with ID: {}", savedUser.getId());

        // Create default wallet
        Wallet defaultWallet = Wallet.builder()
                .name("Primary Wallet")
                .balance(BigDecimal.ZERO)
                .currency(savedUser.getCurrency())
                .isDefault(true)
                .user(savedUser)
                .build();

        walletRepository.save(defaultWallet);
        log.info("Default wallet created for user: {}", savedUser.getId());

        return savedUser;
    }
}
