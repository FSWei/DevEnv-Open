package com.devenv.core.dto;

import lombok.Data;

/**
 * 用户信息 DTO
 */
@Data
public class UserInfo {
    private Long id;
    private String username;
    private String email;
    private String nickname;
    private String avatar;
    private String role;
}
