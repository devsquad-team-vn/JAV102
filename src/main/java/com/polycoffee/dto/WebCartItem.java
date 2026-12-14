package com.polycoffee.dto;

import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.entity.Topping;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.util.List;

/**
 * DTO mot dong mon trong gio hang Online (gom chi tiet mon va danh sach Topping).
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class WebCartItem implements Serializable {
    private static final long serialVersionUID = 1L;
    private ChiTietDonHang detail;
    private List<Topping> toppings;
}
