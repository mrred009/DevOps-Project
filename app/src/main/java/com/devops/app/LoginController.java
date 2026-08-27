package com.devops.app;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class LoginController {

    private final UserService userService;

    public LoginController(UserService userService) {
        this.userService = userService;
    }

    @PostMapping("/login")
    public ResponseEntity<String> login(@RequestBody LoginRequest request) {

        return userService.findByEmail(request.getEmail())
                .map(user -> {

                    boolean validPassword =
                            userService.verifyPassword(
                                    request.getPassword(),
                                    user.getPassword()
                            );

                    if (validPassword) {
                        return ResponseEntity.ok("Login successful");
                    }

                    return ResponseEntity.status(401)
                            .body("Invalid email or password");
                })
                .orElse(
                    ResponseEntity.status(401)
                            .body("Invalid email or password")
                );
    }
}
