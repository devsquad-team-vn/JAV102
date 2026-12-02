package com.polycoffee.entity;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Model thong ke Top 5 do uong ban chay nhat (sp_top_5_best_selling_drinks - Slide 6 / Lab 6).
 *
 * @author Quý (Nhóm PolyCoffee - JAV102)
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BestSellingDrink {
    private Integer idSanPham;
    private String maSanPham;
    private String tenSanPham;
    private Integer tongLyBanRa;
    private Long doanhSoMon;
}
