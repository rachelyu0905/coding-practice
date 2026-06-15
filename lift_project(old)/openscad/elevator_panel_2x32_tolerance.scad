// ===== Basic dimensions =====
panel_w = 100;
panel_h = 180;
panel_d = 40;

wall = 2.5;

// ===== Fit tolerance settings =====
// Adjust these after checking the printed tolerance_test_plate.scad results.
button_nominal_d = 16;
button_clearance = 0.3;

// TM1637 module assumptions:
// - Board size is based on the user's 42 x 24 x 12 mm module.
// - Visible display window is kept smaller than the board to leave material for mounting.
// - Mount hole inset is an editable assumption until the real board center-to-center spacing is measured.
tm1637_board_w = 42;
tm1637_board_h = 24;
tm1637_window_nominal_w = 32;
tm1637_window_nominal_h = 14;
tm1637_window_clearance_w = 1.0;
tm1637_window_clearance_h = 0.8;
tm1637_mount_hole_nominal_d = 2.2;
tm1637_mount_hole_clearance = 0.4;
tm1637_mount_hole_inset_x = 1;
tm1637_mount_hole_inset_y = 1;

led_nominal_d = 5;
led_clearance = 0.2;

// ===== Resolved opening sizes =====
btn_d = button_nominal_d + button_clearance;
disp_w = tm1637_window_nominal_w + tm1637_window_clearance_w;
disp_h = tm1637_window_nominal_h + tm1637_window_clearance_h;
tm1637_mount_hole_d = tm1637_mount_hole_nominal_d + tm1637_mount_hole_clearance;
led_d = led_nominal_d + led_clearance;

// ===== Button layout =====
btn_spacing_x = 35;
btn_spacing_y = 28;
btn_start_y = 54;
btn_led_side_gap = 4;

// ===== TM1637 layout =====
disp_y = 20;
tm1637_board_x = panel_w / 2 - tm1637_board_w / 2;
tm1637_board_y = disp_y + disp_h / 2 - tm1637_board_h / 2;

// ===== Direction LED layout =====
dir_led_side_gap = 10;
dir_led_vertical_gap = 12;

// ===== Panel mounting holes =====
mount_hole_nominal_d = 4;
mount_hole_clearance = 0.3;
mount_hole_d = mount_hole_nominal_d + mount_hole_clearance;
mount_hole_edge = 10;

// ===== Main body =====
difference() {

    cube([panel_w, panel_h, panel_d]);

    translate([wall, wall, wall])
        cube([panel_w - 2 * wall, panel_h - 2 * wall, panel_d]);

    // Button openings
    for (r = [0:3]) {
        for (c = [0:1]) {
            x = panel_w / 2 + (c == 0 ? -btn_spacing_x / 2 : btn_spacing_x / 2);
            y = btn_start_y + r * btn_spacing_y;

            translate([x, y, -1])
                cylinder(h = 10, d = btn_d, $fn = 60);

            // One 5 mm LED hole beside each floor button.
            led_x = x + (c == 0 ? -(btn_d / 2 + led_d / 2 + btn_led_side_gap) : (btn_d / 2 + led_d / 2 + btn_led_side_gap));
            translate([led_x, y, -1])
                cylinder(h = 10, d = led_d, $fn = 40);
        }
    }

    // TM1637 display window
    translate([panel_w / 2 - disp_w / 2, disp_y, -1])
        cube([disp_w, disp_h, 10]);

    // TM1637 mounting holes
    for (x = [
        tm1637_board_x + tm1637_mount_hole_inset_x,
        tm1637_board_x + tm1637_board_w - tm1637_mount_hole_inset_x
    ]) {
        for (y = [
            tm1637_board_y + tm1637_mount_hole_inset_y,
            tm1637_board_y + tm1637_board_h - tm1637_mount_hole_inset_y
        ]) {
            translate([x, y, -1])
                cylinder(h = 10, d = tm1637_mount_hole_d, $fn = 40);
        }
    }

    // Up/down indicator LEDs on the same side of TM1637
    translate([panel_w / 2 + disp_w / 2 + dir_led_side_gap, disp_y + disp_h / 2 - dir_led_vertical_gap / 2, -1])
        cylinder(h = 10, d = led_d, $fn = 40);
    translate([panel_w / 2 + disp_w / 2 + dir_led_side_gap, disp_y + disp_h / 2 + dir_led_vertical_gap / 2, -1])
        cylinder(h = 10, d = led_d, $fn = 40);

    // Panel mounting holes
    for (x = [mount_hole_edge, panel_w - mount_hole_edge]) {
        for (y = [mount_hole_edge, panel_h - mount_hole_edge]) {
            translate([x, y, -1])
                cylinder(h = 10, d = mount_hole_d, $fn = 40);
        }
    }
}
