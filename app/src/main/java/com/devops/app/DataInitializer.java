package com.devops.app;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class DataInitializer {

    @Bean
    CommandLineRunner initializeUser(
            UserRepository userRepository,
            UserService userService) {

        return args -> {

            String email = "test@example.com";
            String testPassword = System.getenv("TEST_USER_PASSWORD");

            if (testPassword == null || testPassword.isBlank()) {
                return;
            }

            if (userRepository.findByEmail(email).isEmpty()) {
                User user = new User(
                        email,
                        userService.encodePassword(testPassword)
                );

                userRepository.save(user);

                System.out.println("Test user created: " + email);
            }
        };
    }
}
