// Tolerance test plate for elevator panel parts
// Units: millimeters

$fn = 64;

plate_w = 110;
plate_h = 70;
plate_t = 4;

label_depth = 0.6;
label_size = 4;

// Button hole tests
button_nominal_d = 16;
button_test_ds = [16.0, 16.3, 16.6];

// 5 mm LED hole tests
led_nominal_d = 5;
led_test_ds = [5.0, 5.2, 5.4];

// TM1637 window tests
tm1637_nominal = [50, 20];
tm1637_test_sizes = [
    [50.0, 20.0],
    [50.5, 20.5],
    [51.0, 21.0]
];

module engraved_label(txt, pos, size = label_size) {
    translate([pos[0], pos[1], plate_t - label_depth])
        linear_extrude(height = label_depth + 0.2)
            text(txt, size = size, halign = "center", valign = "center");
}

module button_test_row() {
    x_positions = [20, 55, 90];

    for (i = [0:len(button_test_ds) - 1]) {
        d = button_test_ds[i];
        x = x_positions[i];

        translate([x, 18, -0.1])
            cylinder(h = plate_t + 0.2, d = d);
        engraved_label(str(d, "mm"), [x, 34]);
    }

    engraved_label("Button holes", [plate_w / 2, 8], 4.5);
}

module led_test_row() {
    x_positions = [20, 55, 90];

    for (i = [0:len(led_test_ds) - 1]) {
        d = led_test_ds[i];
        x = x_positions[i];

        translate([x, 48, -0.1])
            cylinder(h = plate_t + 0.2, d = d);
        engraved_label(str(d, "mm"), [x, 61]);
    }

    engraved_label("LED holes", [plate_w / 2, 40], 4.5);
}

module tm1637_test_windows() {
    x_positions = [20, 55, 90];

    for (i = [0:len(tm1637_test_sizes) - 1]) {
        size_xy = tm1637_test_sizes[i];
        x = x_positions[i];

        translate([x - size_xy[0] / 2, plate_h - 24 - size_xy[1] / 2])
            square(size_xy);
    }
}

module tm1637_labels() {
    labels = ["50x20", "50.5x20.5", "51x21"];
    x_positions = [20, 55, 90];

    for (i = [0:len(labels) - 1]) {
        engraved_label(labels[i], [x_positions[i], plate_h - 7], 3.2);
    }

    engraved_label("TM1637 windows", [plate_w / 2, plate_h - 40], 4.5);
}

difference() {
    cube([plate_w, plate_h, plate_t]);
    button_test_row();
    led_test_row();
    tm1637_labels();

    translate([0, 0, -0.1])
        linear_extrude(height = plate_t + 0.2) {
            tm1637_test_windows();
        }
}
