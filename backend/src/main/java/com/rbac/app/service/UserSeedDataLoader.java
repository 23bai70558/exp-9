package com.rbac.app.service;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.rbac.app.model.UserEntity;
import com.rbac.app.repository.UserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Component;

import java.io.InputStream;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Component that loads seed data users on application startup
 */
@Component
public class UserSeedDataLoader implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(UserSeedDataLoader.class);

    private final UserRepository userRepository;
    private final BCryptPasswordEncoder passwordEncoder;

    // Constructor (replaces @RequiredArgsConstructor)
    public UserSeedDataLoader(UserRepository userRepository,
                              BCryptPasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public void run(String... args) throws Exception {
        ObjectMapper mapper = new ObjectMapper();
        InputStream inputStream = getClass().getResourceAsStream("/seed-data/users.json");

        if (inputStream != null) {
            List<UserEntity> seedUsers = mapper.readValue(
                    inputStream,
                    new TypeReference<List<UserEntity>>() {}
            );

            log.info("Loading {} seed users...", seedUsers.size());

            for (UserEntity user : seedUsers) {
                if (!userRepository.existsByUsername(user.getUsername())) {

                    user.setPassword(passwordEncoder.encode(user.getPassword()));
                    userRepository.save(user);

                    log.info("Created user: {} with roles: {}", user.getUsername(), user.getRoles());
                } else {
                    log.info("User {} already exists, skipping", user.getUsername());
                }
            }
        } else {
            log.warn("Seed data file not found at /seed-data/users.json");
        }
    }
}