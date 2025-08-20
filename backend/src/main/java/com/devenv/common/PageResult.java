package com.devenv.common;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.util.List;

/**
 * 分页结果类
 * 提供统一的分页数据格式
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PageResult<T> {
    
    /**
     * 数据列表
     */
    private List<T> records;
    
    /**
     * 总记录数
     */
    private long total;
    
    /**
     * 当前页
     */
    private long current;
    
    /**
     * 每页大小
     */
    private long size;
    
    /**
     * 总页数
     */
    private long pages;
    
    /**
     * 是否有下一页
     */
    private boolean hasNext;
    
    /**
     * 是否有上一页
     */
    private boolean hasPrevious;

    /**
     * 构造分页结果
     */
    public static <T> PageResult<T> of(List<T> records, long total, long current, long size) {
        PageResult<T> pageResult = new PageResult<>();
        pageResult.records = records;
        pageResult.total = total;
        pageResult.current = current;
        pageResult.size = size;
        pageResult.pages = (total + size - 1) / size; // 计算总页数
        pageResult.hasNext = current < pageResult.pages;
        pageResult.hasPrevious = current > 1;
        return pageResult;
    }

    /**
     * Spring Data分页转换
     */
    public static <T> PageResult<T> of(org.springframework.data.domain.Page<T> page) {
        return of(
            page.getContent(),
            page.getTotalElements(),
            page.getNumber() + 1, // Spring Data页码从0开始，转换为从1开始
            page.getSize()
        );
    }

    /**
     * 空分页结果
     */
    public static <T> PageResult<T> empty() {
        return of(List.of(), 0, 1, 10);
    }
}
