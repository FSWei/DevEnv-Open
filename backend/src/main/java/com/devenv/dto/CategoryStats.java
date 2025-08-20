package com.devenv.dto;

import lombok.Data;

/**
 * 分类统计信息 DTO
 */
@Data
public class CategoryStats {
    private String categoryName;
    private Long softwareCount;
    private Long totalDownloads;
    private Double averageRating;
}
