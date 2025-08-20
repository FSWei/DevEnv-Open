package com.devenv.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 镜像源DTO
 */
@Data
public class MirrorSourceDTO {
    private Long id;
    private Long softwareId;
    private String name;
    private String baseUrl;
    private String region;
    private Integer priority;
    private String status;
    private LocalDateTime lastCheckTime;
    private BigDecimal speedScore;
    private BigDecimal reliabilityScore;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
