package com.ecom.authservice.config;

import com.ecom.authservice.models.User;
import com.ecom.authservice.repositories.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
public class DataInitializer implements CommandLineRunner {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) throws Exception {
        // Create admin user if it doesn't exist
        if (userRepository.findByUsername("admin").isEmpty()) {
            User admin = new User();
            admin.setUsername("admin");
            admin.setPassword(passwordEncoder.encode("admin123"));
            admin.setEmail("admin@ecom.com");
            admin.setFirstName("Admin");
            admin.setLastName("User");
            admin.setRoles("ROLE_ADMIN");
            userRepository.save(admin);
            System.out.println("Admin user created: username=admin, password=admin123");
        }

        // Create test user if it doesn't exist
        if (userRepository.findByUsername("testuser").isEmpty()) {
            User testUser = new User();
            testUser.setUsername("testuser");
            testUser.setPassword(passwordEncoder.encode("test123"));
            testUser.setEmail("test@ecom.com");
            testUser.setFirstName("Test");
            testUser.setLastName("User");
            testUser.setRoles("ROLE_USER");
            userRepository.save(testUser);
            System.out.println("Test user created: username=testuser, password=test123");
        }
    }
}