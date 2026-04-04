package com.nerfex.skywallet.service;

import com.nerfex.skywallet.dto.user.UserRegistrationDTO;
import com.nerfex.skywallet.exception.ResourceNotFoundException;
import com.nerfex.skywallet.model.Account;
import com.nerfex.skywallet.model.User;
import com.nerfex.skywallet.model.Wallet;
import com.nerfex.skywallet.model.enums.AllocationMode;
import com.nerfex.skywallet.repository.AccountRepository;
import com.nerfex.skywallet.repository.UserRepository;
import com.nerfex.skywallet.repository.WalletRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.UUID;

@Service
@Slf4j
public class UserService {

    private final UserRepository userRepository;
    private final AccountRepository accountRepository;
    private final WalletRepository walletRepository;
    private final PasswordEncoder passwordEncoder;

    public UserService(UserRepository userRepository,
                       AccountRepository accountRepository,
                       WalletRepository walletRepository,
                       PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.accountRepository = accountRepository;
        this.walletRepository = walletRepository;
        this.passwordEncoder = passwordEncoder;
    }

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

        // Auto-generate username from email prefix if not provided
        String username = dto.getUsername();
        if (username == null || username.isBlank()) {
            username = dto.getEmail().split("@")[0];
        }

        // Ensure username uniqueness — append random suffix if collides
        String baseUsername = username;
        int attempt = 0;
        while (userRepository.existsByUsername(username)) {
            attempt++;
            username = baseUsername + attempt;
        }

        User user = User.builder()
                .email(dto.getEmail())
                .username(username)
                .phone(dto.getPhone())
                .passwordHash(passwordEncoder.encode(dto.getPassword()))
                .firstName(dto.getFirstName())
                .lastName(dto.getLastName())
                .currency(dto.getCurrency() != null ? dto.getCurrency() : "USD")
                .build();

        User savedUser = userRepository.save(user);
        log.info("User registered: {} ({})", savedUser.getEmail(), savedUser.getUsername());

        // Create default account
        Account defaultAccount = Account.builder()
                .user(savedUser)
                .name("Personal")
                .description("Your primary account")
                .currency(savedUser.getCurrency())
                .isDefault(true)
                .build();

        Account savedAccount = accountRepository.save(defaultAccount);
        log.info("Default account created for user: {}", savedUser.getId());

        // Create default wallet partition within the account
        Wallet defaultWallet = Wallet.builder()
                .user(savedUser)
                .account(savedAccount)
                .name("General")
                .description("Default partition")
                .balance(BigDecimal.ZERO)
                .allocatedAmount(BigDecimal.ZERO)
                .allocationMode(AllocationMode.HARD)
                .currency(savedUser.getCurrency())
                .isDefault(true)
                .build();

        walletRepository.save(defaultWallet);
        log.info("Default wallet partition created for user: {}", savedUser.getId());

        return savedUser;
    }
}
