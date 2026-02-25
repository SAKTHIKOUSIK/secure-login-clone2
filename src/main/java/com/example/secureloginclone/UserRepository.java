package com.example.secureloginclone;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    User findByUsername(String username);

    @org.springframework.data.jpa.repository.Query(value = "SELECT fn_login_verify(:username, :clientHash, :salt, :itno, :sessionId, :ipAddress)", nativeQuery = true)
    String loginVerify(
        @org.springframework.data.repository.query.Param("username") String username, 
        @org.springframework.data.repository.query.Param("clientHash") String clientHash, 
        @org.springframework.data.repository.query.Param("salt") String salt, 
        @org.springframework.data.repository.query.Param("itno") int itno, 
        @org.springframework.data.repository.query.Param("sessionId") String sessionId, 
        @org.springframework.data.repository.query.Param("ipAddress") String ipAddress
    );
}
