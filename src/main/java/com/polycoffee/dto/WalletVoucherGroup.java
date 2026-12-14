package com.polycoffee.dto;

import com.polycoffee.entity.ViVoucherKhachHang;

import java.io.Serializable;
import java.util.Date;

/**
 * DTO nhom cac the Voucher giong nhau trong Vi Voucher (hien thi xep chong xN).
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class WalletVoucherGroup implements Serializable {
    private static final long serialVersionUID = 1L;
    private final ViVoucherKhachHang sample;
    private int quantity;
    private Date earliestExpiry;

    public WalletVoucherGroup(ViVoucherKhachHang first) {
        this.sample = first;
        this.quantity = 1;
        this.earliestExpiry = first.getNgayHetHan();
    }

    public void add(ViVoucherKhachHang w) {
        this.quantity++;
        if (w != null && w.getNgayHetHan() != null
                && (this.earliestExpiry == null || w.getNgayHetHan().before(this.earliestExpiry))) {
            this.earliestExpiry = w.getNgayHetHan();
        }
    }

    public ViVoucherKhachHang getSample() {
        return sample;
    }

    public int getQuantity() {
        return quantity;
    }

    public Date getEarliestExpiry() {
        return earliestExpiry;
    }

    public Integer getIdKhuyenMai() {
        return sample != null ? sample.getIdKhuyenMai() : null;
    }

    public String getTrangThai() {
        return sample != null ? sample.getTrangThai() : null;
    }

    public String getNguonNhan() {
        return sample != null ? sample.getNguonNhan() : null;
    }
}
