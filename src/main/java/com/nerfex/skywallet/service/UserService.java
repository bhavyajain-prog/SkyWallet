package com.nerfex.skywallet.service;

import com.nerfex.skywallet.dto.UserRegistrationDTO;
import com.nerfex.skywallet.exception.UserNotFoundException;
import com.nerfex.skywallet.model.User;
import com.nerfex.skywallet.model.Wallet;
import com.nerfex.skywallet.repository.UserRepository;
import com.nerfex.skywallet.repository.WalletRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final WalletRepository walletRepository;

    public UserService(UserRepository userRepository, WalletRepository walletRepository) {
        this.userRepository = userRepository;
        this.walletRepository = walletRepository;
    }

    public User findById(Long id) {
        return userRepository.findById(id).orElseThrow(() -> new UserNotFoundException("ID", id));
    }

    public User findByUsername(String username) {
        return userRepository.findByUsername(username).orElseThrow(() -> new UserNotFoundException("Username", username));
    }

    public User findByEmail(String email) {
        return userRepository.findByEmail(email).orElseThrow(() -> new UserNotFoundException("Email", email));
    }

    @Transactional
    public User registerUser(UserRegistrationDTO registrationDTO) {
        if (userRepository.existsByUsername(registrationDTO.getUsername())) {
            throw new RuntimeException("Username already exists");
        }

        User user = new User();
        user.setUsername(registrationDTO.getUsername());
        user.setEmail(registrationDTO.getEmail());
        user.setPassword(registrationDTO.getPassword());
        user.setPhone(registrationDTO.getPhone());
        String name = registrationDTO.getFirstName() + registrationDTO.getLastName();
        user.setName(name);

        User savedUser = userRepository.save(user);

        Wallet defaultWallet = new Wallet();
        defaultWallet.setName("Primary Wallet");
        defaultWallet.setBalance(0.0);
        defaultWallet.setUser(savedUser);

        walletRepository.save(defaultWallet);
//        user.getWallets().add(defaultWallet);

        return savedUser;
    }
}
