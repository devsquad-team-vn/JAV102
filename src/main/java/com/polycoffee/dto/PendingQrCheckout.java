package com.polycoffee.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.util.Date;

/**
 * DTO phien cho thanh toan VietQR Online truoc khi tao DON_HANG chinh thuc.
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PendingQrCheckout implements Serializable {
    private static final long serialVersionUID = 1L;
    private String maGiaoDichTam;
    private String soDienThoai;
    private Integer idKhachHang;
    private Integer idKhuyenMai;
    private String voucherCode;
    private long tongTienMon;
    private long tienGiamVoucher;
    private int diemSuDung;
    private long tienGiamDiem;
    private long tongThanhToan;
    private Date gioHenLay;
    private String phuongThucTt;
    private long createdAtMs;
}
