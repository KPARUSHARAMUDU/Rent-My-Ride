package com.p2cconnect.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.util.Date;

@Component
public class JwtTokenProvider {

    @Value("${app.jwt.secret:defaultSecretKeyThatIsAtLeast32BytesLongForHS256}")
    private String jwtSecret;

    @Value("${app.jwt.expiration-ms:900000}")
    private int jwtExpirationMs; // 15 minutes

    @Value("${app.jwt.refresh-expiration-ms:604800000}")
    private int refreshExpirationMs; // 7 days

    private SecretKey key;

    @PostConstruct
    public void init() {
        this.key = Keys.hmacShaKeyFor(jwtSecret.getBytes());
    }

    public String generateAccessToken(Authentication authentication) {
        String username = authentication.getName();
        return generateTokenFromUsername(username, jwtExpirationMs);
    }

    public String generateRefreshToken(Authentication authentication) {
        String username = authentication.getName();
        return generateTokenFromUsername(username, refreshExpirationMs);
    }

    public String generateTokenFromUsername(String username, int expirationMs) {
        Date now = new Date();
        Date expiryDate = new Date(now.getTime() + expirationMs);

        return Jwts.builder()
                .subject(username)
                .issuedAt(now)
                .expiration(expiryDate)
                .signWith(key)
                .compact();
    }

    public String getUsernameFromJwt(String token) {
        return Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload()
                .getSubject();
    }

    public boolean validateJwtToken(String authToken) {
        try {
            Jwts.parser().verifyWith(key).build().parseSignedClaims(authToken);
            return true;
        } catch (Exception ex) {
            // Log exceptions if needed
            return false;
        }
    }
}
