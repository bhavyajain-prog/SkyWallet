package com.nerfex.skywallet.controller;

import com.nerfex.skywallet.dto.UserRegistrationDTO;
import com.nerfex.skywallet.model.User;
import com.nerfex.skywallet.service.UserService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping("/{id}")
    public ResponseEntity<User> findById(@PathVariable Long id) {
        User user = userService.findById(id);
        return ResponseEntity.ok(user);
    }

//    @GetMapping("/{username}")
//    public ResponseEntity<User> findByUsername(@PathVariable String username) {
//        User user = userService.findByUsername(username);
//        return ResponseEntity.ok(user);
//    }
//
//    @GetMapping("/{email}")
//    public ResponseEntity<User> findByEmail(@PathVariable String email) {
//        User user = userService.findByEmail(email);
//        return ResponseEntity.ok(user);
//    }

    @GetMapping("/search")
    public ResponseEntity<User> searchUser(@RequestParam(required = false) String username, @RequestParam(required = false) String email) {
        if (username!=null) {
            return ResponseEntity.ok(userService.findByUsername(username));
        } else if (email!=null) {
            return ResponseEntity.ok(userService.findByEmail(email));
        } else {
            throw new IllegalArgumentException("Username or Email required");
        }
    }

    @PostMapping("/register")
    public ResponseEntity<User> register(@RequestBody UserRegistrationDTO userDTO) {
        User registeredUser = userService.registerUser(userDTO);
        return new ResponseEntity<>(registeredUser, HttpStatus.CREATED);
    }

}
