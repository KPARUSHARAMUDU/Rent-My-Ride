package com.p2cconnect.features.auth;

import com.p2cconnect.exception.BadRequestException;
import com.p2cconnect.exception.DuplicateResourceException;
import com.p2cconnect.features.auth.dto.AuthResponse;
import com.p2cconnect.features.auth.dto.LoginRequest;
import com.p2cconnect.features.auth.dto.RefreshTokenRequest;
import com.p2cconnect.features.auth.dto.RegisterRequest;
import com.p2cconnect.features.farmer.FarmerProfileEntity;
import com.p2cconnect.features.farmer.FarmerProfileRepository;
import com.p2cconnect.features.user.UserEntity;
import com.p2cconnect.features.user.UserRepository;
import com.p2cconnect.features.user.dto.UserDto;
import com.p2cconnect.security.JwtTokenProvider;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final FarmerProfileRepository farmerProfileRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtTokenProvider jwtTokenProvider;
    private final UserDetailsService userDetailsService;

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        if (userRepository.existsByPhone(request.getPhone())) {
            throw new DuplicateResourceException("Phone number already registered");
        }
        if (request.getEmail() != null && userRepository.existsByEmail(request.getEmail())) {
            throw new DuplicateResourceException("Email already registered");
        }

        UserEntity user = new UserEntity();
        user.setFullName(request.getFullName());
        user.setPhone(request.getPhone());
        user.setEmail(request.getEmail());
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        
        try {
            user.setRole(UserEntity.Role.valueOf(request.getRole().toUpperCase()));
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("Invalid role");
        }

        user = userRepository.save(user);

        if (user.getRole() == UserEntity.Role.FARMER) {
            FarmerProfileEntity profile = new FarmerProfileEntity();
            profile.setUser(user);
            profile.setFarmName(request.getFarmName());
            profile.setFarmSizeAcres(request.getFarmSizeAcres());
            if (request.getFarmingType() != null) {
                profile.setFarmingType(FarmerProfileEntity.FarmingType.valueOf(request.getFarmingType().toUpperCase()));
            }
            farmerProfileRepository.save(profile);
        }

        Authentication authentication = new UsernamePasswordAuthenticationToken(user, null, user.getAuthorities());
        
        return createAuthResponse(authentication, user);
    }

    public AuthResponse login(LoginRequest request) {
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.getPhone(), request.getPassword())
        );

        UserEntity user = (UserEntity) authentication.getPrincipal();
        return createAuthResponse(authentication, user);
    }

    public AuthResponse refreshToken(RefreshTokenRequest request) {
        if (jwtTokenProvider.validateJwtToken(request.getRefreshToken())) {
            String username = jwtTokenProvider.getUsernameFromJwt(request.getRefreshToken());
            UserDetails userDetails = userDetailsService.loadUserByUsername(username);
            
            Authentication authentication = new UsernamePasswordAuthenticationToken(userDetails, null, userDetails.getAuthorities());
            return createAuthResponse(authentication, (UserEntity) userDetails);
        }
        throw new BadRequestException("Invalid refresh token");
    }

    private AuthResponse createAuthResponse(Authentication authentication, UserEntity user) {
        String accessToken = jwtTokenProvider.generateAccessToken(authentication);
        String refreshToken = jwtTokenProvider.generateRefreshToken(authentication);

        UserDto userDto = UserDto.builder()
                .id(user.getId())
                .fullName(user.getFullName())
                .email(user.getEmail())
                .phone(user.getPhone())
                .role(user.getRole().name())
                .build();

        return AuthResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .tokenType("Bearer")
                .user(userDto)
                .build();
    }
}
