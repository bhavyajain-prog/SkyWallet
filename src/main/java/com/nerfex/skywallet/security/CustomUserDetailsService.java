package com.nerfex.skywallet.security;

import com.nerfex.skywallet.model.User;
import com.nerfex.skywallet.repository.UserRepository;
import org.jspecify.annotations.NonNull;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

/**
 * Bridges JPA User entity with Spring Security's UserDetails contract.
 * Returns {@link UserPrincipal} instances for authentication flows.
 */
@Service
public class CustomUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    public CustomUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    /**
     * Used by Spring Security's AuthenticationManager during login.
     * Identifier can be email or username.
     */
    @Override
    @NonNull
    public UserDetails loadUserByUsername(@NonNull String identifier) throws UsernameNotFoundException {
        User user = userRepository.findByEmailOrUsername(identifier, identifier)
                .orElseThrow(() -> new UsernameNotFoundException(
                        "User not found with email or username: " + identifier));

        return UserPrincipal.from(user);
    }

}
