package com.devenv.dto;

import lombok.Data;

/**
 * 用户统计信息 DTO
 */
@Data
public class UserStats {
    private Long totalUsers;
    private Long activeUsers;
    private Long newUsersToday;
    private Long newUsersThisWeek;
    private Long newUsersThisMonth;
    private Double averageActivityScore;
}
