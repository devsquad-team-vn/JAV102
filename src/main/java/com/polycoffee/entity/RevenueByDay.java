package com.polycoffee.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.Date;

/**
 * Model thong ke doanh thu theo ngay (sp_revenue_by_day - Slide 6 / Lab 6).
 *
 * @author Quý (Nhóm PolyCoffee - JAV102)
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RevenueByDay {
    private Date ngay;
    private Integer soDonHoanTat;
    private Long doanhThu;
}
