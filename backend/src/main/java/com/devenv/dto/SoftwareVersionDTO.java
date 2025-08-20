package com.devenv.dto;

import lombok.Data;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 软件版本DTO
 */
@Data
public class SoftwareVersionDTO {
    private Long id;
    private Long softwareId;
    private String version;
    private LocalDate releaseDate;
    private String downloadPath;
    private Long fileSize;
    private Boolean isLatest;
    private String changelog;
    private String systemRequirements;
    private String status;
    private String checksumMd5;
    private String checksumSha256;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
