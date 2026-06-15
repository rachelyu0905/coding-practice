                                        // ===== 基本參數 =====
panel_w = 100;
panel_h = 180;
panel_d = 40;

wall = 2.5;

// 按鈕
btn_d = 16;
btn_spacing_x = 35;
btn_spacing_y = 28;
btn_start_y = 54;

// 顯示器 (TM1637)
disp_w = 50;
disp_h = 20;
disp_y = 20;

// LED
led_d = 5;
dir_led_side_gap = 10;
dir_led_vertical_gap = 12;

// 面板固定孔
mount_hole_d = 4;
mount_hole_edge = 10;

// ===== 主體 =====
difference() {

    // 外殼
    cube([panel_w, panel_h, panel_d]);

    // 內部挖空
    translate([wall, wall, wall])
        cube([panel_w-2*wall, panel_h-2*wall, panel_d]);

    // ===== 按鈕孔 =====
    for (r = [0:3]) {
        for (c = [0:1]) {

            x = panel_w/2 + (c==0 ? -btn_spacing_x/2 : btn_spacing_x/2);
            y = btn_start_y + r * btn_spacing_y;

            translate([x, y, -1])
                cylinder(h=10, d=btn_d, $fn=60);
        }
    }

    // ===== 顯示器開孔 =====
    translate([panel_w/2 - disp_w/2, disp_y, -1])
        cube([disp_w, disp_h, 10]);

    // ===== 方向 LED 孔 =====
    // TM1637 同側上下各一顆，之後可作為上行/下行指示燈
    translate([panel_w/2 + disp_w/2 + dir_led_side_gap, disp_y + disp_h/2 - dir_led_vertical_gap/2, -1])
        cylinder(h=10, d=led_d, $fn=40);
    translate([panel_w/2 + disp_w/2 + dir_led_side_gap, disp_y + disp_h/2 + dir_led_vertical_gap/2, -1])
        cylinder(h=10, d=led_d, $fn=40);

    // ===== 面板固定孔 =====
    for (x = [mount_hole_edge, panel_w - mount_hole_edge]) {
        for (y = [mount_hole_edge, panel_h - mount_hole_edge]) {
            translate([x, y, -1])
                cylinder(h=10, d=mount_hole_d, $fn=40);
        }
    }
}


