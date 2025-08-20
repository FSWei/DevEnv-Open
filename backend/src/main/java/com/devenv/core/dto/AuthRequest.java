package com.devenv.core.dto;

import lombok.Data;

/**
 * 认证请求 DTO
 */
@Data
public class AuthRequest {
    private String username;
    private String password;
    private String authType;
    private String provider;
}
