package com.rbac.app.repository;

import com.rbac.app.model.UserEntity;
import org.springframework.stereotype.Repository;

import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

/**
 * In-memory repository for user storage and retrieval
 */
@Repository
public class UserRepository {
    private final Map<String, UserEntity> users = new HashMap<>();

    public void save(UserEntity user) {
        users.put(user.getUsername(), user);
    }

    public Optional<UserEntity> findByUsername(String username) {
        return Optional.ofNullable(users.get(username));
    }

    public Map<String, UserEntity> findAll() {
        return new HashMap<>(users);
    }

    public void deleteByUsername(String username) {
        users.remove(username);
    }

    public boolean existsByUsername(String username) {
        return users.containsKey(username);
    }

    public void clear() {
        users.clear();
    }
}
