package com.devenv.dto;

import lombok.Data;

/**
 * 软件统计信息 DTO
 */
@Data
public class SoftwareStats {
    private Long totalSoftware;
    private Long activeSoftware;
    private Long newSoftwareToday;
    private Long newSoftwareThisWeek;
    private Long newSoftwareThisMonth;
    private Double averageRating;
}
