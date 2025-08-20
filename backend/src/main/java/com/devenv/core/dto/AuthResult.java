package com.devenv.core.dto;

import lombok.Data;

/**
 * 认证结果 DTO
 */
@Data
public class AuthResult {
    private boolean success;
    private String token;
    private String message;
    private UserInfo userInfo;
}
